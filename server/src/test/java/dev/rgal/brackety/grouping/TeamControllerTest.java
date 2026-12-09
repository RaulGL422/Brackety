package dev.rgal.brackety.grouping;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.contains;
import static org.hamcrest.Matchers.hasSize;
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
import java.nio.charset.StandardCharsets;
import java.sql.Timestamp;
import java.time.Duration;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.stream.Collectors;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.test.web.servlet.ResultActions;

// The demo's "15-16" category is by teams of 3; the event is on 2027-03-10 with 5 mats.
class TeamControllerTest extends EventApiTest {

    @Autowired
    ParticipantRepository participants;

    List<UUID> teens;

    @BeforeEach
    void registerParticipants() {
        teens = new ArrayList<>();
        for (int i = 0; i < 14; i++) {
            teens.add(participant("Alumno" + (char) ('A' + i), 15));
        }
    }

    @Test
    void theClubMovesSomeoneBetweenTeamsOnlyBeforeTheirGroupStarts() throws Exception {
        var full = teams(2);
        var a = full.get(0);
        var b = full.get(1);
        var c = UUID.fromString(JsonPath.read(
                createTeam(6, 7)
                        .andExpect(status().isCreated())
                        .andReturn()
                        .getResponse()
                        .getContentAsString(),
                "$.id"));

        moveMember(0, a, b)
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.code").value("TEAM_SIZE"));
        moveMember(0, a, c).andExpect(status().isNoContent());
        // A would be left with one.
        moveMember(1, a, c)
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.code").value("TEAM_SIZE"));
        moveMember(3, a, c).andExpect(status().isBadRequest());
        call(get(event() + "/categories/" + category() + "/teams"), "ayudante1")
                .andExpect(jsonPath("$[?(@.id == '" + c + "')].members[*]", hasSize(3)));
        call(post(event() + "/control/team-members").content(memberMove(4, b, a)), "ayudante1")
                .andExpect(status().isForbidden());

        // Team A in a group with three wildcard teams; 8 fights in one of them.
        createGroups("""
                        {"teamIds":["%s"],"ghostTeams":[[%s],[%s],[%s]]}""".formatted(a, quoted(8, 9), quoted(10, 11), quoted(12, 13)))
                .andExpect(status().isCreated());
        // A real team whose three people are the wildcards above: none can join A, they would fight on both sides.
        var e = UUID.fromString(JsonPath.read(
                createTeam(8, 12, 13)
                        .andExpect(status().isCreated())
                        .andReturn()
                        .getResponse()
                        .getContentAsString(),
                "$.id"));
        moveMember(8, e, a)
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.code").value("SAME_FIGHTER"));
        moveMember(4, b, c)
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.code").value("TEAM_SIZE"));
        // Before anyone fights, the group's team can still change.
        moveMember(5, b, a).andExpect(status().isNoContent());

        var match = jdbc.sql("select id from fight_match where red_team_id = ? or blue_team_id = ? limit 1")
                .params(a, a)
                .query(UUID.class)
                .single();
        matManager(match, "START", null);
        moveMember(1, a, b)
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.code").value("GROUP_STARTED"));
    }

    private ResultActions moveMember(int person, UUID from, UUID to) throws Exception {
        return call(post(event() + "/control/team-members").content(memberMove(person, from, to)), "club1");
    }

    private String memberMove(int person, UUID from, UUID to) {
        return """
                {"participantId":"%s","fromTeamId":"%s","toTeamId":"%s"}""".formatted(teens.get(person), from, to);
    }

