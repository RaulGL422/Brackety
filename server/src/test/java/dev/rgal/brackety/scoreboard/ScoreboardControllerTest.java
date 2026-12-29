package dev.rgal.brackety.scoreboard;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.hasSize;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.content;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.time.Duration;
import java.util.UUID;
import org.junit.jupiter.api.Test;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.ResultActions;

class ScoreboardControllerTest extends ScoreboardApiTest {

    @Test
    void theClockRunsOnTheServerAndTheMatchFinishesWhenTheTimeIsOver() throws Exception {
        var match = match(young, 0, 1);

        event(match, "START")
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.running").value(true));
        clock.advance(Duration.ofSeconds(30));
        event(match, "POINT", "RED");
        event(match, "POINT", "RED");
        event(match, "STOP")
                .andExpect(jsonPath("$.running").value(false))
                .andExpect(jsonPath("$.remainingMs").value(30_000))
                .andExpect(jsonPath("$.red.points").value(2));
        event(match, "FINISH").andExpect(status().isConflict());

        event(match, "START");
        clock.advance(Duration.ofMinutes(5));
        call(get(path(match)), "arbitro1")
                .andExpect(jsonPath("$.remainingMs").value(0))
                .andExpect(jsonPath("$.running").value(false))
                .andExpect(jsonPath("$.endReason").value("TIME"));
        // The last action's point, at 0:00 (F1-3), and a warning: conduct after the bell counts.
        event(match, "POINT", "BLUE")
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.blue.points").value(1));
        event(match, "WARNING", "RED", "Agarre")
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.red.warnings").value(1));
        event(match, "FINISH")
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.status").value("FINISHED"));
        event(match, "UNDO").andExpect(status().isConflict());
        call(get("/api/v1/mats/" + matOf(match) + "/board"), "arbitro1")
                .andExpect(jsonPath("$.recommendedMatchId")
                        .value(match(young, 2, 3).toString()));

        call(get(path(match)), "club1")
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.timeline", hasSize(8)))
                .andExpect(jsonPath("$.timeline[1].type").value("POINT"))
                .andExpect(jsonPath("$.timeline[1].actor").value("arbitro1"))
                .andExpect(jsonPath("$.timeline[1].clockMs").value(30_000))
                .andExpect(jsonPath("$.timeline[1].overtime").value(false))
                .andExpect(jsonPath("$.timeline[5].type").value("POINT"))
                .andExpect(jsonPath("$.timeline[5].overtime").value(true));
        call(get("/api/v1/events/" + eventId + "/participants/" + young.get(1) + "/record"), "club1")
                .andExpect(jsonPath("$.matches[0].incidents[0].kind").value("OVERTIME_POINT"));
        var csv = call(get("/api/v1/events/" + eventId + "/export/timeline.csv"), "club1")
                .andReturn()
                .getResponse()
                .getContentAsString(java.nio.charset.StandardCharsets.UTF_8);
        assertThat(csv).containsOnlyOnce("Fuera de tiempo");
    }

    @Test
    void nothingIsScoredBeforeStart() throws Exception {
        var match = match(young, 0, 1);

        event(match, "POINT", "RED")
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.detail").value("The match has not started: press Start first."));
        event(match, "WARNING", "BLUE", "Salida").andExpect(status().isConflict());
        event(match, "DISQUALIFICATION", "BLUE", "Conducta").andExpect(status().isConflict());
        event(match, "START");
        event(match, "STOP");
        event(match, "POINT", "RED")
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.red.points").value(1));
    }

    @Test
    void fifteenPointsStopTheClockAndUndoingKeepsItStopped() throws Exception {
        var match = match(young, 0, 1);
        event(match, "START");
        for (int i = 0; i < 14; i++) {
            event(match, "POINT", "BLUE");
        }

        event(match, "POINT", "BLUE")
                .andExpect(jsonPath("$.endReason").value("POINTS"))
                .andExpect(jsonPath("$.running").value(false))
                .andExpect(jsonPath("$.timeline[16].type").value("STOP"))
                .andExpect(jsonPath("$.timeline[16].automatic").value(true));
        event(match, "UNDO")
                .andExpect(jsonPath("$.blue.points").value(14))
                .andExpect(jsonPath("$.endReason").doesNotExist())
                .andExpect(jsonPath("$.running").value(false))
                .andExpect(jsonPath("$.timeline[15].undone").value(true));
        event(match, "START").andExpect(jsonPath("$.running").value(true));
    }

