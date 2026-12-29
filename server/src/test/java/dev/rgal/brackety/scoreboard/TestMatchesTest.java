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
import java.time.Duration;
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
             "disqualificationScores":false,"oneHandWarnings":false,"finishes":[],"tiebreaks":["MAT_MANAGER"],
             "classification":[]}}""";
    private static final String STANDING = """
            {"name":"Lucha pie","matchSeconds":45,"pointsLimit":3,"scoring":{"actions":[
             {"value":1,"label":"Sacar del cuadrado"},{"value":1,"label":"Llegar a la espalda"},
             {"value":1,"label":"Derribar"}],
             "warningPoints":[0],"warningsToDisqualify":0,"superiorityGap":0,"pointsAfterTime":true,
             "disqualificationScores":false,"oneHandWarnings":false,"finishes":[],"tiebreaks":["MAT_MANAGER"],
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

    // Raul's mobile design: "prueba 2 de 2", "Combate 3 de 6" and each fighter's rest since their last match.
    @Test
    void theScoreboardSaysWhichTestAndMatchAndEachFightersRest() throws Exception {
        finish(6, 7);
        var played = jdbc.sql("select red_participant_id from fight_match where event_id = ? and order_index = 6")
                .param(eventId)
                .query(UUID.class)
                .single();
        var next = jdbc.sql("select id from fight_match where event_id = ? and order_index > 7"
                        + " and (red_participant_id = ? or blue_participant_id = ?) order by order_index limit 1")
                .params(eventId, played, played)
                .query(UUID.class)
                .single();
        var corner = jdbc.sql("select case when red_participant_id = ? then 'red' else 'blue' end from fight_match"
                        + " where id = ?")
                .params(played, next)
                .query(String.class)
                .single();

        call(get(path(next)), "club1")
                .andExpect(jsonPath("$.progress.test").value(2))
                .andExpect(jsonPath("$.progress.tests").value(2))
                .andExpect(jsonPath("$.progress.match").value(3))
                .andExpect(jsonPath("$.progress.matches").value(6))
                .andExpect(jsonPath("$." + corner + ".lastMatchEnd")
                        .value(clock.instant().minusSeconds(3600).toString()))
                // Rested long ago: nothing to wait for.
                .andExpect(jsonPath("$.readyAt").doesNotExist());
        call(get(path(match(0))), "club1")
                .andExpect(jsonPath("$.progress.test").value(1))
                .andExpect(jsonPath("$.progress.match").value(1));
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
    void aCategoryWithGroupsKeepsItsTests() throws Exception {
        categoryTests("[\"%s\"]".formatted(tests.get(1)))
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.code").value("TESTS_IN_USE"));
    }

    // TR-1 (Trofeo de Navidad, 2026-12-20): a test could not be edited once one of its matches had started.
    @Test
    void aTestEditedMidCompetitionOnlyChangesTheMatchesStillToStart() throws Exception {
        var played = match(0);
        play(played);
        clock.advance(Duration.ofHours(1));
        var fighting = match(1);
        act(fighting, "START", null, null).andExpect(status().isOk());

        saveTests(DUEL.replace("\"pointsLimit\":1", "\"pointsLimit\":2").replace("Atrapar el kombo", "Tocar el kombo"))
                .andExpect(status().isOk());

        for (var started : List.of(played, fighting)) {
            call(get(path(started)), "club1")
                    .andExpect(jsonPath("$.pointsLimit").value(1))
                    .andExpect(jsonPath("$.scoring.actions[0].label").value("Atrapar el kombo"));
        }
        act(fighting, "POINT", "RED", null)
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.endReason").value("POINTS"));
        act(fighting, "FINISH", null, null).andExpect(status().isOk());
        clock.advance(Duration.ofHours(1));
        var next = match(2);
        call(get(path(next)), "club1").andExpect(jsonPath("$.pointsLimit").value(2));
        act(next, "START", null, null).andExpect(status().isOk());
        act(next, "POINT", "RED", null)
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.endReason").doesNotExist())
                .andExpect(jsonPath("$.scoring.actions[0].label").value("Tocar el kombo"));
    }

    @Test
    void aCancelledMatchStartsAgainByTheNewRules() throws Exception {
        var match = match(0);
        act(match, "START", null, null).andExpect(status().isOk());
        saveTests(DUEL.replace("\"pointsLimit\":1", "\"pointsLimit\":2")).andExpect(status().isOk());

        act(match, "CANCEL", null, "Empezado por error").andExpect(status().isOk());

        call(get(path(match)), "club1").andExpect(jsonPath("$.pointsLimit").value(2));
    }

    // The category gets a variant of the test: its matches follow it, those started by the rules they had.
    @Test
    void aCategoryWithGroupsMayGetItsOwnRulesForATestAndLoseThemAgain() throws Exception {
        var started = match(0);
        act(started, "START", null, null).andExpect(status().isOk());
        var varied = DUEL.strip()
                .replaceFirst("}$", "")
                .concat(",\"plays\":[{\"categoryId\":\"%s\",\"pointsLimit\":4}]}".formatted(category));

        saveTests(varied).andExpect(status().isOk());

        call(get(path(started)), "club1")
                .andExpect(jsonPath("$.pointsLimit").value(1))
                .andExpect(jsonPath("$.progress.test").value(1));
        call(get(path(match(1))), "club1").andExpect(jsonPath("$.pointsLimit").value(4));

        saveTests(DUEL.strip()
                        .replaceFirst("}$", "")
                        .concat(",\"plays\":[{\"categoryId\":\"%s\"}]}".formatted(category)))
                .andExpect(status().isOk());

        call(get(path(started)), "club1").andExpect(jsonPath("$.progress.test").value(1));
        call(get(path(match(1))), "club1").andExpect(jsonPath("$.pointsLimit").value(1));
    }

    @Test
    void theHallPackageCarriesTheRulesEachMatchWasStartedBy() throws Exception {
        play(match(0));
        saveTests(DUEL.replace("\"pointsLimit\":1", "\"pointsLimit\":2")).andExpect(status().isOk());
        var exported = packages.export(eventId, accountId("club1"));
        assertThat(exported.results().matches().getFirst().rules().pointsLimit())
                .isEqualTo(1);
        jdbc.sql("truncate account cascade").update();

        packages.load(json.writeValueAsBytes(exported));

        var loaded = packages.export(
                jdbc.sql("select id from event").query(UUID.class).single(), accountId("club1"));
        assertThat(loaded.results().matches().getFirst().rules())
                .isEqualTo(exported.results().matches().getFirst().rules());
        assertThat(loaded.results().matches().getLast().rules()).isNull();
    }

    /** Fought and won by its first point. */
    private void play(UUID match) throws Exception {
        act(match, "START", null, null).andExpect(status().isOk());
        act(match, "POINT", "RED", null).andExpect(status().isOk());
        act(match, "FINISH", null, null).andExpect(status().isOk());
    }

    /** Saves the event's two tests, the first one as {@code duel}. */
    private ResultActions saveTests(String duel) throws Exception {
        var withId = "{\"id\":\"%s\",".formatted(tests.get(0)) + duel.strip().substring(1);
        return call(
                put("/api/v1/events/" + eventId + "/tests")
                        .content("{\"tests\":[" + withId + ",{\"id\":\"" + tests.get(1) + "\","
                                + STANDING.strip().substring(1) + "]}"),
                "club1");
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

    @Test
    void theBoardSaysEachMatchsTestAndWhenThePlayedOnesEnded() throws Exception {
        var mat = jdbc.sql("select mat_id from fight_match where event_id = ? limit 1")
                .param(eventId)
                .query(UUID.class)
                .single();
        finish(0, 0);

        board(mat)
                .andExpect(jsonPath("$.matches[?(@.order == 0)].test").value("El duelo"))
                .andExpect(jsonPath("$.matches[?(@.order == 0)].testNumber").value(1))
                .andExpect(jsonPath("$.matches[?(@.order == 0)].tests").value(2))
                .andExpect(jsonPath("$.matches[?(@.order == 0)].finishedAt").isNotEmpty())
                .andExpect(jsonPath("$.matches[?(@.order == 6)].test").value("Lucha pie"))
                .andExpect(jsonPath("$.matches[?(@.order == 6)].testNumber").value(2));
    }

    // Over both tests: the first wins everything, the second and third win the same with the same points and no
    // warnings (each beats the other once), the last wins nothing.
    @Test
    void aTieForSecondWaitsForTheMatManagerAndTheirChoiceIsKept() throws Exception {
        playGroup();
        var standings = "/api/v1/events/" + eventId + "/groups/" + group() + "/standings";

        call(get(standings), "ayudante1")
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.complete").value(true))
                .andExpect(jsonPath("$.awaitsMatManager").value(true))
                .andExpect(
                        jsonPath("$.rows[0].competitorId").value(fighters.get(0).toString()))
                .andExpect(jsonPath("$.rows[0].wins").value(6))
                .andExpect(jsonPath("$.rows[0].place").value(1))
                .andExpect(jsonPath("$.rows[1].place").value(2))
                .andExpect(jsonPath("$.rows[1].tied").value(true))
                .andExpect(jsonPath("$.rows[2].place").value(2))
                .andExpect(jsonPath("$.rows[3].place").value(3));
        var tiebreak = "/api/v1/events/" + eventId + "/groups/" + group() + "/tiebreak";
        var order = "{\"order\":[\"%s\",\"%s\"]}".formatted(fighters.get(2), fighters.get(1));
        call(put(tiebreak).content(order), "ayudante1").andExpect(status().isForbidden());
        call(put(tiebreak).content("{\"order\":[\"%s\"]}".formatted(fighters.get(2))), "arbitro1")
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.code").value("NOT_THE_TIE"));

        call(put(tiebreak).content(order), "arbitro1")
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.awaitsMatManager").value(false))
                .andExpect(
                        jsonPath("$.rows[1].competitorId").value(fighters.get(2).toString()))
                .andExpect(jsonPath("$.rows[1].place").value(2))
                .andExpect(
                        jsonPath("$.rows[2].competitorId").value(fighters.get(1).toString()))
                .andExpect(jsonPath("$.rows[2].place").value(3));
        assertThat(jdbc.sql("select count(*) from group_tiebreak where decided_by = ?")
                        .param(accountId("arbitro1"))
                        .query(Integer.class)
                        .single())
                .isEqualTo(2);
    }

    // A category whose ties go to a tiebreak match (Ajustes, «Podios y empates»): the mat manager adds it, it is fought
    // on
    // the group's mat and it only orders the tied ones.
    @Test
    void aTieOfACategoryWithTiebreakMatchesIsFoughtOnTheGroupsMat() throws Exception {
        call(
                        put("/api/v1/events/" + eventId + "/categories")
                                .content("""
                        {"categories":[{"id":"%s","name":"4-6","minAge":4,"maxAge":6,"format":"INDIVIDUAL",
                         "testIds":["%s","%s"],
                         "podium":{"firsts":1,"seconds":1,"thirds":2,"tie":"MATCH"}}]}""".formatted(category, tests.get(0), tests.get(1))),
                        "club1")
                .andExpect(status().isOk());
        playGroup();
        var group = "/api/v1/events/" + eventId + "/groups/" + group();

        call(get(group + "/standings"), "club1")
                .andExpect(jsonPath("$.pendingTie").value("MATCH"))
                .andExpect(jsonPath("$.awaitsMatManager").value(true))
                .andExpect(jsonPath("$.rows[1].tied").value(true))
                .andExpect(jsonPath("$.rows[3].place").value(3));
        call(
                        put(group + "/tiebreak")
                                .content("{\"order\":[\"%s\",\"%s\"]}".formatted(fighters.get(2), fighters.get(1))),
                        "club1")
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.code").value("NOT_THE_TIE"));
        call(post(group + "/tiebreak-matches"), "ayudante1").andExpect(status().isForbidden());
        call(post(group + "/tiebreak-matches"), "arbitro1")
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.pendingTie").value("MATCH_RUNNING"));
        call(post(group + "/tiebreak-matches"), "arbitro1")
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.code").value("NO_TIEBREAK_DUE"));

        var tiebreak = jdbc.sql("select id, red_participant_id, mat_id, modality_id, order_index from fight_match"
                        + " where event_id = ? and tiebreak")
                .param(eventId)
                .query((rs, i) -> new Object[] {
                    rs.getObject(1, UUID.class),
                    rs.getObject(2, UUID.class),
                    rs.getObject(3, UUID.class),
                    rs.getObject(4, UUID.class),
                    rs.getInt(5)
                })
                .single();
        assertThat(tiebreak[2])
                .isEqualTo(jdbc.sql("select mat_id from fight_group where id = ?")
                        .param(group())
                        .query(UUID.class)
                        .single());
        assertThat(tiebreak[3]).isEqualTo(tests.get(0));
        assertThat(tiebreak[4]).isEqualTo(12);
        var thirdWins = fighters.get(2).equals(tiebreak[1]) ? "RED" : "BLUE";
        jdbc.sql("update fight_match set status = 'FINISHED', started_at = now(), finished_at = now(), winner_side = ?,"
                        + " end_reason = 'POINTS' where id = ?")
                .params(thirdWins, tiebreak[0])
                .update();

        call(get(group + "/standings"), "club1")
                .andExpect(jsonPath("$.pendingTie").doesNotExist())
                .andExpect(
                        jsonPath("$.rows[1].competitorId").value(fighters.get(2).toString()))
                .andExpect(jsonPath("$.rows[1].place").value(2))
                .andExpect(jsonPath("$.rows[1].wins").value(3))
                .andExpect(jsonPath("$.rows[2].place").value(3));
        assertThat(jdbc.sql("select count(*) from fight_match where event_id = ? and tiebreak and status = 'FINISHED'")
                        .param(eventId)
                        .query(Integer.class)
                        .single())
                .isEqualTo(1);
    }

    @Test
    void fewerWarningsBreakTheTieBeforeTheMatManager() throws Exception {
        playGroup();
        var warned = jdbc.sql("select id from fight_match where event_id = ? and red_participant_id = ? limit 1")
                .params(eventId, fighters.get(1))
                .query(UUID.class)
                .single();
        jdbc.sql("insert into match_event (id, match_id, position, type, side, reason, at, clock_ms)"
                        + " values (?, ?, 1, 'WARNING', 'RED', 'Agarre', now(), 0)")
                .params(UUID.randomUUID(), warned)
                .update();

        call(get("/api/v1/events/" + eventId + "/groups/" + group() + "/standings"), "club1")
                .andExpect(jsonPath("$.awaitsMatManager").value(false))
                .andExpect(
                        jsonPath("$.rows[1].competitorId").value(fighters.get(2).toString()))
                .andExpect(jsonPath("$.rows[1].place").value(2))
                .andExpect(jsonPath("$.rows[2].warnings").value(1))
                .andExpect(jsonPath("$.rows[2].place").value(3));
    }

    // The medal table: only finished groups, each with its category and who gets which medal.
    @Test
    void theMedalTableSeesFinishedGroupsWithTheirMedals() throws Exception {
        var podiums = "/api/v1/events/" + eventId + "/podiums";
        call(get(podiums), "club1")
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.length()").value(0));

        playGroup();

        call(get(podiums), "club1")
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.length()").value(1))
                .andExpect(jsonPath("$[0].groupId").value(group().toString()))
                .andExpect(jsonPath("$[0].categoryName").value("4-6"))
                .andExpect(jsonPath("$[0].finishedAt").isNotEmpty())
                .andExpect(jsonPath("$[0].awaitsMatManager").value(true))
                .andExpect(jsonPath("$[0].places[0].name").value("Peque0 Prueba"))
                .andExpect(jsonPath("$[0].places[0].place").value(1))
                .andExpect(jsonPath("$[0].places[1].tied").value(true))
                .andExpect(jsonPath("$[0].places[3].place").value(3));
    }

    // «Resultados» lists every group, not begun ones too, with how far it is and the tie that waits.
    @Test
    void theClubSeesEveryGroupWithItsStateAndTheTieThatWaits() throws Exception {
        var results = "/api/v1/events/" + eventId + "/group-results";
        call(get(results), "club1")
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.length()").value(1))
                .andExpect(jsonPath("$[0].groupId").value(group().toString()))
                .andExpect(jsonPath("$[0].categoryName").value("4-6"))
                .andExpect(jsonPath("$[0].state").value("TODO"))
                .andExpect(jsonPath("$[0].played").value(0))
                .andExpect(jsonPath("$[0].pendingTie").doesNotExist())
                .andExpect(jsonPath("$[0].rows.length()").value(4));

        playGroup();

        call(get(results), "club1")
                .andExpect(status().isOk())
                .andExpect(jsonPath("$[0].state").value("DONE"))
                .andExpect(jsonPath("$[0].played").value(matchCount()))
                .andExpect(jsonPath("$[0].finishedAt").isNotEmpty())
                .andExpect(jsonPath("$[0].pendingTie").value("DECIDE"))
                .andExpect(jsonPath("$[0].rows[0].name").value("Peque0 Prueba"))
                .andExpect(jsonPath("$[0].rows[0].position").value(1))
                .andExpect(jsonPath("$[0].rows[1].tied").value(true))
                .andExpect(jsonPath("$[0].rows[1].competitorId").isNotEmpty());
        // Each row carries the table's numbers, the same as the group's «Clasificación».
        var table = call(get("/api/v1/events/" + eventId + "/groups/" + group() + "/standings"), "club1")
                .andReturn()
                .getResponse()
                .getContentAsString();
        call(get(results), "club1")
                .andExpect(jsonPath("$[0].rows[0].wins").value((int) JsonPath.read(table, "$.rows[0].wins")))
                .andExpect(jsonPath("$[0].rows[0].points").value((int) JsonPath.read(table, "$.rows[0].points")))
                .andExpect(jsonPath("$[0].rows[0].warnings").value((int) JsonPath.read(table, "$.rows[0].warnings")));
        call(get(results), "ayudante1").andExpect(status().isForbidden());
    }

    private int matchCount() {
        return jdbc.sql("select count(*) from fight_match where event_id = ?")
                .param(eventId)
                .query(Integer.class)
                .single();
    }

    // A helper for the medals sees them and, like VIEW, the groups (Raul, 2026-12-14), but changes nothing else.
    @Test
    void thePodiumsPermissionOpensTheMedalsAndTheGroupsToAHelper() throws Exception {
        playGroup();
        var podiums = "/api/v1/events/" + eventId + "/podiums";
        call(get(podiums), "ayudante1").andExpect(status().isForbidden());

        call(
                        put("/api/v1/events/" + eventId + "/staff/" + accountId("ayudante1") + "/permissions")
                                .content("{\"permissions\":[\"PODIUMS\"]}"),
                        "club1")
                .andExpect(status().is2xxSuccessful());

        call(get(podiums), "ayudante1")
                .andExpect(status().isOk())
                .andExpect(jsonPath("$[0].places.length()").value(4));
        call(get("/api/v1/events/" + eventId + "/participants"), "ayudante1").andExpect(status().isForbidden());
        call(get("/api/v1/events/" + eventId + "/groups/" + group() + "/standings"), "ayudante1")
                .andExpect(status().isOk());
        assertThat(jdbc.sql("select permissions from event_staff_permissions where account_id = ?")
                        .param(accountId("ayudante1"))
                        .query(String.class)
                        .single())
                .isEqualTo("PODIUMS,VIEW");
    }

    // «Premios entregados»: anyone who sees the podiums marks it, everyone sees who and when, and it can be undone.
    @Test
    void theMedalTableMarksAGroupDeliveredAndUndoesIt() throws Exception {
        playGroup();
        var podiums = "/api/v1/events/" + eventId + "/podiums";
        var delivered = podiums + "/" + group() + "/delivered";
        var yes = "{\"delivered\":true}";
        call(
                        put("/api/v1/events/" + eventId + "/staff/" + accountId("ayudante1") + "/permissions")
                                .content("{\"permissions\":[\"PODIUMS\"]}"),
                        "club1")
                .andExpect(status().is2xxSuccessful());

        call(post(delivered).content(yes), "ayudante1")
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.code").value("PODIUM_AWAITS_MAT_MANAGER"));

        var warned = jdbc.sql("select id from fight_match where event_id = ? and red_participant_id = ? limit 1")
                .params(eventId, fighters.get(1))
                .query(UUID.class)
                .single();
        jdbc.sql("insert into match_event (id, match_id, position, type, side, reason, at, clock_ms)"
                        + " values (?, ?, 1, 'WARNING', 'RED', 'Agarre', now(), 0)")
                .params(UUID.randomUUID(), warned)
                .update();

        call(post(delivered).content(yes), "ayudante1").andExpect(status().isNoContent());
        // Sent again from a device that was offline: still the first one who marked it.
        call(post(delivered).content(yes), "club1").andExpect(status().isNoContent());
        assertThat(jdbc.sql("select delivered_by from fight_group where id = ?")
                        .param(group())
                        .query(UUID.class)
                        .single())
                .isEqualTo(accountId("ayudante1"));
        call(get(podiums), "club1")
                .andExpect(jsonPath("$[0].deliveredAt").isNotEmpty())
                .andExpect(jsonPath("$[0].deliveredBy").value("ayudante1"));

        // Handed out, its results are locked: no tie decision, no reopened match.
        var group = "/api/v1/events/" + eventId + "/groups/" + group();
        call(
                        put(group + "/tiebreak")
                                .content("{\"order\":[\"%s\",\"%s\"]}".formatted(fighters.get(2), fighters.get(1))),
                        "club1")
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.code").value("MEDALS_DELIVERED"));
        call(post(group + "/tiebreak-matches"), "club1")
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.code").value("MEDALS_DELIVERED"));
        var reopen = post("/api/v1/matches/" + warned + "/events")
                .content("{\"type\":\"REOPEN\",\"reason\":\"Punto sin anotar\",\"knownEvents\":1}");
        call(reopen, "arbitro1")
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.code").value("MEDALS_DELIVERED"));
        assertThat(jdbc.sql("select count(*) from match_event where match_id = ?")
                        .param(warned)
                        .query(Integer.class)
                        .single())
                .isEqualTo(1);

        call(post(delivered).content("{\"delivered\":false}"), "club1").andExpect(status().isNoContent());
        call(get(podiums), "ayudante1")
                .andExpect(jsonPath("$[0].deliveredAt").doesNotExist())
                .andExpect(jsonPath("$[0].deliveredBy").doesNotExist());
        assertThat(jdbc.sql("select count(*) from fight_group where id = ? and delivered_by is null")
                        .param(group())
                        .query(Integer.class)
                        .single())
                .isEqualTo(1);
        // Undone, it can be edited again: the lock is gone, whatever else the rules say.
        call(post(group + "/tiebreak-matches"), "club1")
                .andExpect(jsonPath("$.code").value("NO_TIEBREAK_DUE"));

        call(post(podiums + "/" + UUID.randomUUID() + "/delivered").content(yes), "club1")
                .andExpect(status().isNotFound());
        call(
                        put("/api/v1/events/" + eventId + "/staff/" + accountId("ayudante1") + "/permissions")
                                .content("{\"permissions\":[]}"),
                        "club1")
                .andExpect(status().is2xxSuccessful());
        call(post(delivered).content(yes), "ayudante1").andExpect(status().isForbidden());
    }

    // The strongest wins; between the second and third fighters, the duel goes to one and standing to the other.
    private void playGroup() {
        var rows = jdbc.sql("select id, red_participant_id, blue_participant_id, order_index from fight_match"
                        + " where event_id = ?")
                .param(eventId)
                .query((rs, i) -> new Object[] {
                    rs.getObject(1, UUID.class), rs.getObject(2, UUID.class), rs.getObject(3, UUID.class), rs.getInt(4)
                })
                .list();
        for (var row : rows) {
            var red = fighters.indexOf((UUID) row[1]);
            var blue = fighters.indexOf((UUID) row[2]);
            var duel = (int) row[3] < 6;
            boolean redWins = (red == 1 && blue == 2) || (red == 2 && blue == 1) ? (red == 1) == duel : red < blue;
            jdbc.sql("update fight_match set status = 'FINISHED', started_at = now(), finished_at = now(),"
                            + " winner_side = ?, end_reason = 'POINTS', red_score = ?, blue_score = ? where id = ?")
                    .params(redWins ? "RED" : "BLUE", redWins ? 1 : 0, redWins ? 0 : 1, row[0])
                    .update();
        }
    }

    private UUID group() {
        return jdbc.sql("select id from fight_group where event_id = ?")
                .param(eventId)
                .query(UUID.class)
                .single();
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