    @Test
    void teamCategoriesSayItAndTeamsAreNumberedThroughTheEvent() throws Exception {
        var first = createTeam(0, 1, 2)
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.number").value(1))
                .andExpect(jsonPath("$.members[*].participantId", contains(ids(0, 1, 2))));
        createTeam(3, 4, 5).andExpect(jsonPath("$.number").value(2));

        call(get(event() + "/categories"), "ayudante1")
                .andExpect(jsonPath("$[0].name").value("15-16"))
                .andExpect(jsonPath("$[0].format").value("TEAM"))
                .andExpect(jsonPath("$[0].teamSize").value(3))
                .andExpect(jsonPath("$[0].inTeams").value(6))
                .andExpect(jsonPath("$[0].teams").value(2));
        call(get(event() + "/categories/" + category() + "/participants"), "ayudante2")
                .andExpect(jsonPath("$[0].teamNumber").value(1))
                .andExpect(jsonPath("$[6].teamNumber").doesNotExist());
        call(get(event() + "/categories/" + category() + "/teams"), "ayudante2")
                .andExpect(jsonPath("$[*].number", contains(1, 2)))
                .andExpect(jsonPath("$[0].groupNumber").doesNotExist());

        var firstId = JsonPath.read(first.andReturn().getResponse().getContentAsString(), "$.id");
        call(delete(event() + "/teams/" + firstId), "ayudante1").andExpect(status().isNoContent());
        createTeam(0, 1, 2).andExpect(jsonPath("$.number").value(3));
    }

    @Test
    void rejectsWrongTeamsAndParticipantsAlreadyInATeam() throws Exception {
        createTeam(0, 1, 2).andExpect(status().isCreated());

        // Teams are of 2 or 3, always.
        createTeam(3).andExpect(status().isBadRequest());
        createTeam(3, 4, 5, 6).andExpect(status().isBadRequest());
        createTeam(3, 4, 4).andExpect(status().isBadRequest());
        createTeam(2, 3, 4).andExpect(status().isConflict());
        var seven = participant("Peque", 7);
        call(
                        post(event() + "/categories/" + category("7-8") + "/teams")
                                .content(members(seven, seven, seven)),
                        "ayudante1")
                .andExpect(status().isBadRequest());
        call(post(event() + "/categories/" + category() + "/teams").content(members(0, 4, 5)), "arbitro1")
                .andExpect(status().isForbidden());
        call(delete(event() + "/participants/" + teens.get(0)), "club1").andExpect(status().isConflict());
    }

    @Test
    void fourTeamsMakeAGroupWhoseMatchesGoToThePoolOfTheFreeMats() throws Exception {
        var teams = teams(4);
        createGroups(teamGroup(teams, null))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.matNumber").doesNotExist());

        call(get("/api/v1/mats/" + matId(1) + "/board"), "arbitro1")
                .andExpect(jsonPath("$.teamPool").value(true))
                .andExpect(jsonPath("$.matches[0].pool").value(true))
                .andExpect(jsonPath("$.matches[0].plannedAt").exists())
                .andExpect(jsonPath("$.groups[0].members[*].teamNumber", contains(1, 2, 3, 4)))
                .andExpect(jsonPath("$.groups[0].members[0].members", hasSize(3)))
                .andExpect(jsonPath("$.matches[0].red.participantId").doesNotExist())
                .andExpect(jsonPath("$.recommendedMatchId")
                        .value(teamMatch(teams.get(0), teams.get(1)).toString()));
        // Each mat shows its own expected queue: together, every match of the pool once.
        var shown = poolMatches(1, 5);
        assertThat(shown.stream().map(m -> m.get("id")).toList()).hasSize(6).doesNotHaveDuplicates();
        // The club's Mats tab counts them where they are expected, before any starts (Raul, 2026-11-13).
        var overview =
                call(get(event() + "/mats"), "club1").andReturn().getResponse().getContentAsString();
        List<Integer> pending = JsonPath.read(overview, "$[*].pendingMatches");
        List<Integer> groups = JsonPath.read(overview, "$[*].groups");
        assertThat(pending.stream().mapToInt(Integer::intValue).sum()).isEqualTo(6);
        assertThat(groups.stream().mapToInt(Integer::intValue).sum()).isPositive();
        call(get(event() + "/categories/" + category() + "/teams"), "ayudante2")
                .andExpect(jsonPath("$[0].groupNumber").value(1))
                .andExpect(jsonPath("$[0].matNumber").doesNotExist());

        createGroups(teamGroup(teams, null)).andExpect(status().isConflict());
        call(delete(event() + "/teams/" + teams.get(0)), "ayudante1").andExpect(status().isConflict());
    }