    @Test
    void warningsNeedAReasonAndTheOneHandWarningIsOnlyForTheYoungest() throws Exception {
        var match = match(young, 0, 1);
        event(match, "START");

        event(match, "WARNING", "RED").andExpect(status().isBadRequest());
        event(match, "WARNING", "RED", "Pique")
                .andExpect(jsonPath("$.red.warnings").value(1));
        event(match, "ONE_HAND_WARNING", "RED", "Una mano");
        event(match, "ONE_HAND_WARNING", "RED", "Una mano")
                .andExpect(jsonPath("$.red.oneHandRule").value(true))
                .andExpect(jsonPath("$.red.oneHandWarnings").value(2))
                .andExpect(jsonPath("$.blue.points").value(1))
                .andExpect(jsonPath("$.timeline[3].gaveRivalPoint").value(true));
        event(match, "DISQUALIFICATION", "RED", "Conducta antideportiva")
                .andExpect(jsonPath("$.endReason").value("DISQUALIFICATION"))
                .andExpect(jsonPath("$.red.disqualified").value(true))
                .andExpect(jsonPath("$.running").value(false));

        var olderMatch = match(older, 0, 1);
        call(post(path(olderMatch) + "/events").content(body("START", null, null, 0)), "arbitro2");
        call(post(path(olderMatch) + "/events").content(body("ONE_HAND_WARNING", "RED", "Una mano", 1)), "arbitro2")
                .andExpect(status().isBadRequest());
    }

    @Test
    void twoTabsPressingAtOnceCountOnce() throws Exception {
        var match = match(young, 0, 1);
        event(match, "START");
        var seen = knownEvents(match);

        call(post(path(match) + "/events").content(body("POINT", "RED", null, seen)), "arbitro1")
                .andExpect(status().isOk());
        call(post(path(match) + "/events").content(body("POINT", "RED", null, seen)), "arbitro1")
                .andExpect(status().isConflict())
                .andExpect(content().contentTypeCompatibleWith(MediaType.APPLICATION_PROBLEM_JSON))
                .andExpect(jsonPath("$.code").value("MATCH_STALE"));

        call(get(path(match)), "arbitro1")
                .andExpect(jsonPath("$.red.points").value(1))
                .andExpect(jsonPath("$.review").doesNotExist());
    }

    @Test
    void withoutKnownEventsTheActionIsRefused() throws Exception {
        call(post(path(match(young, 0, 1)) + "/events").content("""
                                {"type":"START"}"""), "arbitro1")
                .andExpect(status().isBadRequest());
    }

    @Test
    void oneMatchAtATimePerMatAndAFighterCannotBeInTwo() throws Exception {
        event(match(young, 0, 1), "START");

        event(match(young, 2, 3), "START").andExpect(status().isConflict());
    }

    @Test
    void nobodyStartsAgainBeforeTheLeastRest() throws Exception {
        var first = match(young, 0, 1);
        event(first, "START");
        clock.advance(Duration.ofMinutes(5));
        event(first, "FINISH").andExpect(status().isOk());
        var finishedAt = clock.instant();
        // Fighter 0 again, as soon as the mat is free.
        var next = jdbc.sql("select id from fight_match where status = 'PENDING' and (red_participant_id = ?"
                        + " or blue_participant_id = ?) limit 1")
                .params(young.get(0), young.get(0))
                .query(UUID.class)
                .single();

        call(get(path(next)), "arbitro1")
                .andExpect(
                        jsonPath("$.readyAt").value(finishedAt.plusSeconds(30).toString()));
        event(next, "START")
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.code").value("FIGHTER_RESTING"));

        clock.advance(Duration.ofSeconds(30));
        call(get(path(next)), "arbitro1").andExpect(jsonPath("$.readyAt").doesNotExist());
        event(next, "START").andExpect(status().isOk());
    }

