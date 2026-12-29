package dev.rgal.brackety.devdata.scenarios;

import dev.rgal.brackety.devdata.DevScenario;
import dev.rgal.brackety.devdata.Scenario;
import dev.rgal.brackety.devdata.ScenarioContext;
import dev.rgal.brackety.event.EventCategoryRepository;
import dev.rgal.brackety.event.EventRepository;
import dev.rgal.brackety.event.EventService;
import dev.rgal.brackety.grouping.GroupService;
import dev.rgal.brackety.grouping.MatchRepository;
import dev.rgal.brackety.grouping.dto.CreateGroupsRequest;
import dev.rgal.brackety.grouping.dto.CreateGroupsRequest.GroupRequest;
import dev.rgal.brackety.league.LeagueService;
import dev.rgal.brackety.league.dto.LeagueDtos.CategoryPodiumDto;
import dev.rgal.brackety.league.dto.LeagueDtos.LeagueRequest;
import dev.rgal.brackety.league.dto.LeagueDtos.PlannedPhase;
import dev.rgal.brackety.participant.Participant;
import dev.rgal.brackety.participant.ParticipantRepository;
import dev.rgal.brackety.setup.PhasePreparation;
import dev.rgal.brackety.setup.SetupDtos.PrepareRequest;
import java.sql.Timestamp;
import java.time.Duration;
import java.time.LocalDate;
import java.time.ZoneId;
import java.util.ArrayList;
import java.util.List;
import java.util.Random;
import java.util.UUID;
import org.springframework.jdbc.core.simple.JdbcClient;

/**
 * The Liga Yoseikan in its third phase (docs/producto/premios.md, A): 4 phases planned, the first two played 8 and 4
 * weeks ago (every category in groups, every match finished), the third today with the people re-entered and the
 * fourth still to prepare. Some people skip a phase, so the standings have absences.
 */
@DevScenario
class YoseikanLeagueScenario implements Scenario {

    private static final int PLANNED = 4;
    // One in this many people skips each later phase.
    private static final int SKIPS_EVERY = 6;

    private final YoseikanPhase1Scenario phase1;
    private final EventRepository events;
    private final EventService eventService;
    private final EventCategoryRepository categories;
    private final ParticipantRepository participants;
    private final GroupService groups;
    private final MatchRepository matches;
    private final LeagueService leagues;
    private final PhasePreparation preparation;
    private final JdbcClient jdbc;

    YoseikanLeagueScenario(
            YoseikanPhase1Scenario phase1,
            EventRepository events,
            EventService eventService,
            EventCategoryRepository categories,
            ParticipantRepository participants,
            GroupService groups,
            MatchRepository matches,
            LeagueService leagues,
            PhasePreparation preparation,
            JdbcClient jdbc) {
        this.phase1 = phase1;
        this.events = events;
        this.eventService = eventService;
        this.categories = categories;
        this.participants = participants;
        this.groups = groups;
        this.matches = matches;
        this.leagues = leagues;
        this.preparation = preparation;
        this.jdbc = jdbc;
    }

    @Override
    public String name() {
        return "yoseikan-liga";
    }

    @Override
    public String description() {
        return "Liga Yoseikan of " + PLANNED + " phases: phases 1 and 2 played (8 and 4 weeks ago), phase 3 today with"
                + " the people re-entered, phase 4 to prepare; club1 (password = username)";
    }

    @Override
    public void seed(ScenarioContext ctx) {
        phase1.seed(ctx);
        var first = jdbc.sql("select id from event order by created_at limit 1")
                .query(UUID.class)
                .single();
        var club = events.findById(first).orElseThrow().getOwnerAccountId();
        var random = new Random(2027);
        moveTo(first, ctx.daysFromToday(-56));
        play(first, club, random);

        var second = prepare(first, club, 2, ctx.daysFromToday(-28), random);
        play(second, club, random);
        var third = prepare(second, club, 3, ctx.today(), random);

        var league = leagues.league(third, club);
        leagues.update(
                third,
                club,
                new LeagueRequest(
                        league.name(),
                        league.podium(),
                        List.<CategoryPodiumDto>of(),
                        league.globalStandings(),
                        PLANNED,
                        List.of(new PlannedPhase(
                                4, league.name() + " · Fase 4", ctx.daysFromToday(28), null, null, null)),
                        null,
                        null));
    }

