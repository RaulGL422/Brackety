package dev.rgal.brackety.devdata.scenarios;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;

import com.jayway.jsonpath.JsonPath;
import dev.rgal.brackety.auth.AuthIntegrationTest;
import dev.rgal.brackety.auth.AuthService;
import dev.rgal.brackety.auth.account.VerifiedAccounts;
import dev.rgal.brackety.devdata.Scenario;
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
import dev.rgal.brackety.eventpackage.EventPackageService;
import dev.rgal.brackety.grouping.GroupService;
import dev.rgal.brackety.grouping.MatchRepository;
import dev.rgal.brackety.league.NewEventService;
import dev.rgal.brackety.participant.ParticipantRepository;
import dev.rgal.brackety.scoreboard.ScoreboardService;
import java.nio.charset.StandardCharsets;
import java.sql.Timestamp;
import java.time.LocalDate;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.stream.Collectors;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpHeaders;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.transaction.support.TransactionOperations;
import tools.jackson.databind.json.JsonMapper;

/**
 * The two Trofeo scenarios loaded as the loader does (one transaction), checked through what the club sees: the
 * matches of each mat, the group standings with the tie for the mat manager, the review and who is left without a group.
 */
class ChristmasTrophyScenariosTest extends AuthIntegrationTest {

    @Autowired
    MockMvc mvc;

    @Autowired
    AuthService auth;

    @Autowired
    TransactionOperations transactions;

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
    GroupService groups;

    @Autowired
    ScoreboardService scoreboard;

    @Autowired
    MatchRepository matches;

    @Autowired
    EventAccess access;

    @Autowired
    EventOptionsService options;

    @Autowired
    RulebookService rulebooks;

    @Autowired
    EventPackageService packages;

    @Autowired
    JsonMapper json;

    @Test
    void halfwayEveryMatShowsADifferentMomentOfTheDay() throws Exception {
        load(new ChristmasTrophyScenario(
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
                groups,
                scoreboard,
                matches,
                jdbc,
                access,
                options,
                rulebooks));

        assertThat(statuses(1)).containsEntry("FINISHED", 21).containsEntry("IN_PROGRESS", 1);
        assertThat(statuses(2)).containsOnlyKeys("FINISHED").containsEntry("FINISHED", 24);
        assertThat(jdbc.sql("select count(*) from fight_match m join mat t on t.id = m.mat_id"
                                + " where t.number = 3 and m.review_reason is not null")
                        .query(Integer.class)
                        .single())
                .isOne();
        assertThat(jdbc.sql("select count(*) from fight_match where winner_side is not null and end_reason = ?")
                        .param("MAT_MANAGER")
                        .query(Integer.class)
                        .single())
                .isOne();
        assertThat(count("match_event where type = 'WARNING'")).isOne();
        assertThat(count("fight_match where disqualified_side is not null")).isOne();
        // Mat 2: the cycle ties three for first, left to the mat manager; the other group has one winner.
        var tied = standings(groupOn(2, 1));
        assertThat((Boolean) JsonPath.read(tied, "$.awaitsMatManager")).isTrue();
        assertThat(JsonPath.<List<Integer>>read(tied, "$.rows[?(@.tied == true)].place"))
                .containsExactly(1, 1, 1);
        var ordered = standings(groupOn(2, 2));
        assertThat((Boolean) JsonPath.read(ordered, "$.complete")).isTrue();
        assertThat((Boolean) JsonPath.read(ordered, "$.awaitsMatManager")).isFalse();
        assertThat(JsonPath.<List<Integer>>read(ordered, "$.rows[*].place")).containsExactly(1, 2, 3, 3);
        assertThat(withoutGroup()).containsExactly(8, 4, 4);
        // The medal table (ayudante2): the two finished groups of mat 2, and the mats to look at (Raul,
        // 2026-12-14) but not the participants.
        assertThat(JsonPath.<List<Object>>read(as("ayudante2", "/podiums", 200), "$[*].groupId"))
                .hasSize(2);
        as("ayudante2", "/mat-groups", 200);
        as("ayudante2", "/participants", 403);
        assertThat(count("fight_group where created_at >= (select started_at from event)"))
                .isEqualTo(count("fight_group"));
        assertThat(jdbc.sql("select started_at from event")
                        .query(Timestamp.class)
                        .single())
                .isBefore(Timestamp.from(clock.instant()));
    }

    @Test
    void justStartedEveryBandHasItsGroupsAndNothingPlayed() throws Exception {
        load(new ChristmasTrophyGroupsScenario(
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
                groups,
                scoreboard,
                matches,
                jdbc,
                access,
                options,
                rulebooks));

        assertThat(count("fight_group")).isEqualTo(5);
        assertThat(count("fight_match where status <> 'PENDING'")).isZero();
        // Groups of 4: 6 pairs per test; 3, 2 and 1 tests.
        assertThat(count("fight_match")).isEqualTo(2 * 6 * 3 + 2 * 6 * 2 + 6);
        assertThat(withoutGroup()).containsExactly(8, 4, 4);
        var standings = standings(groupOn(1, 1));
        assertThat((Boolean) JsonPath.read(standings, "$.complete")).isFalse();
        assertThat(JsonPath.<List<Integer>>read(standings, "$.rows[*].wins")).containsOnly(0);
        // Each test warns for its own forbidden acts, then those of every test (rulebook, point 4).
        assertThat(warningReasons("El duelo (kombo)"))
                .startsWith("Agacharse por completo", "Pasar la línea del kombo con el tronco o la cabeza")
                .endsWith(ChristmasTrophy.ALWAYS_FORBIDDEN.toArray(String[]::new))
                .hasSize(7);
        assertThat(warningReasons("Proyección y suelo"))
                .startsWith("Súplex", "Agarre de cabeza")
                .doesNotContain("Agacharse por completo");
    }

