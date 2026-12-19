package dev.rgal.brackety.devdata.scenarios;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;

import com.jayway.jsonpath.JsonPath;
import dev.rgal.brackety.auth.AuthIntegrationTest;
import dev.rgal.brackety.auth.AuthService;
import dev.rgal.brackety.auth.account.VerifiedAccounts;
import dev.rgal.brackety.devdata.ScenarioContext;
import dev.rgal.brackety.event.EventAccess;
import dev.rgal.brackety.event.EventCategoryRepository;
import dev.rgal.brackety.event.EventOptions;
import dev.rgal.brackety.event.EventOptionsService;
import dev.rgal.brackety.event.EventOrganizationRepository;
import dev.rgal.brackety.event.EventRepository;
import dev.rgal.brackety.event.EventService;
import dev.rgal.brackety.event.EventStaffRepository;
import dev.rgal.brackety.event.MatRepository;
import dev.rgal.brackety.event.OrganizationRepository;
import dev.rgal.brackety.event.PodiumRules;
import dev.rgal.brackety.event.PodiumRules.Criterion;
import dev.rgal.brackety.event.PodiumRules.Tie;
import dev.rgal.brackety.event.RulebookService;
import dev.rgal.brackety.league.NewEventService;
import dev.rgal.brackety.participant.ParticipantRepository;
import java.nio.charset.StandardCharsets;
import java.time.Duration;
import java.time.Instant;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.stream.Collectors;
import java.util.stream.Stream;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.Arguments;
import org.junit.jupiter.params.provider.MethodSource;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.mock.web.MockHttpServletResponse;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.request.MockHttpServletRequestBuilder;

/**
 * Every way a tie is settled, in groups of 3, 4 and 5 of the Trofeo's 11-13 band (one test, mat 3): the podium's
 * («Podios y empates»: share, each criterion, a tiebreak match, the club or the mat manager by hand, and the fallback
 * when the criteria do not break it) and the match's (last to score, best action, fewer warnings, extra time and the
 * mat manager's decision). The results are forced: in each group the first ones beat each other in a ring, so they end
 * level on wins, and how each match is scored decides what the criteria see.
 */
class ChristmasTrophyTiesTest extends AuthIntegrationTest {

    private static final String BAND = "11-13 años";
    private static final int MAT = 3;
    private static final String MAT_MANAGER = "arbitro3";
    private static final List<Integer> SIZES = List.of(3, 4, 5);

    @Autowired
    MockMvc mvc;

    @Autowired
    AuthService auth;

    @Autowired
    VerifiedAccounts accounts;

    @Autowired
    NewEventService newEvents;

    @Autowired
    EventService events;

    @Autowired
    EventRepository eventRepository;

    @Autowired
    EventStaffRepository staff;

    @Autowired
    MatRepository mats;

    @Autowired
    EventCategoryRepository categories;

    @Autowired
    OrganizationRepository clubs;

    @Autowired
    EventOrganizationRepository eventClubs;

    @Autowired
    ParticipantRepository participants;

    @Autowired
    EventAccess access;

    @Autowired
    EventOptionsService options;

    @Autowired
    RulebookService rulebooks;

    private final Map<String, String> tokens = new HashMap<>();
    private final Map<String, Instant> signedIn = new HashMap<>();
    private ChristmasTrophy.Trophy trophy;

    /** How the matches are scored, so that one criterion and only that one tells the level ones apart. */
    enum Play {
        /** The winner a full throw, nothing else: wins, points and difference all level. */
        LEVEL,
        /** The i-th of the group scores i + 1 small throws in each win: more points, same wins. */
        POINTS,
        /** The i-th wins by i² + 1 small throws (7 at most): same wins, a different difference for most. */
        DIFFERENCE,
        /** Level points; the i-th is warned i times in each match. */
        WARNINGS
    }

