package dev.rgal.brackety.scoreboard;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.contains;
import static org.hamcrest.Matchers.hasItem;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import dev.rgal.brackety.event.EventRepository;
import dev.rgal.brackety.event.TestSports;
import java.time.Instant;
import java.time.LocalDate;
import java.util.UUID;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;

/** F1-4: the warning reasons come from the sport, the club may change them, and the mat manager picks from them. */
class WarningReasonsTest extends ScoreboardApiTest {

    @Autowired
    EventRepository events;

    String reasons() {
        return "/api/v1/events/" + eventId + "/warning-reasons";
    }

    @Test
    void theSportsListUntilTheClubWritesItsOwnWhichTheMatManagerGets() throws Exception {
        call(get("/api/v1/events/" + eventId + "/settings"), "club1")
                .andExpect(jsonPath("$.warningReasons.own").doesNotExist())
                .andExpect(jsonPath("$.warningReasons.sport", hasItem("Ataque de pique")));
        var match = match(older, 0, 1);
        call(get(path(match)), "arbitro2").andExpect(jsonPath("$.warningReasons", hasItem("Exceso de potencia")));

        call(put(reasons()).content("{\"reasons\":[\" Agarre \",\"agarre\",\"\",\"Salida de zona\"]}"), "club1")
                .andExpect(status().isBadRequest());
        call(put(reasons()).content("{\"reasons\":[\" Agarre \",\"agarre\",\"Salida de zona\"]}"), "club1")
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.own", contains("Agarre", "Salida de zona")));
        call(get(path(match)), "arbitro2")
                .andExpect(jsonPath("$.warningReasons", contains("Agarre", "Salida de zona")));

        call(put(reasons()).content("{\"reasons\":null}"), "club1")
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.own").doesNotExist());
        call(get(path(match)), "arbitro2")
                .andExpect(jsonPath("$.warningReasons[0]").value(TestSports.TAMBO_WARNINGS.getFirst()));
    }

    @Test
    void aTestMayShowItsOwnAndTheEventsTogether() throws Exception {
        call(put(reasons()).content("{\"reasons\":[\"Agarre\",\"Salida\"]}"), "club1")
                .andExpect(status().isOk());
        var match = match(older, 0, 1);

        saveTest(match, "[\"Pisotón\",\"agarre\"]", true);
        call(get(path(match)), "arbitro2")
                .andExpect(jsonPath("$.warningReasons", contains("Pisotón", "agarre", "Salida")));
        call(get("/api/v1/events/" + eventId + "/settings"), "club1")
                .andExpect(jsonPath("$.tests[0].includeGeneralReasons").value(true));
        call(get("/api/v1/events/" + eventId + "/export/package"), "club1")
                .andExpect(jsonPath("$.event.tests[0].includeGeneralReasons").value(true));

        saveTest(match, "[\"Pisotón\"]", false);
        call(get(path(match)), "arbitro2").andExpect(jsonPath("$.warningReasons", contains("Pisotón")));

        // Without a list of its own there is nothing to add the event's to.
        saveTest(match, "null", true);
        call(get(path(match)), "arbitro2").andExpect(jsonPath("$.warningReasons", contains("Agarre", "Salida")));
        call(get("/api/v1/events/" + eventId + "/settings"), "club1")
                .andExpect(jsonPath("$.tests[0].includeGeneralReasons").value(false));
    }

    /** Creates the event's one test, or saves it again, and puts {@code match} in it. */
    private void saveTest(UUID match, String own, boolean general) throws Exception {
        var saved = jdbc.sql("select id from modality where event_id = ? and position > 1")
                .param(eventId)
                .query(UUID.class)
                .optional();
        call(
                        put("/api/v1/events/" + eventId + "/tests").content("""
                                {"tests":[{"id":%s,"name":"El duelo","matchSeconds":60,"pointsLimit":0,
                                 "warningReasons":%s,"includeGeneralReasons":%s,"scoring":{
                                 "actions":[{"value":1,"label":"Punto"}],"warningPoints":[0],
                                 "warningsToDisqualify":0,"superiorityGap":0,"pointsAfterTime":false,
                                 "disqualificationScores":false,"oneHandWarnings":false,"finishes":[],
                                 "tiebreaks":["MAT_MANAGER"],"classification":[]}}]}""".formatted(
                                        saved.map(id -> "\"" + id + "\"").orElse("null"), own, general)),
                        "club1")
                .andExpect(status().isOk());
        jdbc.sql("update fight_match set modality_id = (select id from modality where event_id = ? and position > 1)"
                        + " where id = ?")
                .params(eventId, match)
                .update();
    }

    @Test
    void onlyTheClubChangesThemAndTheyAreKeptShort() throws Exception {
        call(put(reasons()).content("{\"reasons\":[\"Agarre\"]}"), "ayudante1").andExpect(status().isForbidden());
        call(put(reasons()).content("{\"reasons\":[\"" + "x".repeat(61) + "\"]}"), "club1")
                .andExpect(status().isBadRequest());
    }

    @Test
    void theNextPhaseAndTheHallPackageKeepTheEventsOwnList() throws Exception {
        call(put(reasons()).content("{\"reasons\":[\"Agarre\"]}"), "club1").andExpect(status().isOk());

        var event = events.findById(eventId).orElseThrow();
        var next = event.nextPhase(2, event.getSport(), "Fase 2", LocalDate.of(2027, 4, 10), 10, Instant.now());
        assertThat(next.getOwnWarningReasons()).containsExactly("Agarre");

        call(get("/api/v1/events/" + eventId + "/export/package"), "club1")
                .andExpect(jsonPath("$.event.warningReasons", contains("Agarre")));
    }

    @Test
    void anyReasonIsStillAcceptedForOtro() throws Exception {
        var match = match(older, 0, 1);
        call(post(path(match) + "/events").content("{\"type\":\"START\",\"knownEvents\":0}"), "arbitro2")
                .andExpect(status().isOk());
        call(
                        post(path(match) + "/events")
                                .content(
                                        "{\"type\":\"WARNING\",\"side\":\"RED\",\"reason\":\"Escrito a mano\",\"knownEvents\":1}"),
                        "arbitro2")
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.timeline[1].reason").value("Escrito a mano"));
    }
}
