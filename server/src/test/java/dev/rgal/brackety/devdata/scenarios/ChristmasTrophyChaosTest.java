package dev.rgal.brackety.devdata.scenarios;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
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
import java.util.HashMap;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Map;
import java.util.Random;
import java.util.UUID;
import java.util.stream.Collectors;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.mock.web.MockHttpServletResponse;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.request.MockHttpServletRequestBuilder;

/**
 * The Trofeo de Navidad played the way the day really goes wrong (docs/producto/competicion-2026-12-20.md): groups of 3,
 * 4 and 5 with wildcards, a mat manager by QR cut off in the middle of a match, an invited helper with «Control» moving
 * groups between mats of different tests, a mat disabled halfway, matches reopened after their tie was decided, wrong
 * people pressing buttons, stale devices and nonsense bodies. The server never answers 5xx, every match ends, every
 * group gets its medals and the downloads still open. Each surprise is collected and all are reported together.
 */
class ChristmasTrophyChaosTest extends AuthIntegrationTest {

    private static final int MOST_ACTIONS = 10;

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

    private final Random random = new Random(Long.getLong("chaos.seed", 2012));
    private final Map<String, String> tokens = new HashMap<>();
    private final Map<String, java.time.Instant> signedIn = new HashMap<>();
    private final List<String> surprises = new ArrayList<>();
    // Who runs each mat now: «arbitroN» or a QR account's name.
    private final Map<Integer, String> runners = new HashMap<>();
    private ChristmasTrophy.Trophy trophy;
    private UUID eventId;
    private boolean started;

    @AfterEach
    void reportSurprises() {
        assertThat(surprises).as("what broke").isEmpty();
    }

    @Test
    void groupsOfThreeFourAndFiveWithWildcardsAreAllPlayedAndRanked() throws Exception {
        setUp(3);
        // 15, 11 and 7 children: every size the rulebook allows, and wildcards where one is short.
        makeGroups("4-7 años", List.of(5, 4, 3, 3), 0);
        makeGroups("8-10 años", List.of(5, 3, 3), 1);
        makeGroups("11-13 años", List.of(4, 3), 1);
        playTheDay();
        checkEveryGroup();
        checkTheDownloads();
    }

    @Test
    void aMatManagerByQrTakesOverAndIsCutOffInTheMiddleOfAMatch() throws Exception {
        setUp(0);
        makeFours();
        var created = call("club1", post(events("/temporary-access")).content("""
                        {"name":"Pepe QR","role":"MAT_MANAGER","mat":2}"""));
        String link = JsonPath.read(created, "$.link");
        String accessId = JsonPath.read(created, "$.id");
        var code = link.substring(link.indexOf("code=") + 5);
        var signIn = status(null, post("/api/v1/auth/temporary").content("{\"token\":\"" + code + "\"}"));
        expect("QR sign-in", signIn, 200);
        tokens.put("qr", JsonPath.read(signIn.getContentAsString(), "$.accessToken"));
        runners.put(2, "qr");
        // A second sign-in with the same code: a photo of the QR on another phone.
        expectIn(
                "same QR twice",
                status(null, post("/api/v1/auth/temporary").content("{\"token\":\"" + code + "\"}")),
                400,
                401,
                403);
        for (int i = 0; i < 3; i++) {
            playNext(2);
        }
        // The QR mat manager starts a match and the club takes their access away halfway.
        String match = JsonPath.read(call("qr", get(board(2))), "$.recommendedMatchId");
        act("qr", match, "{\"type\":\"START\"");
        scoreSomething("qr", match);
        call("club1", post(events("/temporary-access/" + accessId + "/end")));
        expectIn("QR after «Quitar acceso»", status("qr", get("/api/v1/matches/" + match)), 401, 403);
        expectIn("QR scoring after «Quitar acceso»", send("qr", match, "{\"type\":\"STOP\""), 401, 403);
        // The club gives mat 2 back to its regular mat manager, as Ajustes does.
        var date = jdbc.sql("select event_date::text from event where id = ?")
                .param(eventId)
                .query(String.class)
                .single();
        call("club1", put(events("/settings")).content("""
                {"name":"XIV Trofeo de Navidad","date":"%s","managersByMat":["%s","%s","%s"]}""".formatted(
                        date,
                        trophy.matManagers().get(1),
                        trophy.matManagers().get(2),
                        trophy.matManagers().get(3))));
        runners.put(2, "arbitro2");
        // The regular one picks up the very same match from where it was.
        var view = view("arbitro2", match);
        assertThat((Boolean) JsonPath.read(view, "$.running") || JsonPath.read(view, "$.remainingMs") != null)
                .isTrue();
        finish("arbitro2", match, view);
        playTheDay();
        checkEveryGroup();
    }