    // Raul, 2026-12-08: with «Elegir por categoría cómo van a los tapices» off, nothing goes to the free mats.
    @Test
    void withoutSharedMatsATeamGroupGetsAMatLikeAnyOther() throws Exception {
        jdbc.sql("insert into event_options (event_id, multiple_tests, team_categories, wildcards, shared_mats)"
                        + " values (?, false, true, true, false)"
                        + " on conflict (event_id) do update set shared_mats = false")
                .param(eventId)
                .update();
        var teams = teams(4);

        createGroups(teamGroup(teams, null))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.matNumber").isNumber());

        var mat = jdbc.sql("select mat_id from fight_group where event_id = ?")
                .param(eventId)
                .query(UUID.class)
                .single();
        assertThat(mat).isNotNull();
        assertThat(jdbc.sql("select count(*) from fight_match where event_id = ? and mat_id = ?")
                        .params(eventId, mat)
                        .query(Integer.class)
                        .single())
                .isEqualTo(6);
        call(get(event() + "/categories/" + category() + "/teams"), "ayudante2")
                .andExpect(jsonPath("$[0].matNumber").isNumber());
    }

    @Test
    void anIndividualCategoryCanShareTheMatsTooAndThenNoMatIsChosen() throws Exception {
        var individual = jdbc.sql("select id from event_category where event_id = ? and format = 'INDIVIDUAL'"
                        + " order by min_age limit 1")
                .param(eventId)
                .query(UUID.class)
                .single();
        jdbc.sql("update event_category set mat_mode = 'SHARED' where id = ?")
                .param(individual)
                .update();
        var people = jdbc.sql("select id from participant where event_id = ? order by first_name limit 4")
                .param(eventId)
                .query(UUID.class)
                .list();
        jdbc.sql("update participant set category_id = ? where id in (?, ?, ?, ?)")
                .params(individual, people.get(0), people.get(1), people.get(2), people.get(3))
                .update();
        var ids = people.stream().map(id -> "\"" + id + "\"").collect(Collectors.joining(","));
        var body = "{\"categoryId\":\"%s\",\"matId\":\"%s\",\"groups\":[{\"participantIds\":[%s]}]}";

        call(post(event() + "/groups").content(body.formatted(individual, matId(1), ids)), "ayudante1")
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.code").value("MATS_SHARED"));
        call(
                        post(event() + "/groups")
                                .content(body.replace(",\"matId\":\"%s\"", "").formatted(individual, ids)),
                        "ayudante1")
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.matNumber").doesNotExist());
        call(get("/api/v1/mats/" + matId(1) + "/board"), "arbitro1")
                .andExpect(jsonPath("$.matches[0].pool").value(true));
    }

    @Test
    void aGhostTeamIsAnyThreeOfTheCategoryButNotFromTheGroupsOwnTeams() throws Exception {
        var teams = teams(4);
        var three = teams.subList(0, 3);

        createGroups(teamGroup(three, quoted(9))).andExpect(status().isBadRequest());
        // 0 is in team 1 of the group: nobody fights against themselves.
        createGroups(teamGroup(three, quoted(0, 9, 10))).andExpect(status().isConflict());
        createGroups(teamGroup(three, quoted(9, 10, 11))).andExpect(status().isCreated());

        call(get("/api/v1/mats/" + matId(1) + "/board"), "arbitro1")
                .andExpect(jsonPath("$.groups[0].members[3].ghost").value(true))
                .andExpect(jsonPath("$.groups[0].members[3].teamNumber").value(5));
        // The ghost team is made of team 4's members, which stays free to be grouped; ghosts are not listed.
        call(get(event() + "/categories/" + category() + "/teams"), "ayudante1")
                .andExpect(jsonPath("$[*].number", contains(1, 2, 3, 4)))
                .andExpect(jsonPath("$[3].groupNumber").doesNotExist());
    }

    @Test
    void anIndividualGroupInATeamCategoryOnlyTakesThoseWithoutATeam() throws Exception {
        createTeam(0, 1, 2).andExpect(status().isCreated());

        createGroups(individualGroup(2, 3, 4, 5)).andExpect(status().isConflict());
        createGroups(individualGroup(3, 4, 5, 6))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.groupNumbers", contains(1)));
        createTeam(3, 7, 8).andExpect(status().isConflict());
    }

