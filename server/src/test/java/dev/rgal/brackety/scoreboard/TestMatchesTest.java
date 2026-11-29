package dev.rgal.brackety.scoreboard;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.jayway.jsonpath.JsonPath;
import dev.rgal.brackety.event.EventApiTest;
import dev.rgal.brackety.eventpackage.EventPackage;
import dev.rgal.brackety.eventpackage.EventPackageService;
import dev.rgal.brackety.participant.Participant;
import dev.rgal.brackety.participant.ParticipantRepository;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;
import java.util.stream.Collectors;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.test.web.servlet.ResultActions;
import tools.jackson.databind.json.JsonMapper;

/**
 * A group of a category with tests (Trofeo de Navidad, 5 to 7: the duel, then standing wrestling): its matches are
 * every pair once per test, in the category's order, and each is scored by its test.
 */
class TestMatchesTest extends EventApiTest {

    private static final String DUEL = """
            {"name":"El duelo","matchSeconds":0,"pointsLimit":1,"scoring":{"actions":[{"value":1,"label":"Atrapar el kombo"}],
             "warningPoints":[0],"warningsToDisqualify":0,"superiorityGap":0,"pointsAfterTime":false,
             "disqualificationScores":false,"oneHandWarnings":false,"finishes":[],"tiebreaks":["REFEREE"],
             "classification":[]}}""";
    private static final String STANDING = """
            {"name":"Lucha pie","matchSeconds":45,"pointsLimit":3,"scoring":{"actions":[
             {"value":1,"label":"Sacar del cuadrado"},{"value":1,"label":"Llegar a la espalda"},
             {"value":1,"label":"Derribar"}],
             "warningPoints":[0],"warningsToDisqualify":0,"superiorityGap":0,"pointsAfterTime":true,
             "disqualificationScores":false,"oneHandWarnings":false,"finishes":[],"tiebreaks":["REFEREE"],
             "classification":[]}}""";

    @Autowired
    ParticipantRepository participants;

    @Autowired
    EventPackageService packages;

    @Autowired
    JsonMapper json;

    UUID category;
    List<UUID> tests;
    List<UUID> fighters = new ArrayList<>();

    @BeforeEach
    void aGroupOfTwoTests() throws Exception {
        var body = call(
                        put("/api/v1/events/" + eventId + "/tests")
                                .content("{\"tests\":[" + DUEL + "," + STANDING + "]}"),
                        "club1")
                .andExpect(status().isOk())
                .andReturn()
                .getResponse()
                .getContentAsString();
        List<String> ids = JsonPath.read(body, "$[*].id");
        tests = ids.stream().map(UUID::fromString).toList();
        category = jdbc.sql("select id from event_category where event_id = ? and name = '4-6'")
                .param(eventId)
                .query(UUID.class)
                .single();
        categoryTests("[\"%s\",\"%s\"]".formatted(tests.get(0), tests.get(1))).andExpect(status().isOk());
        for (int i = 0; i < 4; i++) {
            var participant = new Participant(eventId, clock.instant());
            participant.update("Peque" + i, "Prueba", LocalDate.of(2022, 3, 1), 110, true);
            fighters.add(participants.save(participant).getId());
        }
        var members = fighters.stream().map(id -> "\"" + id + "\"").collect(Collectors.joining(","));
        call(post("/api/v1/events/" + eventId + "/groups").content("""
                                {"categoryId":"%s","groups":[{"participantIds":[%s]}]}""".formatted(category, members)), "ayudante1")
                .andExpect(status().isCreated());
    }

    @Test
    void theGroupFightsEveryPairOncePerTestInTheCategorysOrder() {
        var rows = jdbc.sql("select modality_id from fight_match where event_id = ? order by order_index")
                .param(eventId)
                .query(UUID.class)
                .list();

        assertThat(rows).hasSize(12);
        assertThat(rows.subList(0, 6)).containsOnly(tests.get(0));
        assertThat(rows.subList(6, 12)).containsOnly(tests.get(1));
    }

    @Test
    void theDuelHasNoClockAndTheFirstCatchWins() throws Exception {
        var match = match(0);
        call(get(path(match)), "club1")
                .andExpect(jsonPath("$.test").value("El duelo"))
                .andExpect(jsonPath("$.lengthSeconds").value(0))
                .andExpect(jsonPath("$.pointsLimit").value(1))
                .andExpect(jsonPath("$.scoring.actions[0].label").value("Atrapar el kombo"));
        act(match, "START", null, null).andExpect(status().isOk());
        clock.advance(java.time.Duration.ofMinutes(5));

        act(match, "CLOCK_ADJUST", null, null).andExpect(status().isConflict());
        act(match, "POINT", "BLUE", null)
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.endReason").value("POINTS"))
                .andExpect(jsonPath("$.winner").value("BLUE"));
    }

    @Test
    void standingWrestlingAsksWhichActionScored() throws Exception {
        var match = match(6);
        call(get(path(match)), "club1")
                .andExpect(jsonPath("$.test").value("Lucha pie"))
                .andExpect(jsonPath("$.lengthSeconds").value(45))
                .andExpect(jsonPath("$.pointsLimit").value(3));
        act(match, "START", null, null).andExpect(status().isOk());

        act(match, "POINT", "RED", null).andExpect(status().isConflict());
        act(match, "POINT", "RED", "Derribar")
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.red.points").value(1))
                .andExpect(jsonPath("$.timeline[1].reason").value("Derribar"));
    }

