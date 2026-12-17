package dev.rgal.brackety.devdata.scenarios;

import static org.assertj.core.api.Assertions.assertThat;

import dev.rgal.brackety.auth.AuthIntegrationTest;
import dev.rgal.brackety.demo.DemoSetup;
import dev.rgal.brackety.devdata.ScenarioContext;
import dev.rgal.brackety.event.EventCategoryRepository;
import dev.rgal.brackety.event.EventOrganizationRepository;
import dev.rgal.brackety.event.EventRepository;
import dev.rgal.brackety.event.EventService;
import dev.rgal.brackety.event.OrganizationRepository;
import dev.rgal.brackety.grouping.GroupService;
import dev.rgal.brackety.grouping.MatchRepository;
import dev.rgal.brackety.league.LeagueService;
import dev.rgal.brackety.participant.ParticipantRepository;
import dev.rgal.brackety.setup.PhasePreparation;
import java.util.UUID;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;

class YoseikanLeagueScenarioTest extends AuthIntegrationTest {

    @Autowired
    DemoSetup demo;

    @Autowired
    ParticipantRepository participants;

    @Autowired
    EventOrganizationRepository organizations;

    @Autowired
    EventCategoryRepository categories;

    @Autowired
    OrganizationRepository clubs;

    @Autowired
    EventRepository events;

    @Autowired
    EventService eventService;

    @Autowired
    GroupService groups;

    @Autowired
    MatchRepository matches;

    @Autowired
    LeagueService leagues;

    @Autowired
    PhasePreparation preparation;

    @Test
    void twoPhasesPlayedTheThirdTodayAndTheFourthToPrepare() {
        new YoseikanLeagueScenario(
                        new YoseikanPhase1Scenario(demo, participants, organizations, clubs, events, categories),
                        events,
                        eventService,
                        categories,
                        participants,
                        groups,
                        matches,
                        leagues,
                        preparation,
                        jdbc)
                .seed(new ScenarioContext(clock));

        var third = jdbc.sql("select id from event where phase_number = 3")
                .query(UUID.class)
                .single();
        var club = events.findById(third).orElseThrow().getOwnerAccountId();
        var league = leagues.league(third, club);
        assertThat(league.plannedPhases()).isEqualTo(4);
        assertThat(league.phases())
                .extracting(p -> p.state().name())
                .containsExactly("FINISHED", "FINISHED", "NOT_STARTED");
        assertThat(league.phases().getLast().date())
                .isEqualTo(clock.instant().atZone(clock.getZone()).toLocalDate());
        assertThat(jdbc.sql("select count(*) from fight_match where status <> 'FINISHED'")
                        .query(Integer.class)
                        .single())
                .isZero();

        // Both played phases had matches, all finished.
        assertThat(jdbc.sql("select count(distinct event_id) from fight_match")
                        .query(Integer.class)
                        .single())
                .isEqualTo(2);
        // Someone skipped phase 2: an absence in the standings.
        assertThat(jdbc.sql("""
                        select count(*) from participant p join event e on e.id = p.event_id and e.phase_number = 1
                         where not exists (select 1 from participant q join event f on f.id = q.event_id
                                            where f.phase_number = 2 and q.person_id = p.person_id)""").query(Integer.class).single()).isPositive();
    }
}
