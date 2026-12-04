package dev.rgal.brackety.ranking;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.hasItem;
import static org.hamcrest.Matchers.not;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.jayway.jsonpath.JsonPath;
import dev.rgal.brackety.event.EventApiTest;
import java.util.UUID;
import org.junit.jupiter.api.Test;

/** Each download of the app opens the custom export with its settings (docs/producto/exportaciones-descargas.md). */
class ExportPresetsTest extends EventApiTest {

    private String presets() {
        return "/api/v1/events/" + eventId + "/exports/presets/";
    }

    @Test
    void aDownloadStartsAsTheFixedOneAndRemembersWhatThePersonAdjusted() throws Exception {
        call(get(presets() + "standings"), "club1")
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.saved").value(false))
                .andExpect(jsonPath("$.request.sheet").value("standings"))
                .andExpect(jsonPath("$.request.format").value("csv"))
                .andExpect(jsonPath("$.request.columns").value(hasItem("attendancePoints")));

        call(put(presets() + "standings").content("""
                        {"sheet":"standings","columns":["lastName","total"],"titles":{"total":"Puntos"},
                         "sort":[{"column":"total","descending":true}],"format":"pdf","landscape":true}"""), "club1")
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.saved").value(true));

        call(get(presets() + "standings"), "club1")
                .andExpect(jsonPath("$.saved").value(true))
                .andExpect(jsonPath("$.request.columns[1]").value("total"))
                .andExpect(jsonPath("$.request.titles.total").value("Puntos"))
                .andExpect(jsonPath("$.request.format").value("pdf"))
                .andExpect(jsonPath("$.request.landscape").value(true));
        assertThat(jdbc.sql("select count(*) from export_preset where event_id = ? and account_id = ? and preset = ?")
                        .params(eventId, accountId("club1"), "standings")
                        .query(Integer.class)
                        .single())
                .isOne();
        // Only that download: the others start as they were.
        call(get(presets() + "matches"), "club1").andExpect(jsonPath("$.saved").value(false));

        call(delete(presets() + "standings"), "club1")
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.saved").value(false))
                .andExpect(jsonPath("$.request.columns").value(hasItem("attendancePoints")));
        assertThat(jdbc.sql("select count(*) from export_preset")
                        .query(Integer.class)
                        .single())
                .isZero();
    }

    @Test
    void whatIsKeptMustBeDownloadable() throws Exception {
        call(put(presets() + "standings").content("""
                        {"sheet":"matches","columns":["red"]}"""), "club1")
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.code").value("EXPORT_PRESET_SHEET"));
        call(put(presets() + "standings").content("""
                        {"sheet":"standings","columns":["nope"]}"""), "club1")
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.code").value("EXPORT_UNKNOWN_COLUMN"));
        call(get(presets() + "nope"), "club1")
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.code").value("EXPORT_UNKNOWN_PRESET"));
        assertThat(jdbc.sql("select count(*) from export_preset")
                        .query(Integer.class)
                        .single())
                .isZero();
    }

    @Test
    void theLeaguePdfIsTheLeagueSplitByCategory() throws Exception {
        var body = call(get(presets() + "league-pdf"), "club1")
                .andExpect(jsonPath("$.request.sheet").value("league"))
                .andExpect(jsonPath("$.request.splitBy").value("category"))
                .andExpect(jsonPath("$.request.format").value("pdf"))
                .andExpect(jsonPath("$.request.titles.warnings").value("Advertencias"))
                .andReturn()
                .getResponse()
                .getContentAsString();
        var request = JsonPath.parse(body).read("$.request", Object.class);

        // The preview is the file: its name, its PDF frame and one table per category.
        call(
                        post("/api/v1/events/" + eventId + "/exports/preview")
                                .content(new tools.jackson.databind.json.JsonMapper().writeValueAsString(request)),
                        "club1")
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.fileName").value("liga-yoseikan-2027_fase-1_clasificacion-liga.pdf"))
                .andExpect(jsonPath("$.title").value("Clasificación de la liga"))
                .andExpect(jsonPath("$.heading").isNotEmpty())
                .andExpect(jsonPath("$.footer").value(org.hamcrest.Matchers.startsWith("Generado el ")))
                .andExpect(jsonPath("$.tables").isArray());
    }

    @Test
    void aCompetitionHasNoLeagueDownloads() throws Exception {
        var body = call(post("/api/v1/events").content("""
                        {"name":"Open","date":"2027-05-08","discipline":"GRAPPLING","mats":1}"""), "club1")
                .andReturn()
                .getResponse()
                .getContentAsString();
        var open = UUID.fromString(JsonPath.read(body, "$.eventId"));

        call(get("/api/v1/events/" + open + "/exports/presets/league-pdf"), "club1")
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.code").value("EXPORT_UNKNOWN_PRESET"));
        call(get("/api/v1/events/" + open + "/exports/presets/standings"), "club1")
                .andExpect(jsonPath("$.request.columns").value(not(hasItem("attendancePoints"))));
    }
}