    /** The next phase on {@code date}, with most people of {@code previous} entered again; its id. */
    private UUID prepare(UUID previous, UUID club, int number, LocalDate date, Random random) {
        var people = new ArrayList<UUID>();
        for (var p : participants.findByEventIdOrderByFirstNameAscLastNameAsc(previous)) {
            if (random.nextInt(SKIPS_EVERY) != 0) {
                people.add(p.getPersonId());
            }
        }
        var name = events.findById(previous).orElseThrow().getName().replaceAll("Fase \\d+", "Fase " + number);
        var phase = preparation.prepare(
                previous,
                club,
                new PrepareRequest(name, date, null, null, null, null, null, null, null, null, people, true, null));
        return phase.eventId();
    }

    private void moveTo(UUID eventId, LocalDate date) {
        jdbc.sql("update event set event_date = ? where id = ?")
                .params(date, eventId)
                .update();
    }

    /**
     * Every category of the phase in groups of 4 (the last one bigger when few are left) and every match finished
     * with its score, then the phase finished on its day: as if played elsewhere.
     */
    private void play(UUID eventId, UUID club, Random random) {
        var event = eventService.get(eventId);
        var day = event.getEventDate()
                .atTime(10, 0)
                .atZone(ZoneId.of("Europe/Madrid"))
                .toInstant();
        // Groups are made once the phase has started.
        jdbc.sql("update event set started_at = ? where id = ?")
                .params(Timestamp.from(day), eventId)
                .update();
        var all = categories.findByEventIdOrderByMinAge(eventId);
        for (var category : all) {
            if (category.getTeamSize() != null) {
                continue;
            }
            var members = participants.findByEventIdOrderByFirstNameAscLastNameAsc(eventId).stream()
                    .filter(p ->
                            p.categoryIn(event, all).filter(category::equals).isPresent())
                    .map(Participant::getId)
                    .toList();
            for (var chunk : chunks(members, category.getMinGroupSize(), category.getMaxGroupSize())) {
                groups.create(
                        eventId,
                        club,
                        new CreateGroupsRequest(
                                category.getId(),
                                List.of(new GroupRequest(chunk, List.of(), List.of(), List.of(), List.of())),
                                null,
                                null));
            }
        }
        matches.flush();
        for (var match : matches.findByEventId(eventId)) {
            var red = random.nextInt(9);
            var blue = random.nextInt(9);
            if (red == blue) {
                red++;
            }
            jdbc.sql("update fight_match set status = 'FINISHED', red_score = ?, blue_score = ?, winner_side = ?,"
                            + " started_at = ?, finished_at = ? where id = ?")
                    .params(
                            red,
                            blue,
                            red > blue ? "RED" : "BLUE",
                            Timestamp.from(day),
                            Timestamp.from(day.plus(Duration.ofMinutes(3))),
                            match.getId())
                    .update();
        }
        jdbc.sql("update event set finished_at = ? where id = ?")
                .params(Timestamp.from(day.plus(Duration.ofHours(5))), eventId)
                .update();
    }

    /** Groups of 4 within the category's sizes; too few for a group, none. */
    private static List<List<UUID>> chunks(List<UUID> ids, int min, int max) {
        var size = Math.max(min, Math.min(4, max));
        var out = new ArrayList<List<UUID>>();
        for (int i = 0; i + size <= ids.size(); i += size) {
            out.add(new ArrayList<>(ids.subList(i, i + size)));
        }
        var left = ids.size() % size;
        if (left > 0 && !out.isEmpty() && out.getLast().size() + left <= max) {
            out.getLast().addAll(ids.subList(ids.size() - left, ids.size()));
        } else if (left >= min) {
            out.add(ids.subList(ids.size() - left, ids.size()));
        }
        return out.stream().map(List::copyOf).toList();
    }
}