    @Test
    void aTeamIsBusyWhenAnyMemberFightsAndOnlyItsMatchesWait() throws Exception {
        var teams = teams(3);
        // The individual group on a mat of its own, then the category's matches to the free mats: the mode only
        // applies to the groups made after it.
        matMode("OWN");
        createGroups(individualGroup(12, 13, 9, 10)).andExpect(status().isCreated());
        matMode("SHARED");
        createGroups(teamGroup(teams, quoted(12, 9, 11))).andExpect(status().isCreated());
        // Participant 12 is fighting on mat 1, so the ghost team (12, 9, 11) on mat 2 must wait.
        jdbc.sql("update fight_match set status = 'IN_PROGRESS', started_at = ? where id = ?")
                .params(
                        Timestamp.from(clock.instant()),
                        jdbc.sql("select id from fight_match where red_participant_id = ? and blue_participant_id = ?")
                                .params(teens.get(12), teens.get(13))
                                .query(UUID.class)
                                .single())
                .update();

        // The pool's matches are on the queues of mats 2 to 5 (mat 1 has its individual group).
        var shown = poolMatches(2, 5);
        var first =
                shown.stream().filter(m -> m.get("order").equals(0)).findFirst().orElseThrow();
        var second =
                shown.stream().filter(m -> m.get("order").equals(1)).findFirst().orElseThrow();
        assertThat(first.get("available")).isEqualTo(true);
        assertThat(second.get("available")).isEqualTo(false);
        // The mat manager sees where the ghost team is and when it will be free: 12 on mat 1 (1:00 + 30 s
        // of rest), and 12 and 9 still have 4 matches there.
        var corners =
                List.of((Map<String, Object>) second.get("redCorner"), (Map<String, Object>) second.get("blueCorner"));
        assertThat(corners).anySatisfy(c -> {
            assertThat(c.get("fightingOnMat")).isEqualTo(1);
            assertThat(c.get("freeAt"))
                    .isEqualTo(clock.instant().plusSeconds(90).toString());
            assertThat(c.get("pendingMats")).isEqualTo(List.of(1, 1, 1, 1));
        });
    }

    private void matMode(String mode) {
        jdbc.sql("update event_category set mat_mode = ? where id = ?")
                .params(mode, category())
                .update();
    }

    // The pool matches the boards of mats from..to show, each once.
    @SuppressWarnings("unchecked")
    private List<Map<String, Object>> poolMatches(int from, int to) throws Exception {
        var seen = new java.util.LinkedHashMap<Object, Map<String, Object>>();
        for (int mat = from; mat <= to; mat++) {
            var board = call(get("/api/v1/mats/" + matId(mat) + "/board"), "arbitro" + mat)
                    .andReturn()
                    .getResponse()
                    .getContentAsString();
            List<Map<String, Object>> pool = JsonPath.read(board, "$.matches[?(@.pool == true)]");
            for (var m : pool) {
                assertThat(seen).as("a pool match on two queues").doesNotContainKey(m.get("id"));
                seen.put(m.get("id"), m);
            }
        }
        return new ArrayList<>(seen.values());
    }