    @Test
    void anInvitedHelperWithControlMovesGroupsAcrossMatsOfDifferentTests() throws Exception {
        setUp(0);
        makeFours();
        call("club1", post(events("/invitations")).content("""
                {"email":"control@example.test","role":"GROUPER"}"""));
        var mail = emails.sentTo("control@example.test").getLast();
        var token = mail.link().substring(mail.link().indexOf("token=") + 6);
        var helper = accounts.helper("control@example.test");
        call("control@example.test", post("/api/v1/invitations/accept").content("{\"token\":\"" + token + "\"}"));
        expectIn(
                "invitation used twice",
                status(
                        "control@example.test",
                        post("/api/v1/invitations/accept").content("{\"token\":\"" + token + "\"}")),
                200,
                400,
                404,
                409,
                410);
        call("club1", put(events("/staff/" + helper + "/permissions")).content("{\"permissions\":[\"CONTROL\"]}"));
        // Before getting «Control» an ordinary helper could not; with it, the board of every mat.
        for (int round = 0; round < 6; round++) {
            for (int mat = 1; mat <= ChristmasTrophy.MATS; mat++) {
                playNext(mat);
            }
        }
        // The 4-7 band is in the middle of its second test: one of its groups goes to the 11-13 mat.
        var group = groupsOn(1).getFirst();
        call(
                "control@example.test",
                put(events("/control/groups/" + group + "/mat")).content("{\"matId\":\"" + matId(3) + "\"}"));
        // And a single match of the 8-10 band to mat 1, by hand.
        var loose = jdbc.sql("select m.id from fight_match m join mat t on t.id = m.mat_id"
                        + " where t.number = 2 and m.status = 'PENDING' limit 1")
                .query(UUID.class)
                .optional();
        loose.ifPresent(id -> callQuietly(
                "move a single match",
                "control@example.test",
                put(events("/control/matches/" + id + "/mat")).content("{\"matId\":\"" + matId(1) + "\"}")));
        // Their plain helper powers are gone: no groups now.
        expectIn(
                "helper with only Control making groups",
                status("control@example.test", post(events("/groups")).content(groupBody("4-7 años", List.of()))),
                400,
                403);
        playTheDay();
        checkEveryGroup();
        checkEachGroupPlayedItsTestsInOrder();
    }

    @Test
    void aMatIsDisabledHalfwayAndItsGroupsFinishOnTheOthers() throws Exception {
        setUp(0);
        makeFours();
        for (int round = 0; round < 4; round++) {
            for (int mat = 1; mat <= ChristmasTrophy.MATS; mat++) {
                playNext(mat);
            }
        }
        // A match left running on the mat that breaks down.
        String running = JsonPath.read(call("arbitro1", get(board(1))), "$.recommendedMatchId");
        act("arbitro1", running, "{\"type\":\"START\"");
        var groups = groupsOn(1);
        var body = groups.stream()
                .map(g -> "\"" + g + "\":\"" + matId(groups.indexOf(g) % 2 == 0 ? 2 : 3) + "\"")
                .collect(Collectors.joining(",", "{\"groupMats\":{", "}}"));
        var disabled = status(
                "club1", post(events("/control/mats/" + matId(1) + "/disable")).content(body));
        if (disabled.getStatus() == 409) {
            // Refused while a match runs: the mat manager stops it first, as the screen asks.
            finish("arbitro1", running, view("arbitro1", running));
            disabled = status(
                    "club1",
                    post(events("/control/mats/" + matId(1) + "/disable")).content(body));
        }
        expect("disable mat 1", disabled, 200);
        runners.remove(1);
        expectIn(
                "groups to the disabled mat",
                status("ayudante1", post(events("/groups")).content(groupBody("4-7 años", List.of()))),
                400,
                409);
        playTheDay();
        call("club1", post(events("/control/mats/" + matId(1) + "/enable")));
        checkEveryGroup();
        checkEachGroupPlayedItsTestsInOrder();
    }