    static Stream<Arguments> podiumTies() {
        var cases = new ArrayList<Arguments>();
        cases.add(Arguments.of("share", podium(Tie.SHARE, List.of(), null), Play.LEVEL, "share"));
        cases.add(Arguments.of("the mat manager", podium(Tie.CLUB, List.of(), null), Play.LEVEL, MAT_MANAGER));
        cases.add(Arguments.of("the club", podium(Tie.CLUB, List.of(), null), Play.LEVEL, "club1"));
        cases.add(Arguments.of("a tiebreak match", podium(Tie.MATCH, List.of(), null), Play.LEVEL, "match"));
        cases.add(Arguments.of("points", criteria(Criterion.POINTS), Play.POINTS, "points"));
        cases.add(Arguments.of("difference", criteria(Criterion.POINT_DIFF), Play.DIFFERENCE, "difference"));
        cases.add(Arguments.of("fewer warnings", criteria(Criterion.FEWER_WARNINGS), Play.WARNINGS, "warnings"));
        // A ring: between them all have one win each, so head to head never breaks it and the fallback does.
        cases.add(
                Arguments.of("head to head, then the club", criteria(Criterion.HEAD_TO_HEAD), Play.LEVEL, MAT_MANAGER));
        cases.add(Arguments.of(
                "every criterion, then share",
                podium(Tie.CRITERIA, List.of(Criterion.values()), Tie.SHARE),
                Play.LEVEL,
                "share"));
        cases.add(Arguments.of(
                "points level, then a match",
                podium(Tie.CRITERIA, List.of(Criterion.POINTS, Criterion.HEAD_TO_HEAD), Tie.MATCH),
                Play.LEVEL,
                "match"));
        cases.add(Arguments.of(
                "head to head first, points decide",
                podium(Tie.CRITERIA, List.of(Criterion.HEAD_TO_HEAD, Criterion.POINTS), Tie.CLUB),
                Play.POINTS,
                "points"));
        return cases.stream();
    }

    @ParameterizedTest(name = "{0}")
    @MethodSource("podiumTies")
    void everyPodiumTieIsSettledInGroupsOfThreeFourAndFive(String name, PodiumRules podium, Play play, String settle)
            throws Exception {
        setUp(podium, null);
        for (var size : SIZES) {
            var group = makeGroup(size);
            var members = members(group);
            for (var match : matches(group)) {
                playMatch(match, members, play);
            }
            settle(group, members, size, settle);
        }
    }

    static Stream<Arguments> matchTies() {
        return Stream.of(
                Arguments.of("LAST_TO_SCORE", "[\"LAST_TO_SCORE\",\"MAT_MANAGER\"]"),
                Arguments.of("BEST_ACTION", "[\"BEST_ACTION\",\"MAT_MANAGER\"]"),
                Arguments.of("FEWER_WARNINGS", "[\"FEWER_WARNINGS\",\"MAT_MANAGER\"]"),
                Arguments.of("EXTRA_TIME", "[\"EXTRA_TIME\"]"),
                Arguments.of("MAT_MANAGER", "[\"MAT_MANAGER\"]"));
    }

    // Every match ends level on points and the rule names the winner the ring wants.
    @ParameterizedTest(name = "{0}")
    @MethodSource("matchTies")
    void everyMatchTieRuleNamesTheWinnerInGroupsOfThreeFourAndFive(String rule, String tiebreaks) throws Exception {
        setUp(podium(Tie.CLUB, List.of(), null), tiebreaks);
        for (var size : SIZES) {
            var group = makeGroup(size);
            var members = members(group);
            for (var match : matches(group)) {
                playLevel(match, members, rule);
            }
            settle(group, members, size, MAT_MANAGER);
        }
    }

    // --- the groups

    private void setUp(PodiumRules podium, String tiebreaks) throws Exception {
        trophy = new ChristmasTrophy(
                        accounts,
                        newEvents,
                        events,
                        eventRepository,
                        staff,
                        mats,
                        categories,
                        clubs,
                        eventClubs,
                        participants,
                        access,
                        options,
                        rulebooks)
                .setUp(new ScenarioContext(clock), 8);
        options.set(trophy.eventId(), new EventOptions(true, false, true, false, podium));
        jdbc.sql("update modality set min_rest_seconds = 0, changeover_seconds = 0")
                .update();
        if (tiebreaks != null) {
            jdbc.sql("update modality set scoring = jsonb_set(scoring, '{tiebreaks}', ?::jsonb)")
                    .param(tiebreaks)
                    .update();
        }
        call("club1", post(events("/phase/start")));
    }

    private UUID makeGroup(int size) throws Exception {
        var used = jdbc.sql("select participant_id from group_member")
                .query(UUID.class)
                .list();
        var free = trophy.people().get(BAND).stream()
                .filter(p -> !used.contains(p))
                .limit(size)
                .map(id -> "\"" + id + "\"")
                .collect(Collectors.joining(","));
        var created = call("ayudante1", post(events("/groups")).content("""
                {"categoryId":"%s","groups":[{"participantIds":[%s]}],"matId":"%s"}""".formatted(
                        trophy.categories().get(BAND), free, trophy.mats().get(MAT))));
        return UUID.fromString(JsonPath.read(created, "$.groupIds[0]"));
    }

