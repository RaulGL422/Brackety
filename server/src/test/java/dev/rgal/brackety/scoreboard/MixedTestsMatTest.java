package dev.rgal.brackety.scoreboard;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.jayway.jsonpath.JsonPath;
import dev.rgal.brackety.event.EventApiTest;
import dev.rgal.brackety.participant.Participant;
import dev.rgal.brackety.participant.ParticipantRepository;
import java.sql.Timestamp;
import java.time.Duration;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;
import java.util.stream.Collectors;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;

/**
 * Two categories with tests of their own on one mat: 4-6 plays the duel then standing, 7-8 standing then the ground.
 */
class MixedTestsMatTest extends EventApiTest {

    private static String test(String name, int seconds) {
        return """
                {"name":"%s","matchSeconds":%d,"pointsLimit":3,"scoring":{"actions":[{"value":1,"label":"Punto"}],
                 "warningPoints":[0],"warningsToDisqualify":0,"superiorityGap":0,"pointsAfterTime":true,
                 "disqualificationScores":false,"oneHandWarnings":false,"finishes":[],"tiebreaks":["MAT_MANAGER"],
                 "classification":[]}}""".formatted(name, seconds);
    }

    @Autowired
    ParticipantRepository participants;

    UUID mat;

    @BeforeEach
    void twoCategoriesOfOtherTestsOnOneMat() throws Exception {
        var body = call(
                        put("/api/v1/events/" + eventId + "/tests")
                                .content("{\"tests\":[" + test("Duelo", 60) + "," + test("Pie", 60) + ","
                                        + test("Suelo", 60) + "]}"),
                        "club1")
                .andExpect(status().isOk())
                .andReturn()
                .getResponse()
                .getContentAsString();
        List<String> t = JsonPath.read(body, "$[*].id");
        mat = jdbc.sql("select id from mat where event_id = ? and number = 1")
                .param(eventId)
                .query(UUID.class)
                .single();
        var small = category("4-6");
        var big = category("7-8");
        call(
                        put("/api/v1/events/" + eventId + "/categories")
                                .content("""
                        {"categories":[
                         {"id":"%s","name":"4-6","minAge":4,"maxAge":6,"format":"INDIVIDUAL","testIds":["%s","%s"]},
                         {"id":"%s","name":"7-8","minAge":7,"maxAge":8,"format":"INDIVIDUAL","testIds":["%s","%s"]}]}""".formatted(small, t.get(0), t.get(1), big, t.get(1), t.get(2))),
                        "club1")
                .andExpect(status().isOk());
        group(small, "4-6", 2021);
        group(big, "7-8", 2019);
    }

    private UUID category(String name) {
        return jdbc.sql("select id from event_category where event_id = ? and name = ?")
                .params(eventId, name)
                .query(UUID.class)
                .single();
    }

    private void group(UUID category, String name, int born) throws Exception {
        var ids = new ArrayList<UUID>();
        for (int i = 0; i < 4; i++) {
            var p = new Participant(eventId, clock.instant());
            p.update(name + "-" + i, "Prueba", LocalDate.of(born, 3, 1), 120, true);
            ids.add(participants.save(p).getId());
        }
        var members = ids.stream().map(id -> "\"" + id + "\"").collect(Collectors.joining(","));
        call(post("/api/v1/events/" + eventId + "/groups").content("""
                                {"categoryId":"%s","groups":[{"participantIds":[%s]}],"matId":"%s"}""".formatted(category, members, mat)), "ayudante1")
                .andExpect(status().isCreated());
    }

    @Test
    void eachCategoryPlaysItsOwnTestsInItsOrderAndTheGroupsTakeTurns() throws Exception {
        var played = new ArrayList<String>();
        for (var next = recommended(); next != null; next = recommended()) {
            played.add(testOf(next));
            jdbc.sql("update fight_match set status = 'FINISHED', started_at = ?, finished_at = ?, winner_side = 'RED',"
                            + " end_reason = 'POINTS' where id = ?")
                    .params(
                            Timestamp.from(clock.instant()),
                            Timestamp.from(clock.instant().plusSeconds(60)),
                            next)
                    .update();
            clock.advance(Duration.ofSeconds(90));
        }

        assertThat(played).hasSize(24);
        var small = played.stream().filter(m -> m.startsWith("4-6")).toList();
        var big = played.stream().filter(m -> m.startsWith("7-8")).toList();
        assertThat(small.subList(0, 6)).containsOnly("4-6 Duelo");
        assertThat(small.subList(6, 12)).containsOnly("4-6 Pie");
        assertThat(big.subList(0, 6)).containsOnly("7-8 Pie");
        assertThat(big.subList(6, 12)).containsOnly("7-8 Suelo");
        // Neither group waits for the other to finish: both start at once.
        assertThat(played.subList(0, 2)).containsExactlyInAnyOrder("4-6 Duelo", "7-8 Pie");
    }

    // Raul, 2026-12-10: a category moves on to its next test without waiting for the others on its mat.
    @Test
    void aCategoryWhoseFirstTestIsOverIsNotHeldBackByAnotherThatIsResting() throws Exception {
        finish("4-6", "Duelo", 6, clock.instant().minusSeconds(3600));
        finish("7-8", "Pie", 4, clock.instant());

        var next = recommended();

        assertThat(next).isNotNull();
        assertThat(testOf(next)).isEqualTo("4-6 Pie");
        var board = call(get("/api/v1/mats/" + mat + "/board"), "club1")
                .andReturn()
                .getResponse()
                .getContentAsString();
        List<String> smallPie =
                JsonPath.read(board, "$.matches[?(@.test == 'Pie' && @.status == 'PENDING')].waitReason");
        assertThat(smallPie).contains("RESTING").doesNotContain("LATER_TEST");
        List<String> bigGround = JsonPath.read(board, "$.matches[?(@.test == 'Suelo')].waitReason");
        assertThat(bigGround).hasSize(6).doesNotContainNull();
    }

    private void finish(String category, String test, int matches, java.time.Instant at) {
        jdbc.sql("update fight_match set status = 'FINISHED', started_at = ?, finished_at = ?, winner_side = 'RED',"
                        + " end_reason = 'POINTS' where id in (select m.id from fight_match m join fight_group g"
                        + " on g.id = m.group_id join event_category c on c.id = g.category_id join modality mo"
                        + " on mo.id = m.modality_id where c.name = ? and mo.name = ? order by m.order_index limit ?)")
                .params(Timestamp.from(at), Timestamp.from(at), category, test, matches)
                .update();
    }

    private String testOf(UUID match) {
        return jdbc.sql("select c.name || ' ' || mo.name from fight_match m join fight_group g on g.id = m.group_id"
                        + " join event_category c on c.id = g.category_id join modality mo on mo.id = m.modality_id"
                        + " where m.id = ?")
                .param(match)
                .query(String.class)
                .single();
    }

    private UUID recommended() throws Exception {
        String id = JsonPath.read(
                call(get("/api/v1/mats/" + mat + "/board"), "club1")
                        .andExpect(status().isOk())
                        .andReturn()
                        .getResponse()
                        .getContentAsString(),
                "$.recommendedMatchId");
        return id == null ? null : UUID.fromString(id);
    }
}