    @Test
    void aTieDecidedByTheMatManagerIsAskedAgainWhenAReopenedMatchChangesIt() throws Exception {
        setUp(0);
        makeFours();
        playTheDay();
        checkEveryGroup();
        // Every finished match of the 11-13 band reopened in turn, its winner changed, and the group checked again.
        for (var group : groupsOn(3)) {
            var matches = jdbc.sql("select id from fight_match where group_id = ? order by order_index")
                    .param(group)
                    .query(UUID.class)
                    .list();
            for (var match : matches) {
                var id = match.toString();
                act("arbitro3", id, "{\"type\":\"REOPEN\",\"reason\":\"Error del encargado\"");
                var view = view("arbitro3", id);
                // The loser scores the most valuable action twice: the winner changes or the limit ends it.
                var loser = "RED".equals(JsonPath.read(view, "$.winner")) ? "BLUE" : "RED";
                for (int i = 0; i < 2 && ended(view(("arbitro3"), id)) == null; i++) {
                    send(
                            "arbitro3",
                            id,
                            "{\"type\":\"POINT\",\"side\":\"" + loser
                                    + "\",\"points\":2,\"reason\":\"Proyección completa\"");
                }
                finish("arbitro3", id, view("arbitro3", id));
                checkGroup(group);
            }
        }
        // Somebody else's mat manager, an unfinished order and strangers in the order are all refused.
        var group = groupsOn(3).getFirst();
        var path = events("/groups/" + group + "/tiebreak");
        expectIn(
                "tiebreak by another mat's manager",
                status("arbitro1", put(path).content("{\"order\":[\"" + UUID.randomUUID() + "\"]}")),
                403,
                409);
        expectIn("tiebreak with nobody", status("arbitro3", put(path).content("{\"order\":[]}")), 400, 409);
        expectIn(
                "tiebreak with a stranger",
                status("arbitro3", put(path).content("{\"order\":[\"" + UUID.randomUUID() + "\"]}")),
                400,
                409);
        expectIn("tiebreak by the podium table", status("ayudante2", put(path).content("{\"order\":[]}")), 400, 403);
    }

