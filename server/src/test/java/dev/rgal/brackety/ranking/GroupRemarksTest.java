package dev.rgal.brackety.ranking;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.jayway.jsonpath.JsonPath;
import dev.rgal.brackety.event.EventApiTest;
import dev.rgal.brackety.participant.Participant;
import dev.rgal.brackety.participant.ParticipantRepository;
import java.time.Clock;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.test.web.servlet.ResultActions;

/** Warnings and notes away from any match, put from «Clasificación» (Raul, 2026-12-18). */
class GroupRemarksTest extends EventApiTest {

    @Autowired
    ParticipantRepository participants;

    @Autowired
    Clock clock;

    private final List<UUID> people = new ArrayList<>();
    private UUID groupId;
    private UUID free;

    @BeforeEach
    void group() throws Exception {
        for (int i = 0; i < 5; i++) {
            var participant = new Participant(eventId, clock.instant());
            participant.update("Peque" + i, "Prueba", LocalDate.of(2022, 3, 1), 110, true);
            people.add(participants.save(participant).getId());
        }
        free = people.remove(4);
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
        groupId = jdbc.sql("select id from fight_group where event_id = ?")
                .param(eventId)
                .query(UUID.class)
                .single();
    }

    @Test
    void aWarningCountsForFewerWarningsAndANoteChangesNothing() throws Exception {
        add(UUID.randomUUID(), people.get(0), "WARNING", "Actitud violenta", "club1")
                .andExpect(status().isOk());
        add(UUID.randomUUID(), people.get(1), "NOTE", "Se va al baño", matManager())
                .andExpect(status().isOk());

        var standings = standings("club1");
        assertThat(row(standings, people.get(0), "warnings")).isEqualTo(1);
        assertThat(row(standings, people.get(0), "offMatchWarnings")).isEqualTo(1);
        assertThat(row(standings, people.get(0), "note")).isEqualTo(false);
        assertThat(row(standings, people.get(1), "warnings")).isEqualTo(0);
        assertThat(row(standings, people.get(1), "note")).isEqualTo(true);

        // The mat manager sees both, with who put them; the club's record of the student shows the warning only.
        call(get(remarks()), matManager())
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.reasons").isNotEmpty())
                .andExpect(jsonPath("$.remarks.length()").value(2))
                .andExpect(jsonPath("$.remarks[?(@.kind == 'WARNING')].text").value("Actitud violenta"))
                .andExpect(jsonPath("$.remarks[?(@.kind == 'WARNING')].by").isNotEmpty());
        call(get("/api/v1/events/" + eventId + "/participants/" + people.get(0) + "/record"), "club1")
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.offMatch.length()").value(1))
                .andExpect(jsonPath("$.offMatch[0].reason").value("Actitud violenta"));
        call(get("/api/v1/events/" + eventId + "/participants/" + people.get(1) + "/record"), "club1")
                .andExpect(jsonPath("$.offMatch.length()").value(0))
                .andExpect(jsonPath("$.groupId").value(groupId.toString()))
                .andExpect(jsonPath("$.notes.length()").value(1))
                .andExpect(jsonPath("$.notes[0].reason").value("Se va al baño"))
                .andExpect(jsonPath("$.notes[0].by").isNotEmpty());
        call(get("/api/v1/events/" + eventId + "/participants/" + free + "/record"), "club1")
                .andExpect(jsonPath("$.groupId").doesNotExist());
        // Notes are private: a helper who may open entries sees the warnings, never the notes.
        call(
                        put("/api/v1/events/" + eventId + "/staff/" + accountId("ayudante2") + "/permissions")
                                .content("{\"permissions\":[\"PARTICIPANTS\"]}"),
                        "club1")
                .andExpect(status().is2xxSuccessful());
        call(get("/api/v1/events/" + eventId + "/participants/" + people.get(1) + "/record"), "ayudante2")
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.notes.length()").value(0));
    }

    @Test
    void theListAlsoShowsTheWarningsOfTheGroupsMatches() throws Exception {
        var match = jdbc.sql("select id from fight_match where group_id = ? order by order_index limit 1")
                .param(groupId)
                .query(UUID.class)
                .single();
        var red = jdbc.sql("select red_participant_id from fight_match where id = ?")
                .param(match)
                .query(UUID.class)
                .single();
        var events = "/api/v1/matches/" + match + "/events";
        call(post(events).content("{\"type\":\"START\",\"knownEvents\":0}"), matManager())
                .andExpect(status().isOk());
        call(post(events).content("""
                                {"type":"WARNING","side":"RED","reason":"Golpear","knownEvents":1}"""), matManager()).andExpect(status().isOk());
        call(post(events).content("""
                                {"type":"DISQUALIFICATION","side":"BLUE","reason":"Estrangulación","knownEvents":2}"""), matManager()).andExpect(status().isOk());
        add(UUID.randomUUID(), red, "NOTE", "Llega tarde", "club1").andExpect(status().isOk());
        var blue = jdbc.sql("select blue_participant_id from fight_match where id = ?")
                .param(match)
                .query(UUID.class)
                .single();

        call(get(remarks()), matManager())
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.remarks.length()").value(3))
                .andExpect(jsonPath("$.remarks[0].kind").value("NOTE"))
                .andExpect(jsonPath("$.remarks[1].kind").value("MATCH_WARNING"))
                .andExpect(jsonPath("$.remarks[1].competitorId").value(red.toString()))
                .andExpect(jsonPath("$.remarks[1].text").value("Golpear"))
                .andExpect(jsonPath("$.remarks[1].match").value(1))
                .andExpect(jsonPath("$.remarks[1].matchId").value(match.toString()))
                .andExpect(jsonPath("$.remarks[1].rival").value("Peque" + people.indexOf(blue) + " Prueba"))
                .andExpect(jsonPath("$.remarks[1].clockMs").isNumber())
                .andExpect(jsonPath("$.remarks[1].id").doesNotExist())
                .andExpect(jsonPath("$.remarks[2].kind").value("MATCH_DISQUALIFICATION"))
                .andExpect(jsonPath("$.remarks[2].competitorId").value(blue.toString()))
                .andExpect(jsonPath("$.remarks[2].text").value("Estrangulación"));
    }

