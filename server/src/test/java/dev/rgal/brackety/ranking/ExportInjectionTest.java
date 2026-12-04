package dev.rgal.brackety.ranking;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import dev.rgal.brackety.event.EventApiTest;
import dev.rgal.brackety.participant.Participant;
import dev.rgal.brackety.participant.ParticipantRepository;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.time.LocalDate;
import java.util.Collections;
import java.util.zip.ZipFile;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.ValueSource;
import org.springframework.beans.factory.annotation.Autowired;

// A name a club writes is attacker input: when the file opens in a spreadsheet a leading = + - @ (or one hidden
// behind a tab or carriage return) must stay text, never run as a formula. CSV neutralises the start (CsvTest,
// CustomExportTest); this locks the whole download path for both CSV and .xlsx, and that an .xlsx never grows a
// formula cell. docs/producto/exportaciones.md, docs/producto/auditoria-seguridad.md.
class ExportInjectionTest extends EventApiTest {

    @Autowired
    ParticipantRepository participants;

    @ParameterizedTest
    @ValueSource(
            strings = {
                "=HYPERLINK(\"http://evil\",\"click\")",
                "+1+1",
                "-1+1",
                "@SUM(A1:A9)",
                "\t=1+1",
                "\r=1+1",
                "=cmd|'/c calc'!A1"
            })
    void aFormulaInANameNeverRunsInACsvDownload(String attack) throws Exception {
        participant(attack);

        var csv = export("""
                {"sheet":"participants","columns":["firstName"]}""");

        var cell = csv.substring(csv.indexOf("\r\n") + 2).replace("\r\n", "");
        var value = cell.startsWith("\"") ? cell.substring(1, cell.length() - 1).replace("\"\"", "\"") : cell;
        // The cell a spreadsheet reads starts with the quote that disarms the formula, not with the payload.
        assertThat(value).startsWith("'").doesNotStartWith("=").doesNotStartWith("+");
        assertThat(value).contains(attack.strip());
    }

    @ParameterizedTest
    @ValueSource(strings = {"=HYPERLINK(\"http://evil\",\"click\")", "+1+1", "@SUM(A1:A9)", "=cmd|'/c calc'!A1"})
    void aFormulaInANameStaysTextInAnXlsxDownload(String attack) throws Exception {
        participant(attack);

        var sheets = xlsxSheets("""
                {"sheet":"participants","columns":["firstName"],"format":"xlsx"}""");

        // fastexcel writes a text value, never a formula: the worksheet carries no <f> cell at all.
        assertThat(sheets).isNotEmpty();
        assertThat(sheets).noneMatch(xml -> xml.contains("<f>") || xml.contains("<f "));
    }

    // Odd scripts, accents and emoji (the DB caps a name at 60 characters, so length is bounded there, not here).
    @Test
    void anUnicodeNameDoesNotBreakTheDownload() throws Exception {
        participant("Łūçíā 𝔄𝔅 おにぎり 🥋");

        var csv = export("""
                {"sheet":"participants","columns":["firstName"]}""");
        var sheets = xlsxSheets("""
                {"sheet":"participants","columns":["firstName"],"format":"xlsx"}""");

        assertThat(csv).contains("Łūçíā");
        assertThat(sheets).noneMatch(xml -> xml.contains("<f>") || xml.contains("<f "));
    }

    private void participant(String firstName) {
        var participant = new Participant(eventId, clock.instant());
        participant.update(firstName, "Prueba", LocalDate.of(2019, 3, 1), 110, true);
        participants.save(participant);
    }

    private String export(String body) throws Exception {
        return call(post("/api/v1/events/" + eventId + "/exports").content(body), "club1")
                .andExpect(status().isOk())
                .andReturn()
                .getResponse()
                .getContentAsString(StandardCharsets.UTF_8);
    }

    // The worksheet XML entries of the .xlsx, as a spreadsheet reads them (an .xlsx is a zip).
    private java.util.List<String> xlsxSheets(String body) throws Exception {
        var bytes = call(post("/api/v1/events/" + eventId + "/exports").content(body), "club1")
                .andExpect(status().isOk())
                .andReturn()
                .getResponse()
                .getContentAsByteArray();
        var file = Files.createTempFile("export", ".xlsx");
        try {
            Files.write(file, bytes);
            var sheets = new java.util.ArrayList<String>();
            try (var archive = new ZipFile(file.toFile(), StandardCharsets.UTF_8)) {
                for (var entry : Collections.list(archive.entries())) {
                    if (entry.getName().startsWith("xl/worksheets/")
                            || entry.getName().contains("sharedStrings")) {
                        try (var in = archive.getInputStream(entry)) {
                            sheets.add(new String(in.readAllBytes(), StandardCharsets.UTF_8));
                        }
                    }
                }
            }
            return sheets;
        } finally {
            Files.deleteIfExists(file);
        }
    }
}
