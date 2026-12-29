package dev.rgal.brackety.report;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.jayway.jsonpath.JsonPath;
import dev.rgal.brackety.event.EventApiTest;
import java.time.Duration;
import java.time.Period;
import java.util.List;
import java.util.UUID;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;

class ReportControllerTest extends EventApiTest {

    private static final String ERROR = """
            {"type":"ERROR","reason":" No carga ","description":" El marcador de Ana se queda en blanco "}""";

    @Autowired
    ReportPurge purge;

    @Autowired
    ReportService reports;

    @BeforeEach
    void noReportsYet() {
        jdbc.sql("delete from report").update();
    }

    @Test
    void theAuthorSendsItAndSeesOnlyTheirOwn() throws Exception {
        call(post("/api/v1/reports").content(ERROR), "arbitro1").andExpect(status().isCreated());

        call(get("/api/v1/reports"), "arbitro1")
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.length()").value(1))
                .andExpect(jsonPath("$[0].type").value("ERROR"))
                .andExpect(jsonPath("$[0].reason").value("No carga"))
                .andExpect(jsonPath("$[0].description").value("El marcador de Ana se queda en blanco"))
                .andExpect(jsonPath("$[0].status").value("OPEN"))
                .andExpect(jsonPath("$[0].eventName").isEmpty())
                .andExpect(jsonPath("$[0].notes").doesNotExist());
        call(get("/api/v1/reports"), "club1").andExpect(jsonPath("$.length()").value(0));
    }

    @Test
    void theSuperadminIsEmailedWithoutWhatTheAuthorWrote() throws Exception {
        call(post("/api/v1/reports").content(ERROR), "arbitro1").andExpect(status().isCreated());

        var sent = emails.sentTo(SUPERADMIN_EMAIL);
        assertThat(sent).hasSize(1);
        assertThat(sent.getFirst().subject()).isEqualTo("Nuevo reporte en Brackety: algo no funciona");
        assertThat(sent.getFirst().text() + sent.getFirst().html()).doesNotContain("Ana", "No carga", "arbitro1");
    }

    @Test
    void anEventIsReportedOnlyByWhoTakesPartInIt() throws Exception {
        call(post("/api/v1/reports").content(aboutEvent(eventId)), "ayudante1").andExpect(status().isCreated());
        call(get("/api/v1/reports"), "ayudante1")
                .andExpect(jsonPath("$[0].eventName").isNotEmpty());

        call(post("/api/v1/reports").content(aboutEvent(eventId)), outsider(), PASSWORD)
                .andExpect(status().isNotFound());
        assertThat(count()).isEqualTo(1);
    }

    @Test
    void whatIsMissingOrTooLongIsRefusedAndNothingIsSaved() throws Exception {
        for (var body : List.of(
                "{}",
                report("ERROR", " ", "Algo", null),
                report("ERROR", "Algo", " ", null),
                report("ERROR", "x".repeat(121), "Algo", null),
                report("ERROR", "Algo", "x".repeat(2001), null),
                report("ERROR", "Algo\\u0000", "Algo", null),
                report("USER", "Algo", "Algo", null),
                report("EVENT", "Algo", "Algo", null),
                report("ERROR", "Algo", "Algo", eventId))) {
            call(post("/api/v1/reports").content(body), "club1").andExpect(status().isBadRequest());
        }
        assertThat(count()).isZero();
        assertThat(emails.sentTo(SUPERADMIN_EMAIL)).isEmpty();
    }

    @Test
    void anAccountSendsTenADay() throws Exception {
        for (int i = 0; i < ReportService.MAX_PER_DAY; i++) {
            call(post("/api/v1/reports").content(ERROR), "arbitro1").andExpect(status().isCreated());
        }
        call(post("/api/v1/reports").content(ERROR), "arbitro1")
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.code").value("TOO_MANY_REPORTS"));
        call(post("/api/v1/reports").content(ERROR), "arbitro2").andExpect(status().isCreated());

        clock.advance(Duration.ofDays(1).plusSeconds(1));
        call(post("/api/v1/reports").content(ERROR), "arbitro1").andExpect(status().isCreated());
    }

