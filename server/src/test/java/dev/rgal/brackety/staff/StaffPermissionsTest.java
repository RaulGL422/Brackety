package dev.rgal.brackety.staff;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.jayway.jsonpath.JsonPath;
import dev.rgal.brackety.event.EventApiTest;
import dev.rgal.brackety.event.EventPermission;
import java.util.UUID;
import org.hamcrest.Matchers;
import org.junit.jupiter.api.Test;

/** F1-7 C: the club chooses what each helper or mat manager may do; the defaults keep what they did before. */
class StaffPermissionsTest extends EventApiTest {

    @Test
    void helpersAndMatManagersStartWithWhatTheirRoleDid() throws Exception {
        call(get("/api/v1/events"), "ayudante1")
                .andExpect(jsonPath("$[0].permissions", Matchers.containsInAnyOrder("GROUPS", "TEAMS", "MEASURES")));
        call(get("/api/v1/events"), "arbitro1")
                .andExpect(jsonPath("$[0].permissions[0]").value("OWN_MAT"));
        call(get("/api/v1/events"), "club1")
                .andExpect(jsonPath("$[0].permissions.length()").value(EventPermission.values().length));

        call(get(mats()), "ayudante1").andExpect(status().isOk());
        call(get(participants()), "ayudante1").andExpect(status().isForbidden());
        call(post(phase() + "/finish"), "ayudante1").andExpect(status().isForbidden());
        call(get("/api/v1/mats/" + mat(1) + "/board"), "arbitro1").andExpect(status().isOk());
        call(get("/api/v1/mats/" + mat(1) + "/board"), "ayudante1").andExpect(status().isForbidden());
    }

    @Test
    void theClubGivesAndTakesPermissionsButNeverReopensForOthers() throws Exception {
        var helper = accountId("ayudante1");
        call(put(permissions(helper)).content("{\"permissions\":[\"PARTICIPANTS\",\"PHASE\"]}"), "ayudante1")
                .andExpect(status().isForbidden());
        call(put(permissions(helper)).content("{\"permissions\":[\"PARTICIPANTS\",\"PHASE\"]}"), "club1")
                .andExpect(status().isOk());

        call(get(participants()), "ayudante1").andExpect(status().isOk());
        call(get(mats()), "ayudante1").andExpect(status().isForbidden());
        call(post(phase() + "/finish"), "ayudante1")
                .andExpect(jsonPath("$.state").value("FINISHED"));
        call(post(phase() + "/reopen").content("{\"reason\":\"Falta un combate\"}"), "ayudante1")
                .andExpect(status().isForbidden());
        call(get("/api/v1/events/" + eventId + "/settings"), "club1")
                .andExpect(jsonPath("$.staff[?(@.username == 'ayudante1')].permissions[*]")
                        .value(Matchers.containsInAnyOrder("PARTICIPANTS", "PHASE")));

        call(put(permissions(accountId("club1"))).content("{\"permissions\":[]}"), "club1")
                .andExpect(status().isBadRequest());
        call(put(permissions(helper)).content("{\"permissions\":[\"EVERYTHING\"]}"), "club1")
                .andExpect(status().isBadRequest());
    }

    @Test
    void aMatManagerWithoutTheirMatPermissionCannotRunIt() throws Exception {
        var matManager = accountId("arbitro1");
        call(put(permissions(matManager)).content("{\"permissions\":[]}"), "club1")
                .andExpect(status().isOk());

        call(get("/api/v1/mats/" + mat(1) + "/board"), "arbitro1").andExpect(status().isForbidden());
        call(get("/api/v1/events"), "arbitro1")
                .andExpect(jsonPath("$[0].permissions").isEmpty());
    }

