package dev.rgal.brackety.admin;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.time.Duration;
import java.util.UUID;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

class AdminReportControllerTest extends AdminApiTestBase {

    private static final String REPORTS = "/api/v1/admin/reports";

    @BeforeEach
    void twoReports() throws Exception {
        jdbc.sql("delete from report").update();
        call(post("/api/v1/reports").content("""
                        {"type":"ERROR","reason":"No carga","description":"En blanco"}"""), "arbitro1").andExpect(status().isCreated());
        clock.advance(Duration.ofMinutes(1));
        call(post("/api/v1/reports").content("""
                        {"type":"EVENT","reason":"Datos","description":"Sobra alguien","eventId":"%s"}""".formatted(eventId)), "ayudante1")
                .andExpect(status().isCreated());
    }

    @Test
    void listsThemNewestFirstWithTheirAuthorAPageAtATime() throws Exception {
        admin(get(REPORTS + "?size=1"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.total").value(2))
                .andExpect(jsonPath("$.items.length()").value(1))
                .andExpect(jsonPath("$.items[0].type").value("EVENT"))
                .andExpect(jsonPath("$.items[0].author").value("ayudante1"))
                .andExpect(jsonPath("$.items[0].eventName").isNotEmpty())
                .andExpect(jsonPath("$.items[0].status").value("OPEN"));
        admin(get(REPORTS + "?size=1&page=1"))
                .andExpect(jsonPath("$.items[0].reason").value("No carga"));
        admin(get(REPORTS + "?size=101")).andExpect(status().isBadRequest());
        admin(get(REPORTS + "?status=LOST")).andExpect(status().isBadRequest());
    }

    @Test
    void closingItShowsTheAuthorTheStatusButNeverTheNotes() throws Exception {
        var id = id("ERROR");
        admin(put(REPORTS + "/" + id).content("""
                        {"status":"CLOSED","notes":" Era la caché "}""")).andExpect(status().isNoContent());

        admin(get(REPORTS + "?status=CLOSED"))
                .andExpect(jsonPath("$.total").value(1))
                .andExpect(jsonPath("$.items[0].notes").value("Era la caché"))
                .andExpect(jsonPath("$.items[0].closedAt").isNotEmpty());
        admin(get(REPORTS + "?status=OPEN")).andExpect(jsonPath("$.total").value(1));
        call(get("/api/v1/reports"), "arbitro1")
                .andExpect(jsonPath("$[0].status").value("CLOSED"))
                .andExpect(jsonPath("$[0].notes").doesNotExist());

        admin(put(REPORTS + "/" + id).content("""
                        {"status":"IN_REVIEW","notes":""}""")).andExpect(status().isNoContent());
        admin(get(REPORTS + "?status=IN_REVIEW"))
                .andExpect(jsonPath("$.items[0].closedAt").isEmpty());
        assertThat(jdbc.sql("select reason from admin_audit where action = 'REPORT_REVIEWED' order by at, reason")
                        .query(String.class)
                        .list())
                .containsExactlyInAnyOrder("OPEN -> CLOSED", "CLOSED -> IN_REVIEW");
    }

    @Test
    void theAuthorLeavesNoNameBehind() throws Exception {
        jdbc.sql("update report set account_id = null").update();

        admin(get(REPORTS))
                .andExpect(jsonPath("$.total").value(2))
                .andExpect(jsonPath("$.items[0].author").isEmpty());
    }

    @Test
    void onlyTheSuperadminReviewsAndOnlyWhatExists() throws Exception {
        var closed = """
                {"status":"CLOSED","notes":""}""";
        call(put(REPORTS + "/" + id("ERROR")).content(closed), "club1").andExpect(status().isForbidden());
        call(get(REPORTS), "club1").andExpect(status().isForbidden());
        admin(put(REPORTS + "/" + UUID.randomUUID()).content(closed)).andExpect(status().isNotFound());
        admin(put(REPORTS + "/" + id("ERROR")).content("{\"notes\":\"\"}")).andExpect(status().isBadRequest());
        assertThat(rows("select count(*) from report where status = 'OPEN'")).isEqualTo(2);
        assertThat(rows("select count(*) from admin_audit where action = 'REPORT_REVIEWED'"))
                .isZero();
    }

    private UUID id(String type) {
        return jdbc.sql("select id from report where type = ?")
                .param(type)
                .query(UUID.class)
                .single();
    }
}