    @Test
    void someoneLetInByQrReportsToo() throws Exception {
        var token = temporaryToken();

        mvc.perform(post("/api/v1/reports")
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + token)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(aboutEvent(eventId)))
                .andExpect(status().isCreated());
        mvc.perform(get("/api/v1/reports").header(HttpHeaders.AUTHORIZATION, "Bearer " + token))
                .andExpect(jsonPath("$.length()").value(1));
        assertThat(emails.sentTo(SUPERADMIN_EMAIL)).hasSize(1);
    }

    @Test
    void theDataExportHasTheAccountsOwnReportsOnly() throws Exception {
        var email = outsider();
        jdbc.sql("insert into event_staff (id, event_id, account_id, role) values (gen_random_uuid(), ?, ?, 'GROUPER')")
                .params(eventId, accountId(email))
                .update();
        call(post("/api/v1/reports").content(aboutEvent(eventId)), email, PASSWORD)
                .andExpect(status().isCreated());
        call(post("/api/v1/reports").content(ERROR), "arbitro1").andExpect(status().isCreated());
        var token = JsonPath.<String>read(
                call(post("/api/v1/me/reauth").content("{\"password\":\"%s\"}".formatted(PASSWORD)), email, PASSWORD)
                        .andExpect(status().isOk())
                        .andReturn()
                        .getResponse()
                        .getContentAsString(),
                "$.reauthToken");

        call(get("/api/v1/me/export").header("X-Reauth", token), email, PASSWORD)
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.reports.length()").value(1))
                .andExpect(jsonPath("$.reports[0].type").value("EVENT"))
                .andExpect(jsonPath("$.reports[0].reason").value("Datos de otra persona"))
                .andExpect(jsonPath("$.reports[0].description").value("Sale alguien que no se inscribió"))
                .andExpect(jsonPath("$.reports[0].eventName").isNotEmpty())
                .andExpect(jsonPath("$.reports[0].status").value("OPEN"))
                .andExpect(jsonPath("$.reports[0].createdAt").isNotEmpty());
    }

    @Test
    void withoutSessionThereIsNoReport() throws Exception {
        mvc.perform(post("/api/v1/reports")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(ERROR))
                .andExpect(status().isUnauthorized());
    }

    @Test
    void aReportOutlivesItsAuthorWithoutNamingThem() throws Exception {
        call(post("/api/v1/reports").content(ERROR), outsider(), PASSWORD).andExpect(status().isCreated());

        jdbc.sql("delete from account where email = 'outsider@example.test'").update();

        assertThat(jdbc.sql("select count(*) from report where account_id is null")
                        .query(Integer.class)
                        .single())
                .isEqualTo(1);
    }

    @Test
    void aClosedOneGoesAfterAYearAndAnOpenOneStays() throws Exception {
        call(post("/api/v1/reports").content(ERROR), "arbitro1").andExpect(status().isCreated());
        var closed = reportId();
        call(post("/api/v1/reports").content(ERROR), "arbitro2").andExpect(status().isCreated());
        reports.review(closed, ReportStatus.CLOSED, "");

        var year = Duration.between(
                clock.instant(), clock.instant().atZone(clock.getZone()).plus(Period.ofYears(1)));
        clock.advance(year.minusSeconds(1));
        purge.purge();
        assertThat(count()).isEqualTo(2);

        clock.advance(Duration.ofSeconds(1));
        purge.purge();
        assertThat(count()).isEqualTo(1);
        assertThat(reportId()).isNotEqualTo(closed);
    }

    @Test
    void oneNeverClosedGoesTwoYearsAfterItWasSent() throws Exception {
        call(post("/api/v1/reports").content(ERROR), "arbitro1").andExpect(status().isCreated());
        call(post("/api/v1/reports").content(ERROR), "arbitro2").andExpect(status().isCreated());
        var closedLate = reportId();
        var start = clock.instant().atZone(clock.getZone());

        clock.advance(Duration.between(start, start.plusYears(2)).minusSeconds(1));
        reports.review(closedLate, ReportStatus.CLOSED, "");
        purge.purge();
        assertThat(count()).isEqualTo(2);

        clock.advance(Duration.ofSeconds(1));
        purge.purge();
        // The one closed at the last moment still has its year.
        assertThat(count()).isEqualTo(1);
        assertThat(reportId()).isEqualTo(closedLate);
    }

    @Test
    void reopeningItStopsTheYear() throws Exception {
        call(post("/api/v1/reports").content(ERROR), "arbitro1").andExpect(status().isCreated());
        reports.review(reportId(), ReportStatus.CLOSED, "");
        reports.review(reportId(), ReportStatus.IN_REVIEW, "");

        clock.advance(Duration.ofDays(400));
        purge.purge();

        assertThat(count()).isEqualTo(1);
    }

    private static String aboutEvent(UUID event) {
        return report("EVENT", "Datos de otra persona", "Sale alguien que no se inscribió", event);
    }

    private static String report(String type, String reason, String description, UUID event) {
        return """
                {"type":"%s","reason":"%s","description":"%s","eventId":%s}""".formatted(type, reason, description, event == null ? "null" : "\"" + event + "\"");
    }

    private String temporaryToken() throws Exception {
        var created = call(
                        post("/api/v1/events/" + eventId + "/temporary-access").content("""
                        {"name":"Lucía","role":"GROUPER"}"""), "club1")
                .andExpect(status().is2xxSuccessful())
                .andReturn()
                .getResponse()
                .getContentAsString();
        String link = JsonPath.read(created, "$.link");
        var body = mvc.perform(post("/api/v1/auth/temporary")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"token\":\"%s\"}".formatted(link.substring(link.indexOf("code=") + 5))))
                .andExpect(status().isOk())
                .andReturn()
                .getResponse()
                .getContentAsString();
        return JsonPath.read(body, "$.accessToken");
    }

    private int count() {
        return jdbc.sql("select count(*) from report").query(Integer.class).single();
    }

    private UUID reportId() {
        return jdbc.sql("select id from report order by created_at, closed_at nulls last limit 1")
                .query(UUID.class)
                .single();
    }
}