    @Test
    void nonsenseGroupsAndWrongPeopleAreRefusedAndChangeNothing() throws Exception {
        setUp(2);
        var band = "4-7 años";
        var people = trophy.people().get(band);
        var other = trophy.people().get("8-10 años");
        var cases = new java.util.LinkedHashMap<String, String>();
        cases.put("group of 2", groupBody(band, people.subList(0, 2)));
        cases.put("group of 6", groupBody(band, people.subList(0, 6)));
        cases.put("the same child twice", groupBody(band, List.of(people.get(0), people.get(0), people.get(1))));
        cases.put("a child of another band", groupBody(band, List.of(people.get(0), people.get(1), other.get(0))));
        cases.put("a child nobody knows", groupBody(band, List.of(people.get(0), people.get(1), UUID.randomUUID())));
        cases.put("no body", "{}");
        cases.put("a string for a list", "{\"categoryId\":\"" + category(band) + "\",\"groups\":\"x\"}");
        cases.put("only wildcards", """
                {"categoryId":"%s","groups":[{"participantIds":[],"ghostIds":["%s","%s","%s"]}]}""".formatted(category(band), people.get(0), people.get(1), people.get(2)));
        cases.put("two groups at once", """
                {"categoryId":"%s","groups":[{"participantIds":["%s","%s","%s"]},{"participantIds":["%s","%s","%s"]}]}""".formatted(
                        category(band),
                        people.get(0),
                        people.get(1),
                        people.get(2),
                        people.get(3),
                        people.get(4),
                        people.get(5)));
        cases.put(
                "a mat of nowhere",
                groupBody(band, people.subList(0, 4))
                        .replace("\"matId\":\"" + matId(1) + "\"", "\"matId\":\"" + UUID.randomUUID() + "\""));
        // Before the event starts nobody makes groups.
        expectIn(
                "groups before the start",
                status("ayudante1", post(events("/groups")).content(groupBody(band, people.subList(0, 4)))),
                409);
        call("club1", post(events("/phase/start")));
        started = true;
        for (var entry : cases.entrySet()) {
            expectIn(
                    entry.getKey(),
                    status("ayudante1", post(events("/groups")).content(entry.getValue())),
                    400,
                    404,
                    409);
        }
        for (var user : List.of("ayudante2", "arbitro1")) {
            expectIn(
                    user + " making a group",
                    status(user, post(events("/groups")).content(groupBody(band, people.subList(0, 4)))),
                    403);
        }
        assertThat(rows("select count(*) from fight_group"))
                .as("groups after the nonsense")
                .isZero();
        // A real one, then the same children again.
        call("ayudante1", post(events("/groups")).content(groupBody(band, people.subList(0, 4))));
        expectIn(
                "a child already in a group",
                status("ayudante1", post(events("/groups")).content(groupBody(band, people.subList(3, 6)))),
                400,
                409);
        // A group whose first match started cannot be taken back by the helper.
        var group = groupsOn(1).getFirst();
        String match = JsonPath.read(call("arbitro1", get(board(1))), "$.recommendedMatchId");
        act("arbitro1", match, "{\"type\":\"START\"");
        expectIn("undo a started group", status("ayudante1", delete(events("/groups/" + group))), 409);
        // Nonsense on the scoreboard.
        var bad = new java.util.LinkedHashMap<String, String>();
        bad.put("a point for nobody", "{\"type\":\"POINT\",\"points\":1,\"reason\":\"Quitar el pañuelo\"");
        bad.put("an invented action", "{\"type\":\"POINT\",\"side\":\"RED\",\"points\":1,\"reason\":\"Morder\"");
        bad.put(
                "the wrong value",
                "{\"type\":\"POINT\",\"side\":\"RED\",\"points\":5,\"reason\":\"Quitar el pañuelo\"");
        bad.put("a warning without why", "{\"type\":\"WARNING\",\"side\":\"RED\"");
        bad.put("a decision before the end", "{\"type\":\"MAT_MANAGER_DECISION\",\"side\":\"RED\"");
        bad.put("reopen a running match", "{\"type\":\"REOPEN\",\"reason\":\"Error del encargado\"");
        bad.put("a huge clock jump", "{\"type\":\"CLOCK_ADJUST\",\"deltaMs\":999999999");
        bad.put("an unknown type", "{\"type\":\"EXPLODE\"");
        for (var entry : bad.entrySet()) {
            expectIn(entry.getKey(), send("arbitro1", match, entry.getValue()), 400, 409);
        }
        // Somebody else's mat, the podium table, a helper and an outsider.
        for (var user : List.of("arbitro2", "ayudante2", "ayudante1")) {
            expectIn(user + " scoring on mat 1", send(user, match, "{\"type\":\"STOP\""), 403, 404);
        }
        accounts.helper("ajeno");
        expectIn("an outsider reading the match", status("ajeno", get("/api/v1/matches/" + match)), 403, 404);
        expectIn("an outsider reading the board", status("ajeno", get(board(1))), 403, 404);
        expectIn("nobody signed in", status(null, get("/api/v1/matches/" + match)), 401);
        // A stale device: the count of actions it knew is behind.
        scoreSomething("arbitro1", match);
        var stale = mvc.perform(authorized(
                        "arbitro1", post("/api/v1/matches/" + match + "/events").content("""
                                {"type":"POINT","side":"BLUE","points":1,"reason":"Quitar el pañuelo","knownEvents":0}""")))
                .andReturn()
                .getResponse();
        expectIn("a stale device", stale, 409);
        // The event is finished with the match running: what happens to the scoreboard.
        var finished = status("club1", post(events("/phase/finish")));
        if (finished.getStatus() == 200) {
            expectIn("scoring a finished event", send("arbitro1", match, "{\"type\":\"STOP\""), 409);
            call("club1", post(events("/phase/reopen")).content("{\"reason\":\"Corrección\"}"));
        }
    }

