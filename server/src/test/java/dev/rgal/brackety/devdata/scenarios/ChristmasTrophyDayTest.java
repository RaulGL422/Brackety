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
import dev.rgal.brackety.event.EventOptionsService;
import dev.rgal.brackety.event.EventOrganizationRepository;
import dev.rgal.brackety.event.EventRepository;
import dev.rgal.brackety.event.EventService;
import dev.rgal.brackety.event.EventStaffRepository;
import dev.rgal.brackety.event.MatRepository;
import dev.rgal.brackety.event.OrganizationRepository;
import dev.rgal.brackety.event.RulebookService;
import dev.rgal.brackety.league.NewEventService;
import dev.rgal.brackety.participant.ParticipantRepository;
import java.nio.charset.StandardCharsets;
import java.time.Duration;
import java.util.ArrayList;
import java.util.Collections;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Random;
import java.util.UUID;
import java.util.stream.Collectors;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.mock.web.MockHttpServletResponse;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.request.MockHttpServletRequestBuilder;

/**
 * The whole XIV Trofeo de Navidad through the real API (docs/producto/competicion-2026-12-20.md), from the scenario's
 * event: the club starts it, the helper makes groups of 4 with each age band on its mat, and the mat managers play what
 * their board proposes, scoring actions by name (a locked or not yet allowed one is refused and they press another),
 * the duel without a clock and the mat manager deciding ties at the end of the time. At the end every match is played,
 * every mat went through its tests in order, every group has one first and one second (the mat manager breaking a tie
 * when nothing else does) and the downloads still work.
 */
class ChristmasTrophyDayTest extends AuthIntegrationTest {

    private static final int MOST_ACTIONS = 8;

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

    private final Random random = new Random(2026);
    private final Map<String, String> tokens = new HashMap<>();
    private UUID eventId;

