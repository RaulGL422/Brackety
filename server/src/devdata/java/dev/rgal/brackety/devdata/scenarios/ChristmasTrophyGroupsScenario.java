package dev.rgal.brackety.devdata.scenarios;

import static dev.rgal.brackety.devdata.scenarios.ChristmasTrophy.BANDS;

import dev.rgal.brackety.auth.account.VerifiedAccounts;
import dev.rgal.brackety.devdata.DevScenario;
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
import dev.rgal.brackety.grouping.GroupService;
import dev.rgal.brackety.grouping.MatchRepository;
import dev.rgal.brackety.league.NewEventService;
import dev.rgal.brackety.participant.ParticipantRepository;
import dev.rgal.brackety.scoreboard.ScoreboardService;
import java.time.Duration;
import org.springframework.jdbc.core.simple.JdbcClient;

/**
 * The Trofeo de Navidad just started: every band has its groups on its mat and nothing played yet, with children left
 * to make more. To play the matches and see the group standings fill in from zero.
 */
@DevScenario
class ChristmasTrophyGroupsScenario implements Scenario {

    /** Groups of 4 per band: 4-7, 8-10 and 11-13. */
    private static final int[] GROUPS = {2, 2, 1};

    private final ChristmasTrophy trophy;
    private final EventService events;
    private final GroupService groups;
    private final ScoreboardService scoreboard;
    private final MatchRepository matches;
    private final JdbcClient jdbc;

    ChristmasTrophyGroupsScenario(
            VerifiedAccounts accounts,
            NewEventService newEvents,
            EventService events,
            EventRepository eventRepository,
            EventStaffRepository staff,
            MatRepository mats,
            EventCategoryRepository categories,
            OrganizationRepository clubs,
            EventOrganizationRepository eventClubs,
            ParticipantRepository participants,
            GroupService groups,
            ScoreboardService scoreboard,
            MatchRepository matches,
            JdbcClient jdbc,
            EventAccess access,
            EventOptionsService options,
            RulebookService rulebooks) {
        this.trophy = new ChristmasTrophy(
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
                rulebooks);
        this.events = events;
        this.groups = groups;
        this.scoreboard = scoreboard;
        this.matches = matches;
        this.jdbc = jdbc;
    }

    @Override
    public String name() {
        return "trofeo-navidad-grupos";
    }

    @Override
    public String description() {
        return "XIV Trofeo de Navidad today, just started: " + ChristmasTrophy.accounts()
                + "; every band with its groups and no match played; children without a group in every band";
    }

    @Override
    public void seed(ScenarioContext ctx) {
        var set = trophy.setUp(ctx, ChristmasTrophyScenario.EXTRA);
        var day = new TrophyDay(set, events, groups, scoreboard, matches, jdbc);
        var now = ctx.now().toInstant();
        day.start(now.minus(Duration.ofMinutes(10)));
        for (int b = 0; b < BANDS.size(); b++) {
            var band = BANDS.get(b);
            var people = set.people().get(band.name());
            for (int g = 0; g < GROUPS[b]; g++) {
                day.group(band, people.subList(g * 4, g * 4 + 4), now.minus(Duration.ofMinutes(5)));
            }
        }
    }
}