    // --- the day

    private void setUp(int extra) throws Exception {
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
                .setUp(new ScenarioContext(clock), extra);
        eventId = trophy.eventId();
        jdbc.sql("update modality set min_rest_seconds = 0, changeover_seconds = 0")
                .update();
        for (int mat = 1; mat <= ChristmasTrophy.MATS; mat++) {
            runners.put(mat, "arbitro" + mat);
        }
    }

    private void makeFours() throws Exception {
        for (var band : ChristmasTrophy.BANDS) {
            var sizes = new ArrayList<Integer>();
            for (int i = 0; i < band.size(); i += 4) {
                sizes.add(4);
            }
            makeGroups(band.name(), sizes, 0);
        }
    }

    /** Groups of {@code sizes} in order, on the band's mat; {@code wildcards} of them get one more as a wildcard. */
    private void makeGroups(String band, List<Integer> sizes, int wildcards) throws Exception {
        if (!started) {
            call("club1", post(events("/phase/start")));
            started = true;
        }
        var people = new ArrayList<>(trophy.people().get(band));
        java.util.Collections.shuffle(people, random);
        var mat = ChristmasTrophy.BANDS.stream()
                .filter(b -> b.name().equals(band))
                .findFirst()
                .orElseThrow()
                .mat();
        int from = 0;
        for (int i = 0; i < sizes.size(); i++) {
            var members = people.subList(from, from + sizes.get(i));
            from += sizes.get(i);
            // The wildcard is a child of an earlier group who fights again, not counting.
            var ghosts = i >= sizes.size() - wildcards ? List.of(people.getFirst()) : List.<UUID>of();
            call("ayudante1", post(events("/groups")).content("""
                    {"categoryId":"%s","groups":[{"participantIds":%s,"ghostIds":%s}],"matId":"%s"}""".formatted(
                            category(band), ids(members), ids(ghosts), matId(mat))));
        }
    }

    private void playTheDay() throws Exception {
        for (int round = 0; round < 600 && pending() > 0; round++) {
            var progress = false;
            for (int mat = 1; mat <= ChristmasTrophy.MATS; mat++) {
                progress |= playNext(mat);
            }
            if (!progress) {
                surprises.add("stuck: " + pending() + " matches left and no mat proposes one: " + leftovers());
                return;
            }
        }
        assertThat(pending()).as("matches left").isZero();
    }

    // The match the mat proposes, played to the end with whatever goes wrong; false if it proposed nothing.
    private boolean playNext(int mat) throws Exception {
        var runner = runners.get(mat);
        if (runner == null || matDisabled(mat)) {
            return false;
        }
        var boardView = call(runner, get(board(mat)));
        String match = JsonPath.read(boardView, "$.recommendedMatchId");
        if (match == null) {
            List<String> waiting = JsonPath.read(boardView, "$.matches[?(@.status != 'FINISHED')].id");
            if (!waiting.isEmpty()) {
                // A stuck match never stops the mat: the mat manager opens one by hand.
                match = waiting.get(random.nextInt(waiting.size()));
            } else {
                return false;
            }
        }
        var view = view(runner, match);
        if (!(Boolean) JsonPath.read(view, "$.running") && JsonPath.read(view, "$.endReason") == null) {
            if (random.nextInt(10) == 0) {
                var intruder = "arbitro" + (mat % ChristmasTrophy.MATS + 1);
                expectIn("another mat's manager starting it", send(intruder, match, "{\"type\":\"START\""), 403, 404);
            }
            var started = send(runner, match, "{\"type\":\"START\"");
            if (started.getStatus() != 200) {
                surprises.add("START refused on mat %d: %s".formatted(mat, started.getContentAsString()));
                return false;
            }
        }
        for (int i = 0; i < MOST_ACTIONS && ended(view(runner, match)) == null; i++) {
            chaos(runner, match);
            clock.advance(Duration.ofSeconds(1 + random.nextInt(4)));
        }
        finish(runner, match, view(runner, match));
        if (random.nextInt(12) == 0) {
            // A finished match reopened by mistake, a point to the other side, and finished again.
            act(runner, match, "{\"type\":\"REOPEN\",\"reason\":\"Error del encargado\"");
            scoreSomething(runner, match);
            finish(runner, match, view(runner, match));
        }
        expectIn(
                "scoring a finished match",
                send(runner, match, "{\"type\":\"POINT\",\"side\":\"RED\",\"points\":1"),
                400,
                409);
        return true;
    }