    @Test
    void itsPackageGivesAnotherClubTheTrophyWithItsRulebooksAndNobodyInIt() throws Exception {
        load(new ChristmasTrophyGroupsScenario(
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
                groups,
                scoreboard,
                matches,
                jdbc,
                access,
                options,
                rulebooks));
        var trophy = jdbc.sql("select id, owner_account_id from event")
                .query((rs, i) -> Map.entry(rs.getObject(1, UUID.class), rs.getObject(2, UUID.class)))
                .single();
        assertThat(rulebooks.findTests(trophy.getKey())).hasSize(ChristmasTrophy.RULEBOOKS.size());
        var file = json.writeValueAsBytes(packages.export(trophy.getKey(), trophy.getValue()));
        var club = accounts.club("otro-club@example.test", null, null);

        var summary = packages.importTemplate(file, null, null, null, true);
        assertThat(summary.eventId()).isNull();
        assertThat(summary.categories()).hasSize(ChristmasTrophy.BANDS.size());
        assertThat(summary.testRulebooks()).isEqualTo(ChristmasTrophy.TESTS.size());
        assertThat(summary.participants()).isPositive();
        assertThat(summary.rulebook()).isFalse();

        var imported = packages.importTemplate(file, club, "XV Trofeo de Navidad", LocalDate.of(2027, 12, 18), false)
                .eventId();

        assertThat(rulebooks.findTests(imported))
                .extracting(r -> r.getFileName())
                .containsExactlyInAnyOrderElementsOf(ChristmasTrophy.RULEBOOKS.values());
        assertThat(events.get(imported).tests()).hasSize(ChristmasTrophy.TESTS.size());
        assertThat(jdbc.sql("select count(*) from participant where event_id = ?")
                        .param(imported)
                        .query(Integer.class)
                        .single())
                .isZero();
    }

    // As the mat manager's scoreboard lists them, in a match of {@code test}.
    private List<String> warningReasons(String test) throws Exception {
        var match = jdbc.sql("select m.id, t.number from fight_match m join modality o on o.id = m.modality_id"
                        + " join mat t on t.id = m.mat_id where o.name = ? limit 1")
                .param(test)
                .query((rs, i) -> Map.entry(rs.getObject(1, UUID.class), rs.getInt(2)))
                .single();
        var token = auth.login("arbitro" + match.getValue(), "arbitro" + match.getValue(), "127.0.0.1")
                .accessToken();
        var response = mvc.perform(
                        get("/api/v1/matches/" + match.getKey()).header(HttpHeaders.AUTHORIZATION, "Bearer " + token))
                .andReturn()
                .getResponse();
        response.setCharacterEncoding(StandardCharsets.UTF_8.name());
        assertThat(response.getStatus()).as(response.getContentAsString()).isEqualTo(200);
        return JsonPath.read(response.getContentAsString(), "$.warningReasons");
    }

    private void load(Scenario scenario) {
        transactions.executeWithoutResult(status -> scenario.seed(new ScenarioContext(clock)));
    }

    private Map<String, Integer> statuses(int mat) {
        return jdbc
                .sql("select m.status, count(*) from fight_match m join mat t on t.id = m.mat_id"
                        + " where t.number = ? and m.status <> 'PENDING' group by m.status")
                .param(mat)
                .query((rs, i) -> Map.entry(rs.getString(1), rs.getInt(2)))
                .list()
                .stream()
                .collect(Collectors.toMap(Map.Entry::getKey, Map.Entry::getValue));
    }

    private UUID groupOn(int mat, int nth) {
        return jdbc.sql("select g.id from fight_group g join mat t on t.id = g.mat_id where t.number = ?"
                        + " order by g.number offset ? limit 1")
                .params(mat, nth - 1)
                .query(UUID.class)
                .single();
    }

    // Per band, youngest first.
    private List<Integer> withoutGroup() {
        return jdbc.sql("select count(*) from participant p join event_category c on c.id = p.category_id"
                        + " where not exists (select 1 from group_member m where m.participant_id = p.id)"
                        + " group by c.min_age order by c.min_age")
                .query(Integer.class)
                .list();
    }

    private String as(String username, String path, int expected) throws Exception {
        var eventId = jdbc.sql("select id from event").query(UUID.class).single();
        var token = auth.login(username, username, "127.0.0.1").accessToken();
        var response = mvc.perform(
                        get("/api/v1/events/" + eventId + path).header(HttpHeaders.AUTHORIZATION, "Bearer " + token))
                .andReturn()
                .getResponse();
        response.setCharacterEncoding(StandardCharsets.UTF_8.name());
        assertThat(response.getStatus()).as(response.getContentAsString()).isEqualTo(expected);
        return response.getContentAsString();
    }

    private String standings(UUID groupId) throws Exception {
        var eventId = jdbc.sql("select id from event").query(UUID.class).single();
        var token = auth.login("club1", "club1", "127.0.0.1").accessToken();
        var response = mvc.perform(get("/api/v1/events/" + eventId + "/groups/" + groupId + "/standings")
                        .header(HttpHeaders.AUTHORIZATION, "Bearer " + token))
                .andReturn()
                .getResponse();
        response.setCharacterEncoding(StandardCharsets.UTF_8.name());
        assertThat(response.getStatus()).as(response.getContentAsString()).isEqualTo(200);
        return response.getContentAsString();
    }
}
