package dev.rgal.brackety.devdata.scenarios;

import static dev.rgal.brackety.devdata.scenarios.ChristmasTrophy.BANDS;
import static dev.rgal.brackety.devdata.scenarios.ChristmasTrophy.action;

import dev.rgal.brackety.auth.account.VerifiedAccounts;
import dev.rgal.brackety.devdata.DevScenario;
import dev.rgal.brackety.devdata.Scenario;
import dev.rgal.brackety.devdata.ScenarioContext;
import dev.rgal.brackety.devdata.scenarios.ChristmasTrophy.Trophy;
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
import dev.rgal.brackety.grouping.Match;
import dev.rgal.brackety.grouping.MatchRepository;
import dev.rgal.brackety.league.NewEventService;
import dev.rgal.brackety.participant.ParticipantRepository;
import dev.rgal.brackety.scoreboard.MatchEventType;
import dev.rgal.brackety.scoreboard.ScoreboardService;
import dev.rgal.brackety.scoreboard.Side;
import java.sql.Timestamp;
import java.time.Duration;
import java.time.Instant;
import java.util.List;
import java.util.Random;
import java.util.UUID;
import java.util.function.IntBinaryOperator;
import org.springframework.jdbc.core.simple.JdbcClient;

/**
 * The Trofeo de Navidad halfway through the morning, so every screen has something to show from the start: mat 1
 * (4-7) on its second test with a match in progress, a tie the mat manager decided and a warning; mat 2 (8-10) finished,
 * one group with a three-way tie for the mat manager to break and the other with a disqualification; mat 3 (11-13) with a
 * group just made and its first match in the club's review. Each band keeps children without a group, to make more by
 * hand.
 */
@DevScenario
class ChristmasTrophyScenario implements Scenario {

    /** More children per band than the groups below take, to make groups by hand. */
    static final int EXTRA = 4;

    private static final String WARNING = "Pasar la línea del kombo con el tronco o la cabeza";
    private static final String DISQUALIFIED = "Estrangulación";

    private final ChristmasTrophy trophy;
    private final EventService events;
    private final GroupService groups;
    private final ScoreboardService scoreboard;
    private final MatchRepository matches;
    private final JdbcClient jdbc;

    ChristmasTrophyScenario(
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
        return "trofeo-navidad";
    }

    @Override
    public String description() {
        return "XIV Trofeo de Navidad today, halfway: " + ChristmasTrophy.accounts()
                + "; mat 1 on its second test with a match in progress, mat 2 finished with a three-way tie for the"
                + " mat manager, mat 3 with a match in review; children without a group in every band";
    }

    @Override
    public void seed(ScenarioContext ctx) {
        var set = trophy.setUp(ctx, EXTRA);
        var day = new TrophyDay(set, events, groups, scoreboard, matches, jdbc);
        var now = ctx.now().toInstant();
        var start = now.minus(Duration.ofMinutes(95));
        day.start(start);
        youngest(day, set, start, now, new Random(2026));
        middle(day, set, start);
        oldest(day, set, now);
    }

    // Mat 1: two groups; the first test played by both, the second by one and a half, the next match running.
    private void youngest(TrophyDay day, Trophy set, Instant start, Instant now, Random random) {
        var band = BANDS.get(0);
        var made = start.plus(Duration.ofMinutes(5));
        var people = set.people().get(band.name());
        var first = day.group(band, people.subList(0, 4), made);
        var queue = day.queue(band, List.of(first, day.group(band, people.subList(4, 8), made)));
        remarks(day.matManager(band), first, people.get(1), start.plus(Duration.ofMinutes(20)));
        var at = start.plus(Duration.ofMinutes(10));
        for (int i = 0; i < 21; i++, at = at.plus(Duration.ofMinutes(2))) {
            var match = queue.get(i);
            var winner = random.nextBoolean() ? Side.RED : Side.BLUE;
            switch (day.testOf(match)) {
                case "Suelo (pañuelo)" -> {
                    day.send(band, match, MatchEventType.START, null, null, at);
                    if (i == 2) {
                        // Nobody took the handkerchief: the mat manager chose.
                        day.send(band, match, MatchEventType.MAT_MANAGER_DECISION, winner, null, at.plusSeconds(47));
                    } else {
                        day.point(
                                band,
                                match,
                                winner,
                                action("Suelo (pañuelo)", "Quitar el pañuelo"),
                                at.plusSeconds(15));
                    }
                    day.send(band, match, MatchEventType.FINISH, null, null, at.plusSeconds(50));
                }
                case "El duelo (kombo)" -> {
                    day.send(band, match, MatchEventType.START, null, null, at);
                    if (i == 13) {
                        day.send(band, match, MatchEventType.WARNING, loser(winner), WARNING, at.plusSeconds(5));
                    }
                    day.point(band, match, winner, action("El duelo (kombo)", "Atrapar el kombo"), at.plusSeconds(10));
                    day.send(band, match, MatchEventType.FINISH, null, null, at.plusSeconds(12));
                }
                default -> throw new IllegalStateException("Mat 1 plays only its first two tests here");
            }
        }
        day.send(band, queue.get(21), MatchEventType.START, null, null, now.minusSeconds(40));
    }