    @Test
    void everyTeamMemberGetsAttendanceAndTheTeamsPointsButTheGhostTeamNothing() throws Exception {
        var teams = teams(3);
        createGroups(teamGroup(teams, quoted(9, 10, 11))).andExpect(status().isCreated());
        var ghostTeam =
                jdbc.sql("select id from team where ghost").query(UUID.class).single();

        var match = teamMatch(teams.get(0), teams.get(1));
        call(get("/api/v1/matches/" + match), "arbitro1")
                .andExpect(jsonPath("$.red.teamNumber").value(1))
                .andExpect(jsonPath("$.red.members", hasSize(3)))
                .andExpect(jsonPath("$.red.oneHandRule").value(false));
        // Team matches have no points limit: the time ends them.
        matManager(match, "START", null);
        points(match, "RED", 15);
        clock.advance(Duration.ofMinutes(3));
        matManager(match, "FINISH", null);
        clock.advance(Duration.ofMinutes(1));
        var ghostMatch = teamMatch(teams.get(2), ghostTeam);
        matManager(ghostMatch, "START", null);
        points(ghostMatch, "RED", 4);
        points(ghostMatch, "BLUE", 15);
        clock.advance(Duration.ofMinutes(3));
        matManager(ghostMatch, "FINISH", null);

        call(get(event() + "/standings"), "club1")
                .andExpect(jsonPath("$[?(@.participantId == '%s')].total".formatted(teens.get(0)))
                        .value(25))
                .andExpect(jsonPath("$[?(@.participantId == '%s')].teamNumber".formatted(teens.get(0)))
                        .value(1))
                .andExpect(jsonPath("$[?(@.participantId == '%s')].total".formatted(teens.get(2)))
                        .value(25))
                .andExpect(jsonPath("$[?(@.participantId == '%s')].total".formatted(teens.get(4)))
                        .value(10))
                .andExpect(jsonPath("$[?(@.participantId == '%s')].total".formatted(teens.get(7)))
                        .value(14))
                .andExpect(jsonPath("$[?(@.participantId == '%s')].matches".formatted(teens.get(7)))
                        .value(1))
                .andExpect(jsonPath("$[?(@.participantId == '%s')].total".formatted(teens.get(9)))
                        .value(0));
        var csv = call(get(event() + "/export/matches.csv"), "club1")
                .andReturn()
                .getResponse()
                .getContentAsString(StandardCharsets.UTF_8);
        // Each team with its members; the club column after each one is empty (no clubs here).
        assertThat(csv).contains(";Equipo 1 (AlumnoA Prueba, AlumnoB Prueba, AlumnoC Prueba);;Equipo 2 (");
    }

    @Test
    void aTeamCanBeMadeOfGhostsOnly() throws Exception {
        teams(1);
        // 0, 1 and 2 are team 1: they fill a whole team in, which can be grouped like any other.
        createTeam(new int[] {0, 1, 2}, 0, 1, 2)
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.number").value(2))
                .andExpect(jsonPath("$.members[0].ghost").value(true))
                .andExpect(jsonPath("$.members[2].ghost").value(true));
        call(get(event() + "/categories/" + category() + "/teams"), "ayudante1")
                .andExpect(jsonPath("$.length()").value(2));
    }

    @Test
    void withoutWildcardsInTheEventNoTeamHasAGhost() throws Exception {
        teams(1);
        jdbc.sql("insert into event_options (event_id, multiple_tests, team_categories, wildcards)"
                        + " values (?, false, true, false)")
                .param(eventId)
                .update();

        createTeam(new int[] {9, 10, 0}, 0)
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.code").value("WILDCARDS_OFF"));
        createTeam(9, 10, 11).andExpect(status().isCreated());
    }

    @Test
    void aGhostMemberFillsATeamInWithoutScoringForIt() throws Exception {
        var full = teams(3);
        // 9 and 10 are only two: 0, already in team 1, fills the third place as a ghost.
        var body = createTeam(new int[] {9, 10, 0}, 0)
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.members[0].ghost").value(false))
                .andExpect(jsonPath("$.members[2].ghost").value(true))
                .andReturn()
                .getResponse()
                .getContentAsString();
        var filled = UUID.fromString(JsonPath.read(body, "$.id"));
        createTeam(new int[] {11, 12, 13}, 1).andExpect(status().isBadRequest());
        // A real member must still be free: 1 is in team 1.
        createTeam(new int[] {11, 12, 1}, 11).andExpect(status().isConflict());

        // Team 1 and the filled team share 0: never in one group.
        createGroups(teamGroup(List.of(full.get(0), full.get(1), full.get(2), filled), null))
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.code").value("SAME_FIGHTER"));
        // A wildcard team of two fills the group in.
        createGroups(teamGroup(List.of(full.get(1), full.get(2), filled), quoted(11, 12)))
                .andExpect(status().isCreated());
        var match = teamMatch(full.get(1), filled);
        call(get("/api/v1/matches/" + match), "arbitro1")
                .andExpect(jsonPath("$.blue.members[2]").value("AlumnoA Prueba (comodín)"));
        matManager(match, "START", null);
        points(match, "BLUE", 15);
        clock.advance(Duration.ofMinutes(3));
        matManager(match, "FINISH", null);

        call(get(event() + "/standings"), "club1")
                .andExpect(jsonPath("$[?(@.participantId == '%s')].total".formatted(teens.get(9)))
                        .value(25))
                .andExpect(jsonPath("$[?(@.participantId == '%s')].teamNumber".formatted(teens.get(9)))
                        .value(4))
                // The wildcard member scores nothing for the filled team (team 1 has no group).
                .andExpect(jsonPath("$[?(@.participantId == '%s')].total".formatted(teens.get(0)))
                        .value(0))
                .andExpect(jsonPath("$[?(@.participantId == '%s')].matches".formatted(teens.get(0)))
                        .value(0))
                .andExpect(jsonPath("$[?(@.participantId == '%s')].teamNumber".formatted(teens.get(0)))
                        .value(1));
        call(get(event() + "/categories/" + category() + "/teams"), "ayudante2")
                .andExpect(jsonPath("$[3].members[2].ghost").value(true));
    }