    private List<UUID> members(UUID group) {
        return jdbc.sql("select participant_id from group_member where group_id = ? order by position")
                .param(group)
                .query(UUID.class)
                .list();
    }

    private List<UUID> matches(UUID group) {
        return jdbc.sql("select id from fight_match where group_id = ? and status <> 'FINISHED' order by order_index")
                .param(group)
                .query(UUID.class)
                .list();
    }

    /**
     * Who wins between the i-th and the j-th: the first three (all five in a group of 5) beat each other in a ring,
     * and everyone beats the fourth of a group of 4. So all but that fourth end level on wins.
     */
    static boolean beats(int i, int j, int size) {
        if (size == 4 && (i == 3 || j == 3)) {
            return j == 3;
        }
        var ring = size == 4 ? 3 : size;
        var ahead = Math.floorMod(j - i, ring);
        return ahead >= 1 && ahead <= (ring - 1) / 2;
    }

    // --- the matches

    private void playMatch(UUID match, List<UUID> members, Play play) throws Exception {
        var id = match.toString();
        var view = act(id, "{\"type\":\"START\"");
        var red = members.indexOf(UUID.fromString(JsonPath.read(view, "$.red.participantId")));
        var blue = members.indexOf(UUID.fromString(JsonPath.read(view, "$.blue.participantId")));
        var redWins = beats(red, blue, members.size());
        var winner = redWins ? "RED" : "BLUE";
        var loser = redWins ? "BLUE" : "RED";
        var winnerIndex = redWins ? red : blue;
        var loserIndex = redWins ? blue : red;
        switch (play) {
            case LEVEL -> point(id, winner, 2, "Proyección completa");
            case POINTS -> {
                for (int i = 0; i <= winnerIndex; i++) {
                    point(id, winner, 1, "Proyección incompleta");
                }
            }
            case DIFFERENCE -> {
                for (int i = 0; i < Math.min(winnerIndex * winnerIndex + 1, 7); i++) {
                    point(id, winner, 1, "Proyección incompleta");
                }
            }
            case WARNINGS -> {
                point(id, winner, 2, "Proyección completa");
                warn(id, "RED", red);
                warn(id, "BLUE", blue);
            }
        }
        end(id, winner);
        assertThat((String) JsonPath.read(view(id), "$.winner"))
                .as("winner of %s", id)
                .isEqualTo(winner);
    }

    private void warn(String match, String side, int times) throws Exception {
        for (int i = 0; i < times; i++) {
            act(match, "{\"type\":\"WARNING\",\"side\":\"" + side + "\",\"reason\":\"Pasividad\"");
        }
    }

    // Level on points; {@code rule} decides it for the winner the ring wants.
    private void playLevel(UUID match, List<UUID> members, String rule) throws Exception {
        var id = match.toString();
        var view = act(id, "{\"type\":\"START\"");
        var red = members.indexOf(UUID.fromString(JsonPath.read(view, "$.red.participantId")));
        var blue = members.indexOf(UUID.fromString(JsonPath.read(view, "$.blue.participantId")));
        var winner = beats(red, blue, members.size()) ? "RED" : "BLUE";
        var loser = winner.equals("RED") ? "BLUE" : "RED";
        switch (rule) {
            case "LAST_TO_SCORE" -> {
                point(id, loser, 2, "Proyección completa");
                point(id, winner, 2, "Inmovilización 5 s");
            }
            case "BEST_ACTION" -> {
                point(id, loser, 1, "Proyección incompleta");
                point(id, loser, 1, "Proyección incompleta");
                point(id, winner, 2, "Proyección completa");
            }
            case "FEWER_WARNINGS" -> {
                point(id, winner, 2, "Proyección completa");
                point(id, loser, 2, "Proyección completa");
                act(id, "{\"type\":\"WARNING\",\"side\":\"" + loser + "\",\"reason\":\"Pasividad\"");
            }
            default -> {
                // 0-0: nothing but the rule settles it.
            }
        }
        end(id, winner);
        var finished = view(id);
        assertThat((String) JsonPath.read(finished, "$.winner"))
                .as("%s: winner of a level match %s", rule, finished)
                .isEqualTo(winner);
    }

    private void point(String match, String side, int points, String reason) throws Exception {
        act(
                match,
                "{\"type\":\"POINT\",\"side\":\"%s\",\"points\":%d,\"reason\":\"%s\"".formatted(side, points, reason));
    }