    @Test
    void whoeverLeavesTheEventLosesTheChoiceAndANewPhaseKeepsIt() throws Exception {
        call(put(permissions(accountId("ayudante1"))).content("{\"permissions\":[\"REVIEWS\"]}"), "club1")
                .andExpect(status().isOk());
        call(put(permissions(accountId("ayudante2"))).content("{\"permissions\":[\"CONTROL\"]}"), "club1")
                .andExpect(status().isOk());

        call(post("/api/v1/events/" + eventId + "/league/phases").content("""
                        {"name":"Fase 2","date":"2027-04-10","discipline":"TAMBO","attendancePoints":0}"""), "club1")
                .andExpect(status().isCreated());
        assertThat(saved()).isEqualTo(4);

        call(
                        delete("/api/v1/events/" + eventId + "/staff/" + accountId("ayudante1"))
                                .param("role", "GROUPER"),
                        "club1")
                .andExpect(status().isNoContent());
        assertThat(saved()).isEqualTo(3);
    }

    // docs/producto/asistente-eventos.md: «Solo esta fase» is chosen when inviting and can change later.
    @Test
    void theClubChangesWhetherAHelperStaysForTheNextPhases() throws Exception {
        call(
                        put(permissions(accountId("ayudante1")))
                                .content("{\"permissions\":[\"GROUPS\"],\"thisPhaseOnly\":true}"),
                        "club1")
                .andExpect(status().isOk());
        call(get("/api/v1/events/" + eventId + "/settings"), "club1")
                .andExpect(jsonPath("$.staff[?(@.username == 'ayudante1')].thisPhaseOnly")
                        .value(true))
                .andExpect(jsonPath("$.staff[?(@.username == 'ayudante2')].thisPhaseOnly")
                        .value(false));

        var next = call(post("/api/v1/events/" + eventId + "/league/phases").content("""
                        {"name":"Fase 2","date":"2027-04-10","discipline":"TAMBO"}"""), "club1")
                .andExpect(status().isCreated())
                .andReturn()
                .getResponse()
                .getContentAsString();
        call(get("/api/v1/events/" + JsonPath.read(next, "$.eventId") + "/settings"), "club1")
                .andExpect(jsonPath("$.staff[?(@.username == 'ayudante1')]").isEmpty())
                .andExpect(jsonPath("$.staff[?(@.username == 'ayudante2')]").isNotEmpty());

        // Without the flag it stays as it was.
        call(put(permissions(accountId("ayudante1"))).content("{\"permissions\":[\"GROUPS\"]}"), "club1")
                .andExpect(status().isOk());
        call(get("/api/v1/events/" + eventId + "/settings"), "club1")
                .andExpect(jsonPath("$.staff[?(@.username == 'ayudante1')].thisPhaseOnly")
                        .value(true));
    }

    // Raul, 2026-12-14: importing a device's CSV is part of resolving the reviews; an older app still sends it.
    @Test
    void anOlderAppsDeviceImportIsSavedAsReviews() throws Exception {
        call(put(permissions(accountId("ayudante1"))).content("{\"permissions\":[\"DEVICE_IMPORT\"]}"), "club1")
                .andExpect(status().isOk());

        assertThat(jdbc.sql("select permissions from event_staff_permissions where account_id = ?")
                        .param(accountId("ayudante1"))
                        .query(String.class)
                        .single())
                .isEqualTo("REVIEWS");
        call(get("/api/v1/events"), "ayudante1")
                .andExpect(jsonPath("$[0].permissions[0]").value("REVIEWS"));
    }

    @Test
    void aViewerSeesGroupsAndMatsButChangesNothing() throws Exception {
        call(put(permissions(accountId("ayudante1"))).content("{\"permissions\":[\"VIEW\"]}"), "club1")
                .andExpect(status().isOk());

        call(get("/api/v1/events/" + eventId + "/categories"), "ayudante1").andExpect(status().isOk());
        call(get(mats()), "ayudante1").andExpect(status().isOk());
        call(get("/api/v1/mats/" + mat(2) + "/board"), "ayudante1").andExpect(status().isOk());
        call(
                        post("/api/v1/events/" + eventId + "/groups")
                                .content("{\"categoryId\":\"%s\",\"groups\":[{\"participantIds\":[\"%s\",\"%s\"]}]}"
                                        .formatted(eventId, UUID.randomUUID(), UUID.randomUUID())),
                        "ayudante1")
                .andExpect(status().isForbidden());
        call(post("/api/v1/events/" + eventId + "/control/mats/" + mat(2) + "/disable"), "ayudante1")
                .andExpect(status().isForbidden());
        call(get(participants()), "ayudante1").andExpect(status().isForbidden());
    }