    @Test
    void theClubSetsCategoriesUntilTheyAreInUse() throws Exception {
        createTeam(0, 1, 2).andExpect(status().isCreated());
        var current = call(get(event() + "/settings"), "club1")
                .andExpect(jsonPath("$.categories[5].format").value("TEAM"))
                .andExpect(jsonPath("$.categories[5].minGroupSize").value(4))
                .andExpect(jsonPath("$.categories[5].maxGroupSize").value(4))
                .andExpect(jsonPath("$.categories[5].returnLeg").value(false))
                .andReturn()
                .getResponse()
                .getContentAsString();
        List<String> ids = JsonPath.read(current, "$.categories[*].id");

        // The team category in use keeps its team size, but can change its name.
        updateCategories(categories(ids, "15-16", 2, 4)).andExpect(status().isConflict());
        updateCategories(categories(ids, "Cadete", 3, 5))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$[5].name").value("Cadete"))
                .andExpect(jsonPath("$[5].minGroupSize").value(2))
                .andExpect(jsonPath("$[5].maxGroupSize").value(5));
        updateCategories(categories(ids, "Cadete", 3, 9)).andExpect(status().isBadRequest());
        // Its groups would be scored over one and two legs at once.
        updateCategories(categories(ids, "Cadete", 3, 5).replace("\"returnLeg\":false", "\"returnLeg\":true"))
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.code").value("RETURN_LEG_IN_USE"));
        updateCategories(categories(ids.subList(0, 5), "Cadete", 3, 4)).andExpect(status().isConflict());
        updateCategories("""
                [{"name":"A","minAge":4,"maxAge":10,"format":"INDIVIDUAL"},
                 {"name":"B","minAge":10,"maxAge":20,"format":"INDIVIDUAL"}]""").andExpect(status().isBadRequest());
        call(put(event() + "/categories").content("{\"categories\":" + categories(ids, "X", 3, 4) + "}"), "ayudante1")
                .andExpect(status().isForbidden());
    }

    private UUID participant(String firstName, int age) {
        var participant = new Participant(eventId, clock.instant());
        participant.update(firstName, "Prueba", LocalDate.of(2027, 3, 1).minusYears(age), 160, true);
        return participants.save(participant).getId();
    }

    /** Teams of participants 0-2, 3-5, 6-8… */
    private List<UUID> teams(int count) throws Exception {
        var result = new ArrayList<UUID>();
        for (int i = 0; i < count; i++) {
            var body = createTeam(3 * i, 3 * i + 1, 3 * i + 2)
                    .andExpect(status().isCreated())
                    .andReturn()
                    .getResponse()
                    .getContentAsString();
            result.add(UUID.fromString(JsonPath.read(body, "$.id")));
        }
        return result;
    }

    private ResultActions createTeam(int... positions) throws Exception {
        return call(post(event() + "/categories/" + category() + "/teams").content(members(positions)), "ayudante1");
    }

    /** A team of {@code members} where {@code ghosts} fill it in without scoring. */
    private ResultActions createTeam(int[] members, int... ghosts) throws Exception {
        return call(
                post(event() + "/categories/" + category() + "/teams")
                        .content("""
                        {"participantIds":[%s],"ghostIds":[%s]}""".formatted(quoted(members), quoted(ghosts))),
                "ayudante1");
    }