    // Away from any match, from «Clasificación»: a warning that counts in the tiebreak, and a note that does not.
    private void remarks(UUID by, UUID group, UUID student, Instant at) {
        var sql = "insert into group_remark (id, group_id, competitor_id, kind, text, created_by, created_at)"
                + " values (?, ?, ?, ?, ?, ?, ?)";
        jdbc.sql(sql)
                .params(UUID.randomUUID(), group, student, "WARNING", "Actitud violenta", by, Timestamp.from(at))
                .update();
        jdbc.sql(sql)
                .params(
                        UUID.randomUUID(),
                        group,
                        student,
                        "NOTE",
                        "Se va al baño",
                        by,
                        Timestamp.from(at.plusSeconds(60)))
                .update();
    }

    // Mat 2: both groups played to the end. The first, a cycle among three (each beats one and loses to another)
    // with the same points: a three-way tie only the mat manager breaks. The second, in order, one disqualified.
    private void middle(TrophyDay day, Trophy set, Instant start) {
        var band = BANDS.get(1);
        var made = start.plus(Duration.ofMinutes(5));
        var people = set.people().get(band.name());
        var tied = people.subList(0, 4);
        var ordered = people.subList(4, 8);
        var queue = day.queue(band, List.of(day.group(band, tied, made), day.group(band, ordered, made)));
        var disqualified = false;
        var at = start.plus(Duration.ofMinutes(10));
        for (var match : queue) {
            var cycle = tied.contains(match.getRedId());
            var winner = winner(match, cycle ? tied : ordered, cycle ? ChristmasTrophyScenario::cycle : Math::min);
            day.send(band, match, MatchEventType.START, null, null, at);
            if (day.testOf(match).equals("Defensa y contraataque de pie")) {
                var test = "Defensa y contraataque de pie";
                day.point(band, match, winner, action(test, "Proyección completa"), at.plusSeconds(10));
                day.point(band, match, winner, action(test, "Proyección completa"), at.plusSeconds(20));
                day.point(band, match, winner, action(test, "Proyectar"), at.plusSeconds(30));
                day.send(band, match, MatchEventType.FINISH, null, null, at.plusSeconds(35));
            } else if (!cycle && !disqualified) {
                disqualified = true;
                day.send(band, match, MatchEventType.DISQUALIFICATION, loser(winner), DISQUALIFIED, at.plusSeconds(30));
                day.send(band, match, MatchEventType.FINISH, null, null, at.plusSeconds(35));
            } else {
                day.point(
                        band, match, winner, action("Defensa y contraataque en suelo", "Montada"), at.plusSeconds(20));
                // Won on points when the 90 seconds ran out.
                day.send(band, match, MatchEventType.FINISH, null, null, at.plusSeconds(95));
            }
            at = at.plus(Duration.ofMinutes(3));
        }
    }

    // Mat 3: a group made a quarter of an hour ago; its first match started and a second device sent a point that
    // had not seen the start, so it waits for the club.
    private void oldest(TrophyDay day, Trophy set, Instant now) {
        var band = BANDS.get(2);
        var people = set.people().get(band.name());
        var group = day.group(band, people.subList(0, 4), now.minus(Duration.ofMinutes(15)));
        var first = day.matchesOf(group, band).getFirst();
        day.send(band, first, MatchEventType.START, null, null, now.minus(Duration.ofMinutes(6)));
        day.pointStale(
                band,
                first,
                Side.RED,
                action("Proyección y suelo", "Proyección completa"),
                now.minus(Duration.ofMinutes(5)));
    }

    // The side of whoever {@code beats} picks between the two, by their place in the group.
    private static Side winner(Match match, List<UUID> group, IntBinaryOperator beats) {
        var red = group.indexOf(match.getRedId());
        var blue = group.indexOf(match.getBlueId());
        return beats.applyAsInt(red, blue) == red ? Side.RED : Side.BLUE;
    }

    private static Side loser(Side winner) {
        return winner == Side.RED ? Side.BLUE : Side.RED;
    }

    // 0 beats 1, 1 beats 2, 2 beats 0, and all three beat 3.
    private static int cycle(int a, int b) {
        if (a == 3 || b == 3) {
            return Math.min(a, b);
        }
        return (b - a + 3) % 3 == 1 ? a : b;
    }
}