    @Test
    void sentTwiceItIsPutOnce() throws Exception {
        var id = UUID.randomUUID();
        add(id, people.get(0), "WARNING", "Golpear", matManager()).andExpect(status().isOk());
        add(id, people.get(0), "WARNING", "Golpear", matManager()).andExpect(status().isOk());

        assertThat(rows("select count(*) from group_remark where group_id = ?")).isEqualTo(1);
        assertThat(row(standings("club1"), people.get(0), "warnings")).isEqualTo(1);
    }

    @Test
    void removingOneKeepsWhoAndWhen() throws Exception {
        var id = UUID.randomUUID();
        add(id, people.get(0), "WARNING", "Golpear", "club1").andExpect(status().isOk());

        call(delete(remarks() + "/" + id), matManager())
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.remarks.length()").value(0));

        assertThat(row(standings("club1"), people.get(0), "warnings")).isEqualTo(0);
        assertThat(rows(
                        "select count(*) from group_remark where removed_by = ? and removed_at is not null",
                        accountId(matManager())))
                .isEqualTo(1);
        call(delete(remarks() + "/" + id), "club1").andExpect(status().isNotFound());
    }

    @Test
    void onceTheMedalsAreHandedOutOnlyNotesChange() throws Exception {
        var warning = UUID.randomUUID();
        add(warning, people.get(0), "WARNING", "Golpear", "club1").andExpect(status().isOk());
        jdbc.sql("update fight_group set delivered_at = now() where id = ?")
                .param(groupId)
                .update();

        add(UUID.randomUUID(), people.get(1), "WARNING", "Pellizcar", "club1").andExpect(status().isConflict());
        call(delete(remarks() + "/" + warning), "club1").andExpect(status().isConflict());
        add(UUID.randomUUID(), people.get(1), "NOTE", "Recoge la medalla su madre", "club1")
                .andExpect(status().isOk());

        assertThat(rows("select count(*) from group_remark where group_id = ? and kind = 'WARNING'"))
                .isEqualTo(1);
        assertThat(row(standings("club1"), people.get(0), "warnings")).isEqualTo(1);
    }

    @Test
    void onlyARankedMemberOfTheGroupAndOnlyWhoDecidesTies() throws Exception {
        // Why each one was given: only the club and the group's mat manager (Raul, 2026-12-18).
        call(get(remarks()), "ayudante1").andExpect(status().isForbidden());
        add(UUID.randomUUID(), free, "WARNING", "Golpear", "club1").andExpect(status().isBadRequest());
        add(UUID.randomUUID(), people.get(0), "WARNING", "Golpear", "ayudante1").andExpect(status().isForbidden());
        add(UUID.randomUUID(), people.get(0), "WARNING", " ", "club1").andExpect(status().isBadRequest());

        assertThat(rows("select count(*) from group_remark where group_id = ?")).isZero();
    }

    private ResultActions add(UUID id, UUID competitor, String kind, String text, String who) throws Exception {
        return call(post(remarks()).content("""
                        {"id":"%s","competitorId":"%s","kind":"%s","text":"%s"}""".formatted(id, competitor, kind, text)), who);
    }

    private String remarks() {
        return "/api/v1/events/" + eventId + "/groups/" + groupId + "/remarks";
    }

    private String standings(String who) throws Exception {
        return call(get("/api/v1/events/" + eventId + "/groups/" + groupId + "/standings"), who)
                .andExpect(status().isOk())
                .andReturn()
                .getResponse()
                .getContentAsString();
    }

    private static Object row(String standings, UUID competitor, String field) {
        List<Object> values = JsonPath.read(standings, "$.rows[?(@.competitorId == '" + competitor + "')]." + field);
        return values.getFirst();
    }

    private int rows(String sql) {
        return rows(sql, groupId);
    }

    private int rows(String sql, UUID param) {
        return jdbc.sql(sql).param(param).query(Integer.class).single();
    }

    private String matManager() {
        return jdbc.sql("select a.email from fight_group g join mat m on m.id = g.mat_id"
                        + " join account a on a.id = m.mat_manager_account_id where g.id = ?")
                .param(groupId)
                .query(String.class)
                .single();
    }
}
