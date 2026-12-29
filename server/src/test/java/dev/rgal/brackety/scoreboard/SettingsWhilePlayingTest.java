package dev.rgal.brackety.scoreboard;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.jayway.jsonpath.JsonPath;
import java.util.UUID;
import java.util.stream.Collectors;
import org.junit.jupiter.api.Test;
import org.springframework.test.web.servlet.ResultActions;

/** What the club may change in the settings once groups exist and matches are played. */
class SettingsWhilePlayingTest extends ScoreboardApiTest {

    @Test
    void theDateCannotChangeOnceThereAreGroups() throws Exception {
        save("\"date\":\"2027-03-11\"").andExpect(status().isConflict());
        call(get(settings()), "club1").andExpect(jsonPath("$.date").value("2027-03-10"));

        save("\"date\":\"2027-03-10\"").andExpect(status().isOk());
    }

    // TR-1 (Trofeo de Navidad, 2026-12-20): the rules change at any time and reach the matches still to start.
    @Test
    void theLengthChangesWhileAMatchIsInProgressAndThatMatchKeepsItsOwn() throws Exception {
        var seconds = currentInt("$.matchSeconds");
        var fighting = match(young, 0, 1);
        start(fighting);

        save("\"matchSeconds\":%d".formatted(seconds + 30)).andExpect(status().isOk());

        call(get(settings()), "club1").andExpect(jsonPath("$.matchSeconds").value(seconds + 30));
        call(get(path(fighting)), "club1").andExpect(jsonPath("$.lengthSeconds").value(seconds));
        call(get(path(match(young, 2, 3))), "club1")
                .andExpect(jsonPath("$.lengthSeconds").value(seconds + 30));
        save("\"teamMatchSeconds\":%d".formatted(seconds)).andExpect(status().isOk());
    }

    @Test
    void thePointsLimitAndSuperiorityChangeOnceAMatchHasStartedAndThatMatchKeepsItsOwn() throws Exception {
        save("\"pointsLimit\":7").andExpect(status().isOk());
        var fighting = match(young, 0, 1);
        start(fighting);

        save("\"pointsLimit\":8,\"superiorityGap\":5").andExpect(status().isOk());

        call(get(path(fighting)), "club1")
                .andExpect(jsonPath("$.pointsLimit").value(7))
                .andExpect(jsonPath("$.scoring.superiorityGap").value(0));
        call(get(path(match(young, 2, 3))), "club1")
                .andExpect(jsonPath("$.pointsLimit").value(8))
                .andExpect(jsonPath("$.scoring.superiorityGap").value(5));
        save("\"teamPointsLimit\":9").andExpect(status().isOk());
    }

    private void start(UUID match) throws Exception {
        call(post(path(match) + "/events").content("{\"type\":\"START\",\"knownEvents\":0}"), "arbitro1")
                .andExpect(status().isOk());
    }

    // The same name and mats as now, with the given fields changed.
    private ResultActions save(String fields) throws Exception {
        var matManagers = jdbc
                .sql("select mat_manager_account_id from mat where event_id = ? order by number")
                .param(eventId)
                .query(UUID.class)
                .list()
                .stream()
                .map(r -> r == null ? "null" : "\"" + r + "\"")
                .collect(Collectors.joining(","));
        var date = fields.contains("\"date\"") ? "" : "\"date\":\"2027-03-10\",";
        var body = "{\"name\":\"Fase 1\",%s\"managersByMat\":[%s],%s}".formatted(date, matManagers, fields);
        return call(put(settings()).content(body), "club1");
    }

    private int currentInt(String path) throws Exception {
        var json = call(get(settings()), "club1").andReturn().getResponse().getContentAsString();
        return JsonPath.read(json, path);
    }

    private String settings() {
        return "/api/v1/events/" + eventId + "/settings";
    }
}