    private ResultActions createGroups(String group) throws Exception {
        return call(post(event() + "/groups").content("""
                        {"categoryId":"%s","groups":[%s]}""".formatted(category(), group)), "ayudante1");
    }

    private ResultActions updateCategories(String categories) throws Exception {
        return call(put(event() + "/categories").content("{\"categories\":" + categories + "}"), "club1");
    }

    /** The demo's categories with the 6th renamed and resized; ids decide which ones are kept. */
    private String categories(List<String> ids, String sixthName, int teamSize, int maxGroupSize) {
        String[][] bands = {
            {"4-6", "4", "6"},
            {"7-8", "7", "8"},
            {"9-10", "9", "10"},
            {"11-12", "11", "12"},
            {"13-14", "13", "14"},
            {sixthName, "15", "16"},
            {"17-19", "17", "19"},
            {"20-25", "20", "25"},
            {"26+", "26", "120"}
        };
        var result = new ArrayList<String>();
        for (int i = 0; i < ids.size(); i++) {
            var team = i >= 5;
            result.add("""
                    {"id":"%s","name":"%s","minAge":%s,"maxAge":%s,"format":"%s","teamSize":%s,                    "minGroupSize":2,"maxGroupSize":%d,"returnLeg":false}""".formatted(
                            ids.get(i),
                            bands[i][0],
                            bands[i][1],
                            bands[i][2],
                            team ? "TEAM" : "INDIVIDUAL",
                            team ? (i == 5 ? teamSize : 3) : "null",
                            maxGroupSize));
        }
        return "[" + String.join(",", result) + "]";
    }

    private String teamGroup(List<UUID> teams, String ghostTeam) {
        var teamIds = teams.stream().map(id -> "\"" + id + "\"").collect(Collectors.joining(","));
        return ghostTeam == null
                ? "{\"teamIds\":[%s]}".formatted(teamIds)
                : "{\"teamIds\":[%s],\"ghostTeam\":[%s]}".formatted(teamIds, ghostTeam);
    }

    private String individualGroup(int... positions) {
        return "{\"participantIds\":[%s]}".formatted(quoted(positions));
    }

    private String members(int... positions) {
        return "{\"participantIds\":[%s]}".formatted(quoted(positions));
    }

    private static String members(UUID... ids) {
        return "{\"participantIds\":[%s]}"
                .formatted(Arrays.stream(ids).map(id -> "\"" + id + "\"").collect(Collectors.joining(",")));
    }

    private String quoted(int... positions) {
        return Arrays.stream(positions)
                .mapToObj(i -> "\"" + teens.get(i) + "\"")
                .collect(Collectors.joining(","));
    }

    private String[] ids(int... positions) {
        return Arrays.stream(positions).mapToObj(i -> teens.get(i).toString()).toArray(String[]::new);
    }

    private void points(UUID match, String side, int count) throws Exception {
        for (int i = 0; i < count; i++) {
            matManager(match, "POINT", side);
        }
    }

    private void matManager(UUID match, String type, String side) throws Exception {
        call(
                        post("/api/v1/matches/" + match + "/events").content("""
                                {"type":"%s","side":%s,"reason":null,"knownEvents":%d}""".formatted(
                                        type, side == null ? "null" : "\"" + side + "\"", knownEvents(match))),
                        "arbitro1")
                .andExpect(status().isOk());
    }

    private String event() {
        return "/api/v1/events/" + eventId;
    }

    private UUID category() {
        return category("15-16");
    }

    private UUID category(String name) {
        return jdbc.sql("select id from event_category where name = ?")
                .param(name)
                .query(UUID.class)
                .single();
    }

    private UUID matId(int number) {
        return jdbc.sql("select id from mat where number = ?")
                .param(number)
                .query(UUID.class)
                .single();
    }

    private UUID teamMatch(UUID red, UUID blue) {
        return jdbc.sql("select id from fight_match where red_team_id = ? and blue_team_id = ?")
                .params(red, blue)
                .query(UUID.class)
                .single();
    }
}