    // Out of time, then whatever the rules still ask for, naming {@code winner}.
    private void end(String match, String winner) throws Exception {
        clock.advance(Duration.ofSeconds(121));
        var view = view(match);
        if (Boolean.TRUE.equals(JsonPath.read(view, "$.needsExtraTime"))) {
            act(match, "{\"type\":\"EXTRA_TIME\",\"side\":\"" + winner + "\"");
            view = view(match);
        }
        if (Boolean.TRUE.equals(JsonPath.read(view, "$.needsMatManagerDecision"))) {
            act(match, "{\"type\":\"MAT_MANAGER_DECISION\",\"side\":\"" + winner + "\"");
        }
        act(match, "{\"type\":\"FINISH\"");
    }

    // --- the podium

    private void settle(UUID group, List<UUID> members, int size, String how) throws Exception {
        var path = events("/groups/" + group + "/standings");
        var standings = call("club1", get(path));
        assertThat((Boolean) JsonPath.read(standings, "$.complete")).isTrue();
        // Everybody but the fourth of a group of 4 is level on wins.
        var level = size == 4 ? 3 : size;
        List<Integer> wins = JsonPath.read(standings, "$.rows[*].wins");
        assertThat(wins.subList(0, level)).as(standings).containsOnly(wins.getFirst());
        switch (how) {
            case "share" -> {
                assertThat((Object) JsonPath.read(standings, "$.pendingTie"))
                        .as(standings)
                        .isNull();
                List<Integer> places = JsonPath.read(standings, "$.rows[*].place");
                assertThat(places.subList(0, level))
                        .as("the level ones share: " + standings)
                        .containsOnly(1);
            }
            case "match" -> settleByMatches(group, members, size, standings);
            case "points", "difference", "warnings" -> {
                // The level ones go down the criterion; those it leaves level are the mat manager's to order.
                List<Map<String, Object>> rows = JsonPath.read(standings, "$.rows");
                var metric = new ArrayList<Integer>();
                for (var row : rows.subList(0, level)) {
                    metric.add(
                            switch (how) {
                                case "points" -> (Integer) row.get("points");
                                case "warnings" -> -(Integer) row.get("warnings");
                                default -> difference(group, UUID.fromString((String) row.get("competitorId")));
                            });
                }
                assertThat(metric).as(how + ": " + standings).isSortedAccordingTo(Comparator.reverseOrder());
                assertThat(metric.stream().distinct().count())
                        .as("the scoring tells some apart: " + metric)
                        .isGreaterThan(1);
                if (JsonPath.read(standings, "$.pendingTie") != null) {
                    settle(group, members, size, MAT_MANAGER);
                    return;
                }
                checkPlaces(standings, size);
            }
            default -> {
                assertThat((String) JsonPath.read(standings, "$.pendingTie"))
                        .as(standings)
                        .isEqualTo("DECIDE");
                assertThat((Boolean) JsonPath.read(standings, "$.awaitsMatManager"))
                        .isTrue();
                List<String> tied = JsonPath.read(standings, "$.rows[?(@.tied == true)].competitorId");
                // Somebody else's mat manager and the podium table cannot; then whoever settles it, in reverse.
                var body = "{\"order\":["
                        + tied.reversed().stream().map(id -> "\"" + id + "\"").collect(Collectors.joining(",")) + "]}";
                var tiebreak = put(events("/groups/" + group + "/tiebreak")).content(body);
                assertThat(status(
                                        "arbitro1",
                                        put(events("/groups/" + group + "/tiebreak"))
                                                .content(body))
                                .getStatus())
                        .isEqualTo(403);
                assertThat(status(
                                        "ayudante2",
                                        put(events("/groups/" + group + "/tiebreak"))
                                                .content(body))
                                .getStatus())
                        .isEqualTo(403);
                standings = call(how, tiebreak);
                assertThat((Object) JsonPath.read(standings, "$.pendingTie"))
                        .as(standings)
                        .isNull();
                List<String> order = JsonPath.read(standings, "$.rows[*].competitorId");
                assertThat(order.subList(0, tied.size())).containsExactlyElementsOf(tied.reversed());
                List<String> decided = JsonPath.read(standings, "$.rows[?(@.decided == true)].competitorId");
                assertThat(decided).as("marked as decided").containsExactlyInAnyOrderElementsOf(tied);
                checkPlaces(standings, size);
                // Asked again, the same order: nothing changes.
                assertThat(call(
                                how,
                                put(events("/groups/" + group + "/tiebreak")).content(body)))
                        .isEqualTo(standings);
            }
        }
    }