    // One thing a mat manager does with a running match.
    private void chaos(String runner, String match) throws Exception {
        var roll = random.nextInt(100);
        if (roll < 60) {
            scoreSomething(runner, match);
        } else if (roll < 70) {
            expectIn("undo", send(runner, match, "{\"type\":\"UNDO\""), 200, 409);
        } else if (roll < 77) {
            List<String> reasons = JsonPath.read(view(runner, match), "$.warningReasons");
            var why = reasons.isEmpty() ? "Agarre ilegal" : reasons.get(random.nextInt(reasons.size()));
            expectIn(
                    "warning",
                    send(runner, match, "{\"type\":\"WARNING\",\"side\":\"" + side() + "\",\"reason\":\"" + why + "\""),
                    200,
                    409);
        } else if (roll < 82) {
            expectIn("stop", send(runner, match, "{\"type\":\"STOP\""), 200, 409);
            expectIn(
                    "adjust",
                    send(runner, match, "{\"type\":\"CLOCK_ADJUST\",\"deltaMs\":" + (random.nextInt(20_000) - 10_000)),
                    200,
                    400,
                    409);
            expectIn("restart", send(runner, match, "{\"type\":\"START\""), 200, 409);
        } else if (roll < 84) {
            expectIn(
                    "disqualify",
                    send(
                            runner,
                            match,
                            "{\"type\":\"DISQUALIFICATION\",\"side\":\"" + side() + "\",\"reason\":\"Conducta\""),
                    200,
                    409);
        } else if (roll < 90) {
            // Two phones press at once: the second one knew one action less.
            var first = send(runner, match, point(runner, match));
            var second = mvc.perform(authorized(
                            runner,
                            post("/api/v1/matches/" + match + "/events")
                                    .content(point(runner, match).replace("\"knownEvents\"", "\"x\"")
                                            + ",\"knownEvents\":" + Math.max(0, known(match) - 1) + "}")))
                    .andReturn()
                    .getResponse();
            if (first.getStatus() == 200 && known(match) > 0) {
                expectIn("the slower phone", second, 409);
            }
        } else {
            clock.advance(Duration.ofSeconds(30));
        }
    }

    private void scoreSomething(String runner, String match) throws Exception {
        var answer = send(runner, match, point(runner, match));
        // Locked, not yet allowed or already over: the mat manager presses something else.
        expectIn("a point", answer, 200, 409);
    }

    private String point(String runner, String match) throws Exception {
        List<Map<String, Object>> actions = JsonPath.read(view(runner, match), "$.scoring.actions");
        var action = actions.get(random.nextInt(actions.size()));
        return "{\"type\":\"POINT\",\"side\":\"%s\",\"points\":%d,\"reason\":\"%s\""
                .formatted(side(), action.get("value"), action.get("label"));
    }

    // To the end: out of time, the mat manager's decision if nothing settles it, and FINISH.
    private void finish(String runner, String match, String view) throws Exception {
        if (ended(view) == null) {
            int length = JsonPath.read(view, "$.lengthSeconds");
            if (length == 0) {
                // The duel has no clock: somebody catches the kombo in the end.
                var answer = send(
                        runner,
                        match,
                        "{\"type\":\"POINT\",\"side\":\"" + side() + "\",\"points\":1,\"reason\":\"Atrapar el kombo\"");
                expect("the kombo caught", answer, 200);
            } else {
                if (!(Boolean) JsonPath.read(view, "$.running")) {
                    send(runner, match, "{\"type\":\"START\"");
                }
                clock.advance(Duration.ofSeconds(length + 1));
            }
            view = view(runner, match);
        }
        if (Boolean.TRUE.equals(JsonPath.read(view, "$.needsMatManagerDecision"))) {
            act(runner, match, "{\"type\":\"MAT_MANAGER_DECISION\",\"side\":\"" + side() + "\"");
        }
        var finished = send(runner, match, "{\"type\":\"FINISH\"");
        if (finished.getStatus() != 200) {
            surprises.add("FINISH refused: " + finished.getContentAsString() + " view " + view(runner, match));
        }
    }