    @Test
    void aCategoryWithGroupsKeepsItsTestsAndAPlayedTestItsRules() throws Exception {
        categoryTests("[\"%s\"]".formatted(tests.get(1)))
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.code").value("TESTS_IN_USE"));
        var match = match(0);
        act(match, "START", null, null).andExpect(status().isOk());

        var renamed = "{\"id\":\"%s\",%s".formatted(tests.get(0), DUEL.strip().substring(1));
        call(
                        put("/api/v1/events/" + eventId + "/tests")
                                .content("{\"tests\":[" + renamed.replace("El duelo", "Duelo") + "," + "{\"id\":\""
                                        + tests.get(1) + "\","
                                        + STANDING.strip().substring(1) + "]}"),
                        "club1")
                .andExpect(status().isOk());
        call(
                        put("/api/v1/events/" + eventId + "/tests")
                                .content("{\"tests\":[" + renamed.replace("\"pointsLimit\":1", "\"pointsLimit\":2")
                                        + ",{\"id\":\"" + tests.get(1) + "\","
                                        + STANDING.strip().substring(1) + "]}"),
                        "club1")
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.code").value("TEST_RULES_LOCKED"));
    }

    @Test
    void theHallPackageCarriesTheTestsOfTheEventTheCategoryAndEachMatch() throws Exception {
        act(match(0), "START", null, null).andExpect(status().isOk());
        var exported = packages.export(eventId, accountId("club1"));

        assertThat(exported.schemaVersion()).isEqualTo(5);
        assertThat(exported.event().tests())
                .extracting(EventPackage.TestEntry::name)
                .containsExactly("El duelo", "Lucha pie");
        assertThat(exported.categories())
                .filteredOn(c -> c.name().equals("4-6"))
                .singleElement()
                .extracting(EventPackage.Category::tests)
                .isEqualTo(List.of("El duelo", "Lucha pie"));
        jdbc.sql("truncate account cascade").update();

        packages.load(json.writeValueAsBytes(exported));
        var loadedId = jdbc.sql("select id from event").query(UUID.class).single();
        var loaded = packages.export(loadedId, accountId("club1"));

        assertThat(loaded.event().tests()).isEqualTo(exported.event().tests());
        assertThat(loaded.categories()).isEqualTo(exported.categories());
        assertThat(loaded.results().matches())
                .extracting(m -> m.orderIndex() + " " + m.test() + " " + m.status())
                .isEqualTo(exported.results().matches().stream()
                        .map(m -> m.orderIndex() + " " + m.test() + " " + m.status())
                        .toList());
    }

    // The mat plays the duel with every group first; standing wrestling only once the duel is over.
    @Test
    void theMatPlaysTheNextTestOnlyWhenTheCurrentOneIsOver() throws Exception {
        var mat = jdbc.sql("select mat_id from fight_match where event_id = ? limit 1")
                .param(eventId)
                .query(UUID.class)
                .single();
        finish(0, 4);

        board(mat)
                .andExpect(jsonPath("$.recommendedMatchId").value(match(5).toString()))
                .andExpect(jsonPath("$.matches[?(@.order == 6)].waitReason").value("LATER_TEST"))
                // Only a hint: a stalled duel does not hold the mat.
                .andExpect(jsonPath("$.matches[?(@.order == 6)].available").value(true));

        finish(5, 5);
        var next = JsonPath.<String>read(
                board(mat).andReturn().getResponse().getContentAsString(), "$.recommendedMatchId");
        assertThat(jdbc.sql("select order_index from fight_match where id = ?")
                        .param(UUID.fromString(next))
                        .query(Integer.class)
                        .single())
                .isGreaterThanOrEqualTo(6);
        board(mat)
                .andExpect(
                        jsonPath("$.matches[?(@.waitReason == 'LATER_TEST')]").isEmpty());
    }

    // Played an hour ago, so nobody is still resting.
    private void finish(int fromOrder, int toOrder) {
        jdbc.sql("update fight_match set status = 'FINISHED', started_at = ?, finished_at = ?, winner_side = 'RED',"
                        + " end_reason = 'POINTS' where event_id = ? and order_index between ? and ?")
                .params(
                        java.sql.Timestamp.from(clock.instant().minusSeconds(3700)),
                        java.sql.Timestamp.from(clock.instant().minusSeconds(3600)),
                        eventId,
                        fromOrder,
                        toOrder)
                .update();
    }

    private ResultActions board(UUID mat) throws Exception {
        return call(get("/api/v1/mats/" + mat + "/board"), "club1").andExpect(status().isOk());
    }

    private UUID match(int orderIndex) {
        return jdbc.sql("select id from fight_match where event_id = ? and order_index = ?")
                .params(eventId, orderIndex)
                .query(UUID.class)
                .single();
    }

    private ResultActions categoryTests(String testIds) throws Exception {
        return call(
                put("/api/v1/events/" + eventId + "/categories").content("""
                        {"categories":[{"id":"%s","name":"4-6","minAge":4,"maxAge":6,"format":"INDIVIDUAL",
                         "testIds":%s}]}""".formatted(category, testIds)), "club1");
    }

    private static String path(UUID match) {
        return "/api/v1/matches/" + match;
    }

    private ResultActions act(UUID match, String type, String side, String reason) throws Exception {
        return call(
                post(path(match) + "/events").content("""
                        {"type":"%s","side":%s,"reason":%s,"knownEvents":%d,"deltaMs":%s}""".formatted(
                                type,
                                side == null ? "null" : "\"" + side + "\"",
                                reason == null ? "null" : "\"" + reason + "\"",
                                knownEvents(match),
                                type.equals("CLOCK_ADJUST") ? "10000" : "null")),
                "arbitro1");
    }
}
