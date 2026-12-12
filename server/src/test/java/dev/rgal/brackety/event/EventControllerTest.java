package dev.rgal.brackety.event;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.contains;
import static org.hamcrest.Matchers.hasSize;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.util.Arrays;
import java.util.UUID;
import org.junit.jupiter.api.Test;

class EventControllerTest extends EventApiTest {

    @Test
    void eachAccountSeesItsRoleAndTheMatManagerItsMat() throws Exception {
        call(get("/api/v1/events"), "club1")
                .andExpect(status().isOk())
                .andExpect(jsonPath("$", hasSize(1)))
                .andExpect(jsonPath("$[0].roles", contains("CLUB")))
                .andExpect(jsonPath("$[0].matId").doesNotExist())
                .andExpect(jsonPath("$[0].leagueName").isNotEmpty())
                .andExpect(jsonPath("$[0].phaseNumber").value(1))
                .andExpect(jsonPath("$[0].phaseState").value("IN_PROGRESS"));
        call(get("/api/v1/events"), "arbitro3")
                .andExpect(jsonPath("$[0].roles", contains("MAT_MANAGER")))
                .andExpect(jsonPath("$[0].matNumber").value(3));
        call(get("/api/v1/events"), "ayudante1").andExpect(jsonPath("$[0].roles", contains("GROUPER")));
    }

    @Test
    void myEventsSaysWhetherEachPhaseHasStartedOrFinished() throws Exception {
        jdbc.sql("update event set started_at = null where id = ?")
                .param(eventId)
                .update();
        call(get("/api/v1/events"), "arbitro3")
                .andExpect(jsonPath("$[0].phaseState").value("NOT_STARTED"));

        jdbc.sql("update event set started_at = now(), finished_at = now() where id = ?")
                .param(eventId)
                .update();
        call(get("/api/v1/events"), "ayudante1")
                .andExpect(jsonPath("$[0].phaseState").value("FINISHED"));
    }

    @Test
    void onlyTheClubSeesTheSettingsAndOutsidersGetNotFound() throws Exception {
        call(get(settings()), "club1")
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.mats", hasSize(5)))
                .andExpect(jsonPath("$.matManagers", hasSize(5)))
                .andExpect(jsonPath("$.categories[0].name").value("4-6"));
        call(get(settings()), "arbitro1").andExpect(status().isForbidden());
        call(get(settings()), outsider(), PASSWORD).andExpect(status().isNotFound());
    }

    @Test
    void clubChangesMatsAndSwapsMatManagers() throws Exception {
        var matManager1 = accountId("arbitro1");
        var matManager2 = accountId("arbitro2");

        call(put(settings()).content(settingsJson(matManager2, matManager1)), "club1")
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.mats", hasSize(2)))
                .andExpect(jsonPath("$.mats[0].matManagerId").value(matManager2.toString()))
                .andExpect(jsonPath("$.mats[1].matManagerId").value(matManager1.toString()));

        call(put(settings()).content(settingsJson(matManager1, null, null)), "club1")
                .andExpect(jsonPath("$.mats", hasSize(3)))
                .andExpect(jsonPath("$.mats[2].matManagerId").doesNotExist());
        assertThat(count("mat")).isEqualTo(3);
    }

    @Test
    void rejectsANonMatManagerAMatManagerOnTwoMatsAndNonClubs() throws Exception {
        var matManager = accountId("arbitro1");

        call(put(settings()).content(settingsJson(accountId("ayudante1"))), "club1")
                .andExpect(status().isBadRequest());
        call(put(settings()).content(settingsJson(matManager, matManager)), "club1")
                .andExpect(status().isBadRequest());
        call(put(settings()).content(settingsJson(matManager)), "ayudante1").andExpect(status().isForbidden());
    }

    // docs/producto/asistente-eventos.md: the place is set in the assistant and changed here; blank clears it.
    @Test
    void theClubSetsAndClearsThePlace() throws Exception {
        var matManager = accountId("arbitro1");
        call(
                        put(settings())
                                .content(settingsJson(matManager).replace("{", "{\"place\":\"  Pabellón Norte \",")),
                        "club1")
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.place").value("Pabellón Norte"));
        call(get("/api/v1/events"), "club1")
                .andExpect(
                        jsonPath("$[?(@.id == '%s')].place".formatted(eventId)).value("Pabellón Norte"));

        call(put(settings()).content(settingsJson(matManager).replace("{", "{\"place\":\" \",")), "club1")
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.place").doesNotExist());
    }

    private String settings() {
        return "/api/v1/events/" + eventId + "/settings";
    }

    private static String settingsJson(UUID... matManagers) {
        var ids = Arrays.stream(matManagers)
                .map(r -> r == null ? "null" : "\"" + r + "\"")
                .toList();
        return """
                {"name":"Fase 1","date":"2027-03-10","managersByMat":[%s]}""".formatted(String.join(",", ids));
    }
}