    // --- what must hold at the end

    private void checkEveryGroup() throws Exception {
        for (var group :
                jdbc.sql("select id from fight_group").query(UUID.class).list()) {
            checkGroup(group);
        }
    }

    private void checkGroup(UUID group) throws Exception {
        var path = events("/groups/" + group + "/standings");
        var standings = call("club1", get(path));
        if (!(Boolean) JsonPath.read(standings, "$.complete")) {
            surprises.add("group not complete: " + standings);
            return;
        }
        if (Boolean.TRUE.equals(JsonPath.read(standings, "$.awaitsMatManager"))) {
            List<String> tied = JsonPath.read(standings, "$.rows[?(@.tied == true)].competitorId");
            java.util.Collections.shuffle(tied, random);
            var runner = runners.getOrDefault(matNumberOf(group), "club1");
            var decided = status(
                    runner,
                    put(events("/groups/" + group + "/tiebreak"))
                            .content("{\"order\":"
                                    + ids(tied.stream().map(UUID::fromString).toList()) + "}"));
            expect("tiebreak of group " + group, decided, 200);
            standings = decided.getContentAsString();
        }
        var size = rows("select count(*) from group_member where group_id = '" + group + "' and not ghost");
        List<Integer> places = JsonPath.read(standings, "$.rows[?(@.place > 0)].place");
        // The 20-12 podium: one first, one second and from the third down every child a bronze (Raul, 2026-12-09).
        var expected = new ArrayList<>(List.of(1, 2));
        while (expected.size() < size) {
            expected.add(3);
        }
        if (!places.equals(expected)) {
            surprises.add("places of a group of %d: %s → %s".formatted(size, places, standings));
        }
        var listed = new LinkedHashSet<String>(JsonPath.read(standings, "$.rows[*].competitorId"));
        List<String> ghosts = jdbc.sql("select participant_id::text from group_member where group_id = ? and ghost")
                .param(group)
                .query(String.class)
                .list();
        for (var ghost : ghosts) {
            List<Integer> ghostPlaces = JsonPath.read(standings, "$.rows[?(@.competitorId == '" + ghost + "')].place");
            if (listed.contains(ghost) && ghostPlaces.stream().anyMatch(p -> p > 0)) {
                surprises.add("a wildcard got a medal: " + standings);
            }
        }
    }

    private void checkEachGroupPlayedItsTestsInOrder() {
        var disorder = jdbc.sql("""
                        select g.number from fight_group g
                        join fight_match a on a.group_id = g.id join fight_match b on b.group_id = g.id
                        join event_category_modality pa on pa.category_id = g.category_id and pa.modality_id = a.modality_id
                        join event_category_modality pb on pb.category_id = g.category_id and pb.modality_id = b.modality_id
                        where pa.position < pb.position
                          and a.started_at > b.started_at""").query(Integer.class).list();
        if (!disorder.isEmpty()) {
            surprises.add("groups that played a later test before an earlier one: " + new LinkedHashSet<>(disorder));
        }
    }

    private void checkTheDownloads() throws Exception {
        for (var download : List.of(
                "/export/full",
                "/export/matches.csv",
                "/export/timeline.csv",
                "/export/standings.csv",
                "/export/participants.csv",
                "/podiums",
                "/group-results",
                "/export/package")) {
            callQuietly("download " + download, "club1", get(events(download)));
        }
        String podiums = call("ayudante2", get(events("/podiums")));
        assertThat(podiums).isNotBlank();
        expectIn("podium table reading participants", status("ayudante2", get(events("/participants"))), 403);
    }

    // --- plumbing

    private String board(int mat) {
        return "/api/v1/mats/" + matId(mat) + "/board";
    }

    private List<UUID> groupsOn(int mat) {
        return jdbc.sql(
                        "select g.id from fight_group g join mat m on m.id = g.mat_id where m.number = ? and m.event_id = ? order by g.number")
                .params(mat, eventId)
                .query(UUID.class)
                .list();
    }