    @Test
    void onlyTheMatsMatManagerWritesAndTheClubOnlyReads() throws Exception {
        var match = match(young, 0, 1);

        call(post(path(match) + "/events").content(body("START", null, null, 0)), "arbitro2")
                .andExpect(status().isForbidden());
        call(post(path(match) + "/events").content(body("START", null, null, 0)), "club1")
                .andExpect(status().isForbidden());
        call(get(path(match)), "club1").andExpect(status().isOk());
        call(get(path(match)), "ayudante1").andExpect(status().isForbidden());
        call(get(path(match)), outsider(), PASSWORD).andExpect(status().isNotFound());
    }

    @Test
    void aPointTakenBackAndTheStoppedClockAdjustedAreUndoneLikeAnyAction() throws Exception {
        var match = match(young, 0, 1);
        event(match, "START");
        event(match, "POINT", "RED");
        event(match, "POINT", "RED");
        event(match, "POINT_REMOVED", "RED").andExpect(jsonPath("$.red.points").value(1));
        event(match, "POINT_REMOVED", "BLUE").andExpect(status().isConflict());
        event(match, "POINT_REMOVED").andExpect(status().isBadRequest());
        clock.advance(Duration.ofSeconds(30));

        adjust(match, 10_000).andExpect(status().isConflict());
        event(match, "STOP");
        event(match, "CLOCK_ADJUST").andExpect(status().isBadRequest());
        adjust(match, 10_000)
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.remainingMs").value(40_000))
                .andExpect(jsonPath("$.timeline[5].type").value("CLOCK_ADJUST"))
                .andExpect(jsonPath("$.timeline[5].deltaMs").value(10_000))
                .andExpect(jsonPath("$.timeline[5].clockMs").value(30_000));

        event(match, "UNDO")
                .andExpect(jsonPath("$.remainingMs").value(30_000))
                .andExpect(jsonPath("$.timeline[5].undone").value(true));
        event(match, "UNDO").andExpect(jsonPath("$.red.points").value(2));

        var timeline = call(get("/api/v1/events/" + eventId + "/export/timeline.csv"), "club1")
                .andReturn()
                .getResponse()
                .getContentAsString(java.nio.charset.StandardCharsets.UTF_8);
        assertThat(timeline).contains(";Ajuste del reloj;;;añade 10 s;arbitro1;;Sí");
        assertThat(timeline).contains(";Quitar punto;Rojo;");
    }

    @Test
    void aDisqualificationScoresTheLimitForTheRivalUntilUndone() throws Exception {
        var match = match(young, 0, 1);
        event(match, "START");
        event(match, "POINT", "BLUE");
        event(match, "POINT", "RED");
        event(match, "DISQUALIFICATION", "BLUE", "Golpe")
                .andExpect(jsonPath("$.endReason").value("DISQUALIFICATION"))
                .andExpect(jsonPath("$.red.points").value(15))
                .andExpect(jsonPath("$.blue.points").value(0))
                .andExpect(jsonPath("$.blue.disqualified").value(true));
        assertThat(jdbc.sql("select red_score from fight_match where id = ?")
                        .param(match)
                        .query(Integer.class)
                        .single())
                .isEqualTo(15);

        event(match, "UNDO")
                .andExpect(jsonPath("$.endReason").doesNotExist())
                .andExpect(jsonPath("$.red.points").value(1))
                .andExpect(jsonPath("$.blue.points").value(1));
    }