    @Test
    void theWholeTrophyIsPlayedTestAfterTestOnEveryMat() throws Exception {
        new ChristmasTrophy(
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
                .setUp(new ScenarioContext(clock), 0);
        eventId = jdbc.sql("select id from event").query(UUID.class).single();
        // Nobody waits to rest between matches here: the order of the tests is what is under test.
        jdbc.sql("update modality set min_rest_seconds = 0, changeover_seconds = 0")
                .update();
        call("club1", post(events("/phase/start")));
        for (var band : ChristmasTrophy.BANDS) {
            makeGroups(band);
        }

        var played = new HashMap<Integer, List<Integer>>();
        for (int round = 0; round < 500 && pending() > 0; round++) {
            // The clock runs on: sessions are signed in again, as the mat managers' phones renew them.
            tokens.clear();
            for (var band : ChristmasTrophy.BANDS) {
                playNext(band)
                        .ifPresent(stage -> played.computeIfAbsent(band.mat(), m -> new ArrayList<>())
                                .add(stage));
            }
        }

        assertThat(pending()).as("matches left").isZero();
        for (var band : ChristmasTrophy.BANDS) {
            var stages = played.get(band.mat());
            assertThat(stages).as("tests played on mat %d", band.mat()).isSortedAccordingTo(Integer::compare);
            assertThat(stages.getLast()).isEqualTo(band.tests().size() - 1);
        }
        checkTheGroups();
        for (var download : List.of("/export/full", "/export/matches.csv", "/export/timeline.csv")) {
            call("club1", get(events(download)));
        }
    }

    // Groups of 4 in each band, on the band's mat.
    private void makeGroups(ChristmasTrophy.Band band) throws Exception {
        var category = jdbc.sql("select id from event_category where name = ?")
                .param(band.name())
                .query(UUID.class)
                .single();
        var people = new ArrayList<>(jdbc.sql("select id from participant where category_id = ?")
                .param(category)
                .query(UUID.class)
                .list());
        Collections.shuffle(people, random);
        var mat = matId(band.mat());
        for (int i = 0; i < people.size(); i += 4) {
            var ids = people.subList(i, i + 4).stream()
                    .map(id -> "\"" + id + "\"")
                    .collect(Collectors.joining(","));
            call("ayudante1", post(events("/groups")).content("""
                            {"categoryId":"%s","groups":[{"participantIds":[%s]}],"matId":"%s"}""".formatted(category, ids, mat)));
        }
    }

    // The match the band's mat proposes, played to the end; its test's place in the band's tests.
    private java.util.Optional<Integer> playNext(ChristmasTrophy.Band band) throws Exception {
        var matManager = "arbitro" + band.mat();
        String match = JsonPath.read(
                call(matManager, get("/api/v1/mats/" + matId(band.mat()) + "/board")), "$.recommendedMatchId");
        if (match == null) {
            return java.util.Optional.empty();
        }
        var view = act(matManager, match, "{\"type\":\"START\"");
        String test = JsonPath.read(view, "$.test");
        List<Map<String, Object>> actions = JsonPath.read(view, "$.scoring.actions");
        int length = JsonPath.read(view, "$.lengthSeconds");
        for (int i = 0; i < MOST_ACTIONS && ended(view) == null; i++) {
            var action = actions.get(random.nextInt(actions.size()));
            var answer = send(matManager, match, """
                    {"type":"POINT","side":"%s","points":%d,"reason":"%s\"""".formatted(
                            random.nextBoolean() ? "RED" : "BLUE", action.get("value"), action.get("label")));
            // Locked, or not yet allowed: the mat manager presses something else.
            assertThat(answer.getStatus()).as(answer.getContentAsString()).isIn(200, 409);
            view = view(matManager, match);
            clock.advance(Duration.ofSeconds(2));
        }
        if (ended(view) == null) {
            assertThat(length).as("only a timed test ends without its limit").isPositive();
            clock.advance(Duration.ofSeconds(length));
            view = view(matManager, match);
        }
        if (Boolean.TRUE.equals(JsonPath.read(view, "$.needsMatManagerDecision"))) {
            act(
                    matManager,
                    match,
                    "{\"type\":\"MAT_MANAGER_DECISION\",\"side\":\"" + (random.nextBoolean() ? "RED" : "BLUE") + "\"");
        }
        act(matManager, match, "{\"type\":\"FINISH\"");
        return java.util.Optional.of(band.tests().indexOf(test));
    }

    private void checkTheGroups() throws Exception {
        var groups = jdbc.sql("select g.id, m.number from fight_group g join mat m on m.id = g.mat_id")
                .query((rs, i) -> Map.entry(rs.getObject(1, UUID.class), rs.getInt(2)))
                .list();
        for (var group : groups) {
            var path = events("/groups/" + group.getKey() + "/standings");
            var standings = call("club1", get(path));
            assertThat((Boolean) JsonPath.read(standings, "$.complete")).isTrue();
            if (Boolean.TRUE.equals(JsonPath.read(standings, "$.awaitsMatManager"))) {
                List<String> tied = JsonPath.read(standings, "$.rows[?(@.tied == true)].competitorId");
                standings = call(
                        "arbitro" + group.getValue(),
                        put(events("/groups/" + group.getKey() + "/tiebreak"))
                                .content("{\"order\":["
                                        + tied.stream()
                                                .map(id -> "\"" + id + "\"")
                                                .collect(Collectors.joining(",")) + "]}"));
            }
            List<Integer> places = JsonPath.read(standings, "$.rows[*].place");
            assertThat(places).as("places of group %s", group.getKey()).containsExactly(1, 2, 3, 3);
        }
    }

    private Object ended(String view) {
        return JsonPath.read(view, "$.endReason");
    }

    private int pending() {
        return jdbc.sql("select count(*) from fight_match where status <> 'FINISHED'")
                .query(Integer.class)
                .single();
    }

    private UUID matId(int number) {
        return jdbc.sql("select id from mat where number = ? and event_id = ?")
                .params(number, eventId)
                .query(UUID.class)
                .single();
    }

    private String events(String path) {
        return "/api/v1/events/" + eventId + path;
    }

    private String view(String user, String match) throws Exception {
        return call(user, get("/api/v1/matches/" + match));
    }

    private String act(String user, String match, String body) throws Exception {
        var answer = send(user, match, body);
        assertThat(answer.getStatus())
                .as(body + " → " + answer.getContentAsString())
                .isEqualTo(200);
        return answer.getContentAsString();
    }

    // {@code body} without its closing brace: the screen's count of actions goes last.
    private MockHttpServletResponse send(String user, String match, String body) throws Exception {
        var known = jdbc.sql("select count(*) from match_event where match_id = ? and not automatic")
                .param(UUID.fromString(match))
                .query(Integer.class)
                .single();
        var response = mvc.perform(authorized(
                        user,
                        post("/api/v1/matches/" + match + "/events").content(body + ",\"knownEvents\":" + known + "}")))
                .andReturn()
                .getResponse();
        response.setCharacterEncoding(StandardCharsets.UTF_8.name());
        return response;
    }

    private String call(String user, MockHttpServletRequestBuilder request) throws Exception {
        var response = mvc.perform(authorized(user, request)).andReturn().getResponse();
        response.setCharacterEncoding(StandardCharsets.UTF_8.name());
        assertThat(response.getStatus()).as(response.getContentAsString()).isBetween(200, 201);
        return response.getContentAsString();
    }

    private MockHttpServletRequestBuilder authorized(String user, MockHttpServletRequestBuilder request) {
        var token =
                tokens.computeIfAbsent(user, u -> auth.login(u, u, "127.0.0.1").accessToken());
        return request.header(HttpHeaders.AUTHORIZATION, "Bearer " + token).contentType(MediaType.APPLICATION_JSON);
    }
}