    private int matNumberOf(UUID group) {
        return jdbc.sql("select m.number from fight_group g join mat m on m.id = g.mat_id where g.id = ?")
                .param(group)
                .query(Integer.class)
                .single();
    }

    private boolean matDisabled(int mat) {
        return rows("select count(*) from mat where disabled_at is not null and number = " + mat + " and event_id = '"
                        + eventId + "'")
                > 0;
    }

    private String leftovers() {
        return jdbc.sql("select t.number || ':' || m.status || ':' || coalesce(mo.name, '') from fight_match m"
                        + " left join mat t on t.id = m.mat_id left join modality mo on mo.id = m.modality_id"
                        + " where m.status <> 'FINISHED'")
                .query(String.class)
                .list()
                .toString();
    }

    private UUID category(String band) {
        return trophy.categories().get(band);
    }

    private String groupBody(String band, List<UUID> people) {
        return """
                {"categoryId":"%s","groups":[{"participantIds":%s}],"matId":"%s"}""".formatted(category(band), ids(people), matId(1));
    }

    private static String ids(List<UUID> ids) {
        return ids.stream().map(id -> "\"" + id + "\"").collect(Collectors.joining(",", "[", "]"));
    }

    private String side() {
        return random.nextBoolean() ? "RED" : "BLUE";
    }

    private Object ended(String view) {
        return JsonPath.read(view, "$.endReason");
    }

    private int pending() {
        return rows("select count(*) from fight_match where status <> 'FINISHED'");
    }

    private int rows(String sql) {
        return jdbc.sql(sql).query(Integer.class).single();
    }

    private int known(String match) {
        return rows("select count(*) from match_event where match_id = '" + match + "' and not automatic");
    }

    private UUID matId(int number) {
        return trophy.mats().get(number);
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
        return status(
                user,
                post("/api/v1/matches/" + match + "/events").content(body + ",\"knownEvents\":" + known(match) + "}"));
    }

    private void expect(String what, MockHttpServletResponse response, int expected) throws Exception {
        expectIn(what, response, expected);
    }

    private void expectIn(String what, MockHttpServletResponse response, int... allowed) throws Exception {
        for (var status : allowed) {
            if (response.getStatus() == status) {
                return;
            }
        }
        surprises.add("%s → %d %s".formatted(what, response.getStatus(), response.getContentAsString()));
    }

    private void callQuietly(String what, String user, MockHttpServletRequestBuilder request) {
        try {
            expectIn(what, status(user, request), 200, 201, 204);
        } catch (Exception e) {
            surprises.add(what + " → " + e);
        }
    }

    private String call(String user, MockHttpServletRequestBuilder request) throws Exception {
        var response = status(user, request);
        assertThat(response.getStatus())
                .as(user + " " + request + " " + response.getContentAsString())
                .isBetween(200, 204);
        return response.getContentAsString();
    }

    // Never a 5xx, whoever calls with whatever.
    private MockHttpServletResponse status(String user, MockHttpServletRequestBuilder request) throws Exception {
        var response = mvc.perform(
                        user == null ? request.contentType(MediaType.APPLICATION_JSON) : authorized(user, request))
                .andReturn()
                .getResponse();
        response.setCharacterEncoding(StandardCharsets.UTF_8.name());
        if (response.getStatus() >= 500) {
            surprises.add("5xx: " + response.getStatus() + " " + response.getContentAsString());
        }
        return response;
    }

    private MockHttpServletRequestBuilder authorized(String user, MockHttpServletRequestBuilder request) {
        // Phones renew their sessions as the clock runs; the QR one has no password to sign in again.
        var stale = clock.instant()
                .isAfter(signedIn.getOrDefault(user, java.time.Instant.MIN).plusSeconds(300));
        if (!user.equals("qr") && stale) {
            tokens.put(user, auth.login(user, user, "127.0.0.1").accessToken());
            signedIn.put(user, clock.instant());
        }
        var token = tokens.get(user);
        return request.header(HttpHeaders.AUTHORIZATION, "Bearer " + token).contentType(MediaType.APPLICATION_JSON);
    }
}
