package dev.rgal.brackety.scoreboard;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import dev.rgal.brackety.event.ScoringRules;
import dev.rgal.brackety.event.ScoringRules.Action;
import dev.rgal.brackety.event.ScoringRules.Repeat;
import dev.rgal.brackety.event.ScoringRules.Tiebreak;
import java.time.Duration;
import java.util.List;
import java.util.UUID;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.test.web.servlet.ResultActions;
import tools.jackson.databind.json.JsonMapper;

/**
 * Points that say which action scored, actions locked until another one or a reset, and the mat manager naming the winner
 * of a tie, through the API (Trofeo de Navidad, docs/producto/competicion-2026-12-20.md).
 */
class NamedActionsTest extends ScoreboardApiTest {

    static final ScoringRules GROUND = new ScoringRules(
            List.of(
                    new Action(2, "Inversión"),
                    new Action(3, "Inmovilización lateral", Repeat.UNTIL, List.of("Montada"), List.of()),
                    new Action(4, "Montada"),
                    new Action(4, "Montada trasera"),
                    new Action(
                            5,
                            "Juji gatame",
                            Repeat.FREE,
                            List.of(),
                            List.of("Inmovilización lateral", "Montada", "Montada trasera"))),
            List.of(0),
            0,
            0,
            true,
            false,
            false,
            List.of(),
            List.of(Tiebreak.LAST_TO_SCORE, Tiebreak.MAT_MANAGER),
            List.of());

    @Autowired
    JsonMapper json;

    UUID match;

    @BeforeEach
    void groundTest() {
        jdbc.sql("update modality set scoring = ?::jsonb where event_id = ?")
                .params(json.writeValueAsString(GROUND), eventId)
                .update();
        jdbc.sql("update modality_rules set points_limit = 16 where modality_id in"
                        + " (select id from modality where event_id = ?)")
                .param(eventId)
                .update();
        match = match(young, 0, 1);
    }

    @Test
    void eachPointKeepsItsActionAndALockedOneWaitsForTheReset() throws Exception {
        act("START", null, null, null).andExpect(status().isOk());

        // Two actions are worth 4: the point must say which.
        act("POINT", "RED", 4, null).andExpect(status().isConflict());
        act("POINT", "RED", 4, "Montada trasera").andExpect(status().isOk());
        act("POINT", "RED", 3, "Inmovilización lateral").andExpect(status().isOk());
        act("POINT", "RED", 3, "Inmovilización lateral").andExpect(status().isConflict());
        // The rival is not locked by Red's action.
        act("POINT", "BLUE", 3, "Inmovilización lateral").andExpect(status().isOk());
        act("POSITION_RESET", null, null, null).andExpect(status().isOk());
        act("POINT", "RED", 3, "Inmovilización lateral")
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.red.points").value(10))
                .andExpect(jsonPath("$.blue.points").value(3))
                .andExpect(jsonPath("$.timeline[1].reason").value("Montada trasera"))
                .andExpect(jsonPath("$.timeline[4].type").value("POSITION_RESET"));

        assertThat(jdbc.sql("select reason from match_event where match_id = ? and type = 'POINT' order by position")
                        .param(match)
                        .query(String.class)
                        .list())
                .containsExactly(
                        "Montada trasera",
                        "Inmovilización lateral",
                        "Inmovilización lateral",
                        "Inmovilización lateral");
    }

    @Test
    void anActionThatNeedsOthersWaitsForThem() throws Exception {
        act("START", null, null, null).andExpect(status().isOk());
        act("POINT", "RED", 5, "Juji gatame").andExpect(status().isConflict());
        act("POINT", "RED", 3, "Inmovilización lateral").andExpect(status().isOk());
        act("POINT", "RED", 4, "Montada").andExpect(status().isOk());
        act("POINT", "RED", 4, "Montada trasera").andExpect(status().isOk());

        act("POINT", "RED", 5, "Juji gatame")
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.endReason").value("POINTS"))
                .andExpect(jsonPath("$.winner").value("RED"));
    }

    @Test
    void theMatManagerNamesTheWinnerOfATieAndItIsKept() throws Exception {
        act("START", null, null, null).andExpect(status().isOk());
        act("MAT_MANAGER_DECISION", "BLUE", null, null).andExpect(status().isConflict());
        clock.advance(Duration.ofSeconds(61));

        act("FINISH", null, null, null).andExpect(status().isConflict());
        act("MAT_MANAGER_DECISION", "BLUE", null, null)
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.endReason").value("MAT_MANAGER"))
                .andExpect(jsonPath("$.winner").value("BLUE"));
        act("FINISH", null, null, null).andExpect(status().isOk());

        assertThat(jdbc.sql("select winner_side || ' ' || end_reason from fight_match where id = ?")
                        .param(match)
                        .query(String.class)
                        .single())
                .isEqualTo("BLUE MAT_MANAGER");
        // Who decided and when stays in the trail.
        assertThat(jdbc.sql("select count(*) from match_event where match_id = ? and type = 'MAT_MANAGER_DECISION'"
                                + " and actor_account_id = ?")
                        .params(match, accountId("arbitro1"))
                        .query(Integer.class)
                        .single())
                .isEqualTo(1);
        call(get(path(match)), "club1").andExpect(jsonPath("$.winner").value("BLUE"));
    }

    private ResultActions act(String type, String side, Integer points, String reason) throws Exception {
        return call(
                post(path(match) + "/events").content("""
                        {"type":"%s","side":%s,"points":%s,"reason":%s,"knownEvents":%d}""".formatted(
                                type, text(side), points == null ? "null" : points, text(reason), knownEvents(match))),
                "arbitro1");
    }

    private static String text(String value) {
        return value == null ? "null" : "\"" + value + "\"";
    }
}
