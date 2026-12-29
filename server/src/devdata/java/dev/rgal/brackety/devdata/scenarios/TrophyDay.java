package dev.rgal.brackety.devdata.scenarios;

import dev.rgal.brackety.devdata.scenarios.ChristmasTrophy.Band;
import dev.rgal.brackety.devdata.scenarios.ChristmasTrophy.Trophy;
import dev.rgal.brackety.event.EventService;
import dev.rgal.brackety.event.ScoringRules;
import dev.rgal.brackety.grouping.GroupService;
import dev.rgal.brackety.grouping.Match;
import dev.rgal.brackety.grouping.MatchRepository;
import dev.rgal.brackety.grouping.dto.CreateGroupsRequest;
import dev.rgal.brackety.grouping.dto.CreateGroupsRequest.GroupRequest;
import dev.rgal.brackety.scoreboard.MatchEventType;
import dev.rgal.brackety.scoreboard.ScoreboardService;
import dev.rgal.brackety.scoreboard.Side;
import dev.rgal.brackety.scoreboard.dto.MatchEventRequest;
import java.sql.Timestamp;
import java.time.Instant;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import org.springframework.jdbc.core.simple.JdbcClient;

/**
 * The Trofeo's day played back at its own hours: the event started and the groups made earlier today, and each
 * mat manager's actions sent as the Android queue sends them, with the time they happened (docs/modulos/offline.md).
 * Whatever the server refuses stops the scenario, unless it is asked to.
 */
final class TrophyDay {

    private final Trophy trophy;
    private final EventService events;
    private final GroupService groups;
    private final ScoreboardService scoreboard;
    private final MatchRepository matches;
    private final JdbcClient jdbc;
    private final Map<UUID, Integer> sent = new HashMap<>();

    TrophyDay(
            Trophy trophy,
            EventService events,
            GroupService groups,
            ScoreboardService scoreboard,
            MatchRepository matches,
            JdbcClient jdbc) {
        this.trophy = trophy;
        this.events = events;
        this.groups = groups;
        this.scoreboard = scoreboard;
        this.matches = matches;
        this.jdbc = jdbc;
    }

    void start(Instant at) {
        events.get(trophy.eventId()).startedElsewhere(at);
    }

    /** A group of {@code members} on the band's mat, made by the helper at {@code at}; its id. */
    UUID group(Band band, List<UUID> members, Instant at) {
        var request = new CreateGroupsRequest(
                trophy.categories().get(band.name()),
                List.of(new GroupRequest(members, List.of(), null, null, null)),
                trophy.mats().get(band.mat()),
                null);
        var id = groups.create(trophy.eventId(), trophy.helper(), request)
                .groupIds()
                .getFirst();
        // The helper made it earlier: plain SQL, as the group has no other reason to change its time.
        matches.flush();
        jdbc.sql("update fight_group set created_at = ? where id = ?")
                .params(Timestamp.from(at), id)
                .update();
        return id;
    }

    /** The group's matches as the mat plays them: test after test, each in its order. */
    List<Match> matchesOf(UUID groupId, Band band) {
        var testOrder = band.tests().stream().map(trophy.tests()::get).toList();
        return matches.findByEventId(trophy.eventId()).stream()
                .filter(m -> groupId.equals(m.getGroupId()))
                .sorted(Comparator.comparing((Match m) -> testOrder.indexOf(m.getModalityId()))
                        .thenComparing(Match::getOrderIndex))
                .toList();
    }

    /** What the mat plays: test after test and, within a test, group after group. */
    List<Match> queue(Band band, List<UUID> groupIds) {
        var queue = new ArrayList<Match>();
        for (var test : band.tests()) {
            for (var groupId : groupIds) {
                matchesOf(groupId, band).stream()
                        .filter(m -> trophy.tests().get(test).equals(m.getModalityId()))
                        .forEach(queue::add);
            }
        }
        return queue;
    }

    String testOf(Match match) {
        return trophy.tests().entrySet().stream()
                .filter(e -> e.getValue().equals(match.getModalityId()))
                .findFirst()
                .orElseThrow()
                .getKey();
    }

    UUID matManager(Band band) {
        return trophy.matManagers().get(band.mat());
    }

    void send(Band band, Match match, MatchEventType type, Side side, String reason, Instant at) {
        send(band, match, type, side, reason, null, at);
    }

    /** {@code action}, a scoring button of the match's test, by its label. */
    void point(Band band, Match match, Side side, ScoringRules.Action action, Instant at) {
        send(band, match, MatchEventType.POINT, side, action.label(), action.value(), at);
    }

    private void send(
            Band band, Match match, MatchEventType type, Side side, String reason, Integer points, Instant at) {
        var known = sent.getOrDefault(match.getId(), 0);
        var conflict = sendOrConflict(band, match, type, side, reason, points, at, known);
        if (conflict != null) {
            throw new IllegalStateException(type + " refused at " + at + ": " + conflict);
        }
    }

    /** As a second device that did not see the last actions: the match goes to the club's review. */
    void pointStale(Band band, Match match, Side side, ScoringRules.Action action, Instant at) {
        var conflict = sendOrConflict(band, match, MatchEventType.POINT, side, action.label(), action.value(), at, 0);
        if (conflict == null) {
            throw new IllegalStateException("A stale point was applied");
        }
    }

    private String sendOrConflict(
            Band band,
            Match match,
            MatchEventType type,
            Side side,
            String reason,
            Integer points,
            Instant at,
            int known) {
        var request = new MatchEventRequest(type, side, reason, UUID.randomUUID(), at, known, null, points);
        var recorded = scoreboard.recordImported(match.getId(), matManager(band), request);
        if (recorded.conflictCode() == null) {
            sent.merge(match.getId(), 1, Integer::sum);
        }
        return recorded.conflictCode();
    }
}