    // Raul, 2026-12-18: a group maker made the medal table kept looking like a group maker.
    @Test
    void aGroupMakerTurnedMedalTableLosesTheGroupsButKeepsSeeing() throws Exception {
        var helper = accountId("ayudante1");
        var podiums = "/api/v1/events/" + eventId + "/podiums";
        call(
                        put(permissions(helper))
                                .content("{\"permissions\":[\"VIEW\",\"GROUPS\",\"TEAMS\",\"MEASURES\"]}"),
                        "club1")
                .andExpect(status().isOk());

        call(put(permissions(helper)).content("{\"permissions\":[\"PODIUMS\"]}"), "club1")
                .andExpect(status().isOk())
                .andExpect(jsonPath("$", Matchers.containsInAnyOrder("PODIUMS", "VIEW")));

        call(get("/api/v1/events"), "ayudante1")
                .andExpect(jsonPath("$[0].permissions", Matchers.containsInAnyOrder("PODIUMS", "VIEW")));
        call(get("/api/v1/events/" + eventId + "/settings"), "club1")
                .andExpect(jsonPath("$.staff[?(@.username == 'ayudante1')].permissions[*]")
                        .value(Matchers.containsInAnyOrder("PODIUMS", "VIEW")));
        call(get(podiums), "ayudante1").andExpect(status().isOk());
        call(get(mats()), "ayudante1").andExpect(status().isOk());
        call(get("/api/v1/mats/" + mat(2) + "/board"), "ayudante1").andExpect(status().isOk());
        call(
                        post("/api/v1/events/" + eventId + "/groups")
                                .content("{\"categoryId\":\"%s\",\"groups\":[{\"participantIds\":[\"%s\",\"%s\"]}]}"
                                        .formatted(eventId, UUID.randomUUID(), UUID.randomUUID())),
                        "ayudante1")
                .andExpect(status().isForbidden());
        call(get(participants()), "ayudante1").andExpect(status().isForbidden());
    }

    @Test
    void whoeverManagesParticipantsReadsTheCategoriesButNotTheStaff() throws Exception {
        call(put(permissions(accountId("ayudante1"))).content("{\"permissions\":[\"PARTICIPANTS\"]}"), "club1")
                .andExpect(status().isOk());

        call(get("/api/v1/events/" + eventId + "/settings"), "ayudante1")
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.categories").isNotEmpty())
                .andExpect(jsonPath("$.staff").isEmpty())
                .andExpect(jsonPath("$.matManagers").isEmpty());
        call(get("/api/v1/events/" + eventId + "/settings"), "arbitro1").andExpect(status().isForbidden());
    }

    @Test
    void aHelperWhoMayMatManagerCanBeOnAMat() throws Exception {
        call(get("/api/v1/events/" + eventId + "/settings"), "club1")
                .andExpect(
                        jsonPath("$.matManagers[?(@.username == 'ayudante1')]").isEmpty());

        call(put(permissions(accountId("ayudante1"))).content("{\"permissions\":[\"GROUPS\",\"OWN_MAT\"]}"), "club1")
                .andExpect(status().isOk());

        call(get("/api/v1/events/" + eventId + "/settings"), "club1")
                .andExpect(
                        jsonPath("$.matManagers[?(@.username == 'ayudante1')]").isNotEmpty());
    }

    private int saved() {
        return jdbc.sql("select count(*) from event_staff_permissions")
                .query(Integer.class)
                .single();
    }

    private Object mat(int number) {
        return jdbc.sql("select id from mat where event_id = ? and number = ?")
                .params(eventId, number)
                .query(UUID.class)
                .single();
    }

    private String permissions(UUID member) {
        return "/api/v1/events/" + eventId + "/staff/" + member + "/permissions";
    }

    private String mats() {
        return "/api/v1/events/" + eventId + "/mats";
    }

    private String participants() {
        return "/api/v1/events/" + eventId + "/participants";
    }

    private String phase() {
        return "/api/v1/events/" + eventId + "/phase";
    }
}