    // The level ones fight tiebreak matches, the ring's order breaks the ring, until nothing is pending.
    private void settleByMatches(UUID group, List<UUID> members, int size, String standings) throws Exception {
        List<Integer> winsBefore = JsonPath.read(standings, "$.rows[*].wins");
        for (int round = 0; round < 3 && JsonPath.read(standings, "$.pendingTie") != null; round++) {
            assertThat((String) JsonPath.read(standings, "$.pendingTie"))
                    .as(standings)
                    .isEqualTo("MATCH");
            call(MAT_MANAGER, post(events("/groups/" + group + "/tiebreak-matches")));
            // Pressed twice (two phones): no second set of matches.
            var twice = status(MAT_MANAGER, post(events("/groups/" + group + "/tiebreak-matches")));
            assertThat(twice.getStatus()).as(twice.getContentAsString()).isIn(200, 409);
            for (var match : matches(group)) {
                var id = match.toString();
                var view = act(id, "{\"type\":\"START\"");
                var red = members.indexOf(UUID.fromString(JsonPath.read(view, "$.red.participantId")));
                var blue = members.indexOf(UUID.fromString(JsonPath.read(view, "$.blue.participantId")));
                var winner = red < blue ? "RED" : "BLUE";
                point(id, winner, 2, "Proyección completa");
                end(id, winner);
            }
            standings = call("club1", get(events("/groups/" + group + "/standings")));
        }
        assertThat((Object) JsonPath.read(standings, "$.pendingTie"))
                .as(standings)
                .isNull();
        List<Integer> winsAfter = JsonPath.read(standings, "$.rows[*].wins");
        assertThat(winsAfter)
                .as("tiebreak matches count for nothing else")
                .containsExactlyInAnyOrderElementsOf(winsBefore);
        checkPlaces(standings, size);
        assertThat(jdbc.sql("select count(*) from fight_match where group_id = ? and tiebreak")
                        .param(group)
                        .query(Integer.class)
                        .single())
                .isPositive();
    }

    // From the third down every child is a bronze, once nothing is level.
    private static void checkPlaces(String standings, int size) {
        List<Integer> places = JsonPath.read(standings, "$.rows[*].place");
        var expected = new ArrayList<>(List.of(1, 2));
        while (expected.size() < size) {
            expected.add(3);
        }
        assertThat(places).as(standings).containsExactlyElementsOf(expected);
    }

    // Points scored minus received in the group's own matches.
    private int difference(UUID group, UUID competitor) {
        return jdbc.sql("""
                        select coalesce(sum(case when red_participant_id = ? then red_score - blue_score
                                                 else blue_score - red_score end), 0)
                        from fight_match where group_id = ? and not tiebreak
                          and ? in (red_participant_id, blue_participant_id)""")
                .params(competitor, group, competitor)
                .query(Integer.class)
                .single();
    }

    // --- plumbing

    private static PodiumRules podium(Tie tie, List<Criterion> criteria, Tie fallback) {
        return new PodiumRules(1, 1, 3, tie, criteria, fallback);
    }

    private static PodiumRules criteria(Criterion criterion) {
        return podium(Tie.CRITERIA, List.of(criterion), Tie.CLUB);
    }

    private String events(String path) {
        return "/api/v1/events/" + trophy.eventId() + path;
    }

    private String view(String match) throws Exception {
        return call(MAT_MANAGER, get("/api/v1/matches/" + match));
    }

    private String act(String match, String body) throws Exception {
        var known = jdbc.sql("select count(*) from match_event where match_id = ?::uuid and not automatic")
                .param(match)
                .query(Integer.class)
                .single();
        return call(
                MAT_MANAGER,
                post("/api/v1/matches/" + match + "/events").content(body + ",\"knownEvents\":" + known + "}"));
    }

    private String call(String user, MockHttpServletRequestBuilder request) throws Exception {
        var response = status(user, request);
        assertThat(response.getStatus())
                .as(user + " " + response.getContentAsString())
                .isBetween(200, 204);
        return response.getContentAsString();
    }

    private MockHttpServletResponse status(String user, MockHttpServletRequestBuilder request) throws Exception {
        // Phones renew their sessions as the clock runs.
        if (clock.instant().isAfter(signedIn.getOrDefault(user, Instant.MIN).plusSeconds(300))) {
            tokens.put(user, auth.login(user, user, "127.0.0.1").accessToken());
            signedIn.put(user, clock.instant());
        }
        var response = mvc.perform(request.header(HttpHeaders.AUTHORIZATION, "Bearer " + tokens.get(user))
                        .contentType(MediaType.APPLICATION_JSON))
                .andReturn()
                .getResponse();
        response.setCharacterEncoding(StandardCharsets.UTF_8.name());
        return response;
    }
}
