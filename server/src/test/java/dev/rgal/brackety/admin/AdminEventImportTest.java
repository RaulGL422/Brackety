package dev.rgal.brackety.admin;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.jayway.jsonpath.JsonPath;
import dev.rgal.brackety.auth.admin.CloudflareAccess;
import dev.rgal.brackety.event.RulebookService;
import dev.rgal.brackety.eventpackage.EventPackageService;
import java.nio.charset.StandardCharsets;
import java.util.UUID;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.ResultActions;
import tools.jackson.databind.json.JsonMapper;

/** The superadmin gives a club a ready event from a package: its setup and rulebooks, nobody in it. */
class AdminEventImportTest extends AdminApiTestBase {

    @Autowired
    EventPackageService packages;

    @Autowired
    RulebookService rulebooks;

    @Autowired
    JsonMapper json;

    @Test
    void theClubGetsTheSetupAndRulebookWithNobodyInIt() throws Exception {
        rulebooks.put(eventId, "reglamento.pdf", "%PDF-1.4 reglamento".getBytes(StandardCharsets.US_ASCII));
        var file = json.writeValueAsBytes(packages.export(eventId, accountId("club1")));
        // outsider() registers as a club with no events, as the account the superadmin gives a package to.
        var club = accountId(outsider());
        var events = rows("select count(*) from event");
        var audit = rows("select count(*) from admin_audit");

        var body = importing(file, club, "Trofeo 2027", "2027-12-18")
                .andExpect(status().isOk())
                .andReturn()
                .getResponse()
                .getContentAsString();

        var imported = UUID.fromString(JsonPath.read(body, "$.eventId"));
        assertThat(rows("select count(*) from event")).isEqualTo(events + 1);
        assertThat(one("select name || ' ' || event_date || ' ' || owner_account_id from event where id = ?", imported))
                .isEqualTo("Trofeo 2027 2027-12-18 " + club);
        assertThat(rows("select count(*) from event_category where event_id = ?", imported))
                .isEqualTo(rows("select count(*) from event_category where event_id = ?", eventId));
        assertThat(rows("select count(*) from mat where event_id = ?", imported))
                .isEqualTo(rows("select count(*) from mat where event_id = ?", eventId));
        assertThat(rows("select count(*) from mat where event_id = ? and mat_manager_account_id is not null", imported))
                .isZero();
        assertThat(rows("select count(*) from participant where event_id = ?", imported))
                .isZero();
        assertThat(rows("select count(*) from event_organization where event_id = ?", imported))
                .isZero();
        assertThat(one(
                        "select string_agg(account_id || ' ' || role, ',') from event_staff where event_id = ?",
                        imported))
                .isEqualTo(club + " CLUB");
        assertThat(rulebooks.find(imported)).isPresent();
        assertThat(rows("select count(*) from admin_audit")).isEqualTo(audit + 1);
    }

    @Test
    void aDryRunSaysWhatTheFileBringsAndCreatesNothing() throws Exception {
        var file = json.writeValueAsBytes(packages.export(eventId, accountId("club1")));
        var events = rows("select count(*) from event");

        var body = mvc.perform(post("/api/v1/admin/events/import")
                        .param("dryRun", "true")
                        .contentType(MediaType.APPLICATION_OCTET_STREAM)
                        .content(file)
                        .header(CloudflareAccess.HEADER, cloudflare.assertion())
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + token))
                .andExpect(status().isOk())
                .andReturn()
                .getResponse()
                .getContentAsString();

        assertThat((Object) JsonPath.read(body, "$.eventId")).isNull();
        assertThat(JsonPath.<Integer>read(body, "$.participants"))
                .isEqualTo(rows("select count(*) from participant where event_id = ?", eventId));
        assertThat(JsonPath.<Integer>read(body, "$.mats"))
                .isEqualTo(rows("select count(*) from mat where event_id = ?", eventId));
        assertThat(rows("select count(*) from event")).isEqualTo(events);
        // Without the account, name and date nothing is created.
        importing(file, accountId("club1"), "", "2027-12-18").andExpect(status().isBadRequest());
    }

    @Test
    void onlyIntoAClubAndOnlyByTheSuperadmin() throws Exception {
        var file = json.writeValueAsBytes(packages.export(eventId, accountId("club1")));
        var events = rows("select count(*) from event");

        importing(file, accountId("arbitro1"), "Trofeo", "2027-12-18").andExpect(status().isBadRequest());
        importing("no".getBytes(StandardCharsets.US_ASCII), accountId("club1"), "Trofeo", "2027-12-18")
                .andExpect(status().isBadRequest());
        call(post("/api/v1/admin/events/import"), "club1").andExpect(status().is4xxClientError());

        assertThat(rows("select count(*) from event")).isEqualTo(events);
    }

    private ResultActions importing(byte[] file, UUID account, String name, String date) throws Exception {
        return mvc.perform(post("/api/v1/admin/events/import")
                .param("accountId", account.toString())
                .param("name", name)
                .param("date", date)
                .contentType(MediaType.APPLICATION_OCTET_STREAM)
                .content(file)
                .header(CloudflareAccess.HEADER, cloudflare.assertion())
                .header(HttpHeaders.AUTHORIZATION, "Bearer " + token));
    }

    private String one(String sql, UUID id) {
        return jdbc.sql(sql).param(id).query(String.class).single();
    }
}
