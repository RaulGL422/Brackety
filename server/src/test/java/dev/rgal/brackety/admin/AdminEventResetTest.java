package dev.rgal.brackety.admin;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import dev.rgal.brackety.eventpackage.EventPackageReset;
import dev.rgal.brackety.eventpackage.EventPackageService;
import java.nio.file.Files;
import java.nio.file.Path;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.io.TempDir;
import org.springframework.beans.factory.annotation.Autowired;
import tools.jackson.databind.json.JsonMapper;

/** The superadmin's "start the event again" (EventPackageReset): back to what the package holds. */
class AdminEventResetTest extends AdminApiTestBase {

    @Autowired
    EventPackageService packages;

    @Autowired
    JsonMapper json;

    @Test
    void aServerWithoutAPackageHasNothingToResetTo() throws Exception {
        admin(get("/api/v1/admin/event-reset"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.packageName").doesNotExist());
        admin(post("/api/v1/admin/event-reset").content("{\"reason\":\"prueba\"}"))
                .andExpect(status().isNotFound());
        call(get("/api/v1/admin/event-reset"), "club1").andExpect(status().is4xxClientError());
        assertThat(rows("select count(*) from fight_group")).isEqualTo(2);
    }

    @Test
    void whatWasDoneAfterThePackageGoesAndTheAuditStays(@TempDir Path dir) throws Exception {
        var file = Files.write(
                dir.resolve("f1.brackety"), json.writeValueAsBytes(packages.export(eventId, accountId("club1"))));
        // After the package: a match starts and a new group is made.
        matManager(match(young, 0, 1), "START", null, 0);
        group("9-10", participants(10, "Otro"));
        // Also teams, and a category with its test: they point to participants, categories and tests.
        var teens = participants(15, "Equipo");
        var category = jdbc.sql("select id from event_category where name = '15-16'")
                .query(java.util.UUID.class)
                .single();
        call(
                        post("/api/v1/events/" + eventId + "/categories/" + category + "/teams")
                                .content("""
                        {"participantIds":["%s","%s"]}""".formatted(teens.get(0), teens.get(1))),
                        "club1")
                .andExpect(status().isCreated());
        jdbc.sql("""
                        insert into event_category_modality (category_id, modality_id, position)
                        select ?, id, 9 from modality limit 1""").param(category).update();
        var audit = rows("select count(*) from admin_audit");
        assertThat(audit).isPositive();

        new EventPackageReset(packages, jdbc, file.toString()).reset();

        // The package's two groups, untouched.
        assertThat(rows("select count(*) from fight_group")).isEqualTo(2);
        assertThat(rows("select count(*) from fight_match")).isEqualTo(12);
        assertThat(rows("select count(*) from match_event")).isZero();
        assertThat(rows("select count(*) from participant")).isEqualTo(8);
        assertThat(rows("select count(*) from event")).isOne();
        assertThat(rows("select count(*) from admin_audit")).isEqualTo(audit);
    }
}
