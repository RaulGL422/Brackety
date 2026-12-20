package dev.rgal.brackety.ranking;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.jayway.jsonpath.JsonPath;
import dev.rgal.brackety.event.EventApiTest;
import dev.rgal.brackety.participant.Participant;
import dev.rgal.brackety.participant.ParticipantRepository;
import java.time.Clock;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;

/** Where each entrant stands, for their club's page: in the queue, going, finished and disqualified. */
class EntrantStatesTest extends EventApiTest {

    @Autowired
    ParticipantRepository participants;

    @Autowired
    Clock clock;

    private final List<UUID> people = new ArrayList<>();
    private UUID ungrouped;

    @BeforeEach
    void group() throws Exception {
        for (int i = 0; i < 5; i++) {
            var participant = new Participant(eventId, clock.instant());
            participant.update("Peque" + i, "Prueba", LocalDate.of(2022, 3, 1), 110, true);
            people.add(participants.save(participant).getId());
        }
        ungrouped = people.remove(4);
        var category = jdbc.sql("select id from event_category where event_id = ? and name = '4-6'")
                .param(eventId)
                .query(UUID.class)
                .single();
        call(
                        post("/api/v1/events/" + eventId + "/groups").content("""
                                {"categoryId":"%s","groups":[{"participantIds":["%s","%s","%s","%s"]}]}""".formatted(
                                        category, people.get(0), people.get(1), people.get(2), people.get(3))),
                        "ayudante1")
                .andExpect(status().isCreated());
    }

    @Test
    void theyWaitUntilTheirGroupStarts() throws Exception {
        var states = states();

        assertThat(states).containsOnlyKeys(people.stream().map(UUID::toString).toArray(String[]::new));
        assertThat(states).doesNotContainKey(ungrouped.toString());
        people.forEach(p -> assertThat(entrant(states, p))
                .containsEntry("state", "WAITING")
                .containsEntry("position", 0)
                .containsEntry("disqualified", false));
    }

    @Test
    void placesAreSoFarAndFinalWithEveryMatchOver() throws Exception {
        var matches = jdbc.sql(
                        "select id from fight_match where group_id in (select id from fight_group where event_id = ?) order by order_index")
                .param(eventId)
                .query(UUID.class)
                .list();

        finish(matches.get(0));
        var going = states();
        people.forEach(p -> assertThat(entrant(going, p)).containsEntry("state", "PLAYING"));
        assertThat(entrant(going, red(matches.get(0)))).containsEntry("position", 1);

        matches.stream().skip(1).forEach(this::finish);
        var over = states();
        people.forEach(p -> assertThat(entrant(over, p)).containsEntry("state", "FINISHED"));
        assertThat(people.stream().map(p -> entrant(over, p).get("position"))).contains(1);
    }

    @Test
    void aDisqualificationMarksOnlyWhoGotIt() throws Exception {
        var match = jdbc.sql(
                        "select id from fight_match where group_id in (select id from fight_group where event_id = ?) order by order_index limit 1")
                .param(eventId)
                .query(UUID.class)
                .single();
        finish(match);
        jdbc.sql("update fight_match set disqualified_side = 'BLUE', winner_side = 'RED' where id = ?")
                .param(match)
                .update();

        var states = states();

        var blue = jdbc.sql("select blue_participant_id from fight_match where id = ?")
                .param(match)
                .query(UUID.class)
                .single();
        people.forEach(p -> assertThat(entrant(states, p)).containsEntry("disqualified", p.equals(blue)));
    }

    @Test
    void onlyThoseWhoSeeTheEntriesReadThem() throws Exception {
        call(get(url()), "club1").andExpect(status().isOk());
        call(get(url()), "ayudante1").andExpect(status().isForbidden());
        call(get(url()), "arbitro1").andExpect(status().isForbidden());
        call(get(url()), outsider(), PASSWORD).andExpect(status().isNotFound());
    }

    private void finish(UUID match) {
        jdbc.sql("update fight_match set status = 'FINISHED', winner_side = 'RED', red_score = 2, blue_score = 0,"
                        + " finished_at = now() where id = ?")
                .param(match)
                .update();
    }

    private UUID red(UUID match) {
        return jdbc.sql("select red_participant_id from fight_match where id = ?")
                .param(match)
                .query(UUID.class)
                .single();
    }

    private Map<String, Map<String, Object>> states() throws Exception {
        var json = call(get(url()), "club1")
                .andExpect(status().isOk())
                .andReturn()
                .getResponse()
                .getContentAsString();
        return JsonPath.read(json, "$");
    }

    private static Map<String, Object> entrant(Map<String, Map<String, Object>> states, UUID id) {
        return states.get(id.toString());
    }

    private String url() {
        return "/api/v1/events/" + eventId + "/participants/states";
    }
}