    @Test
    void theClubSetsLengthAndLimitAtAnyTimeAndStartedMatchesKeepTheirs() throws Exception {
        call(get(settings()), "club1")
                .andExpect(jsonPath("$.matchSeconds").value(60))
                .andExpect(jsonPath("$.pointsLimit").value(15));
        call(put(settings()).content(settingsJson(20, null)), "club1").andExpect(status().isBadRequest());
        call(put(settings()).content(settingsJson(1201, null)), "club1").andExpect(status().isBadRequest());
        call(put(settings()).content(settingsJson(150, 12)), "club1")
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.matchSeconds").value(150))
                .andExpect(jsonPath("$.pointsLimit").value(12));
        var match = match(young, 0, 1);
        call(get(path(match)), "arbitro1")
                .andExpect(jsonPath("$.lengthSeconds").value(150))
                .andExpect(jsonPath("$.pointsLimit").value(12));

        event(match, "START");
        call(put(settings()).content(settingsJson(120, 9)), "club1")
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.matchSeconds").value(120));
        call(get(path(match)), "arbitro1")
                .andExpect(jsonPath("$.lengthSeconds").value(150))
                .andExpect(jsonPath("$.pointsLimit").value(12));
        call(get(path(match(young, 2, 3))), "arbitro1")
                .andExpect(jsonPath("$.lengthSeconds").value(120))
                .andExpect(jsonPath("$.pointsLimit").value(9));

        event(match, "DISQUALIFICATION", "RED", "Golpe");
        event(match, "FINISH");
        call(put(settings()).content(settingsJson(180, 15)), "club1").andExpect(status().isOk());
        call(get(path(match)), "arbitro1")
                .andExpect(jsonPath("$.lengthSeconds").value(150))
                .andExpect(jsonPath("$.pointsLimit").value(12));
    }

    @Test
    void aMatWithMatchesToPlayKeepsAMatManager() throws Exception {
        var mat = jdbc.sql("select number from mat where id = ?")
                .param(matOf(match(young, 0, 1)))
                .query(Integer.class)
                .single();
        var matManagers = new java.util.ArrayList<String>();
        for (int i = 1; i <= 5; i++) {
            matManagers.add("\"" + accountId("arbitro" + i) + "\"");
        }
        var withoutMatManager = new java.util.ArrayList<>(matManagers);
        withoutMatManager.set(mat - 1, "null");
        call(put(settings()).content(matManagersJson(withoutMatManager)), "club1")
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.code").value("MAT_HAS_MATCHES"));

        // Another mat manager takes it: fine. A mat with nothing to play can be left without one.
        var swapped = new java.util.ArrayList<>(matManagers);
        var other = mat == 5 ? 4 : 5;
        swapped.set(mat - 1, matManagers.get(other - 1));
        swapped.set(other - 1, "null");
        call(put(settings()).content(matManagersJson(swapped)), "club1").andExpect(status().isOk());
    }

    private static String matManagersJson(java.util.List<String> matManagers) {
        return """
                {"name":"Fase 1","date":"2027-03-10","managersByMat":[%s]}""".formatted(String.join(",", matManagers));
    }

    private String settings() {
        return "/api/v1/events/" + eventId + "/settings";
    }

    private String settingsJson(Integer matchSeconds, Integer pointsLimit) {
        var matManagers = java.util.stream.IntStream.rangeClosed(1, 5)
                .mapToObj(i -> "\"" + accountId("arbitro" + i) + "\"")
                .collect(java.util.stream.Collectors.joining(","));
        return """
                {"name":"Fase 1","date":"2027-03-10","managersByMat":[%s],
                 "matchSeconds":%s,"pointsLimit":%s}""".formatted(matManagers, matchSeconds, pointsLimit);
    }

    private ResultActions adjust(UUID match, long deltaMs) throws Exception {
        return call(post(path(match) + "/events").content("""
                        {"type":"CLOCK_ADJUST","deltaMs":%d,"knownEvents":%d}""".formatted(deltaMs, knownEvents(match))), "arbitro1");
    }

    private ResultActions event(UUID match, String type) throws Exception {
        return event(match, type, null, null);
    }

    private ResultActions event(UUID match, String type, String side) throws Exception {
        return event(match, type, side, null);
    }

    private ResultActions event(UUID match, String type, String side, String reason) throws Exception {
        return call(post(path(match) + "/events").content(body(type, side, reason, knownEvents(match))), "arbitro1");
    }

    private static String body(String type, String side, String reason, int knownEvents) {
        return """
                {"type":"%s","side":%s,"reason":%s,"knownEvents":%d}""".formatted(type, quote(side), quote(reason), knownEvents);
    }

    private static String quote(String value) {
        return value == null ? "null" : "\"" + value + "\"";
    }
}
