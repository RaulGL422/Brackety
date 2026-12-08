package dev.rgal.brackety.ranking;

import dev.rgal.brackety.event.Event;
import dev.rgal.brackety.event.EventAccess;
import dev.rgal.brackety.event.EventCategoryRepository;
import dev.rgal.brackety.event.EventException;
import dev.rgal.brackety.event.EventOptionsService;
import dev.rgal.brackety.event.EventPermission;
import dev.rgal.brackety.event.EventPhase;
import dev.rgal.brackety.event.EventService;
import dev.rgal.brackety.event.MatRepository;
import dev.rgal.brackety.event.MatSync;
import dev.rgal.brackety.grouping.CompetitorDirectory;
import dev.rgal.brackety.grouping.Competitors;
import dev.rgal.brackety.grouping.FightGroup;
import dev.rgal.brackety.grouping.FightGroupRepository;
import dev.rgal.brackety.grouping.GroupMemberRepository;
import dev.rgal.brackety.grouping.Match;
import dev.rgal.brackety.grouping.MatchRepository;
import dev.rgal.brackety.grouping.RoundRobin;
import dev.rgal.brackety.ranking.GroupRanking.Tally;
import dev.rgal.brackety.ranking.dto.GroupStandings;
import dev.rgal.brackety.ranking.dto.GroupStandings.Row;
import dev.rgal.brackety.scoreboard.MatchWarnings;
import dev.rgal.brackety.scoreboard.Side;
import java.sql.Timestamp;
import java.time.Clock;
import java.time.Instant;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Objects;
import java.util.UUID;
import java.util.stream.Collectors;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/**
 * Who gets which medal in a group (Trofeo de Navidad, docs/producto/competicion-2026-12-20.md), counting every test:
 * most wins first; equal wins go through the category's podium rules, or the event's (Ajustes, «Podios y empates"):
 * criteria in order, a shared place, a tiebreak match or the referee's choice. A wildcard is not ranked, but its
 * matches count for its rivals.
 */
@Service
class GroupStandingsService {

    private final EventService events;
    private final EventAccess access;
    private final EventOptionsService options;
    private final EventCategoryRepository categories;
    private final FightGroupRepository groups;
    private final GroupMemberRepository members;
    private final MatchRepository matches;
    private final MatRepository mats;
    private final CompetitorDirectory directory;
    private final MatchWarnings warnings;
    private final EventPhase phase;
    private final MatSync matSync;
    private final JdbcClient jdbc;
    private final Clock clock;

    GroupStandingsService(
            EventService events,
            EventAccess access,
            EventOptionsService options,
            EventCategoryRepository categories,
            FightGroupRepository groups,
            GroupMemberRepository members,
            MatchRepository matches,
            MatRepository mats,
            CompetitorDirectory directory,
            MatchWarnings warnings,
            EventPhase phase,
            MatSync matSync,
            JdbcClient jdbc,
            Clock clock) {
        this.events = events;
        this.access = access;
        this.options = options;
        this.categories = categories;
        this.groups = groups;
        this.members = members;
        this.matches = matches;
        this.mats = mats;
        this.directory = directory;
        this.warnings = warnings;
        this.phase = phase;
        this.matSync = matSync;
        this.jdbc = jdbc;
        this.clock = clock;
    }

    @Transactional(readOnly = true)
    GroupStandings standings(UUID eventId, UUID groupId, UUID accountId) {
        access.require(
                eventId,
                accountId,
                EventPermission.VIEW,
                EventPermission.CONTROL,
                EventPermission.REVIEWS,
                EventPermission.GROUPS,
                EventPermission.OWN_MAT);
        return standings(events.get(eventId), group(eventId, groupId), true);
    }

    /** Every group of the event with its places so far: final once all its matches are over. */
    @Transactional(readOnly = true)
    List<GroupState> all(Event event) {
        var byGroup = matches.findByEventId(event.getId()).stream().collect(Collectors.groupingBy(Match::getGroupId));
        var competitors = directory.of(event.getId());
        var result = new ArrayList<GroupState>();
        for (var group : groups.findByEventId(event.getId())) {
            var groupMatches = byGroup.getOrDefault(group.getId(), List.of());
            var played = (int) groupMatches.stream()
                    .filter(m -> m.getStatus() == Match.Status.FINISHED)
                    .count();
            var started = groupMatches.stream().anyMatch(m -> m.getStatus() != Match.Status.PENDING);
            var finishedAt = played == groupMatches.size()
                    ? groupMatches.stream()
                            .map(Match::getFinishedAt)
                            .filter(Objects::nonNull)
                            .max(Comparator.naturalOrder())
                            .orElse(null)
                    : null;
            result.add(new GroupState(
                    group,
                    played,
                    groupMatches.size(),
                    started,
                    finishedAt,
                    standings(event, group, groupMatches, decision(group.getId()), competitors)));
        }
        return result;
    }

    /** Every group of the event whose matches are all over, with its final places, the latest finished first. */
    @Transactional(readOnly = true)
    List<GroupState> finished(Event event) {
        return all(event).stream()
                .filter(GroupState::over)
                .sorted(Comparator.comparing(
                        GroupState::finishedAt, Comparator.nullsLast(Comparator.<Instant>reverseOrder())))
                .toList();
    }

    /** {@code played} of its {@code matches}, tiebreak ones included; {@code started}: one at least begun. */
    record GroupState(
            FightGroup group, int played, int matches, boolean started, Instant finishedAt, GroupStandings standings) {

        boolean over() {
            return matches > 0 && played == matches;
        }
    }

    /**
     * The referee orders the competitors of a tie nothing else settles, once the group is over. Only the club, the
     * control panel or the referee of the group's mat.
     */
    @Transactional
    GroupStandings decide(UUID eventId, UUID groupId, UUID accountId, List<UUID> order) {
        var group = group(eventId, groupId);
        requireRefereeOf(eventId, group, accountId);
        var event = events.get(eventId);
        var undecided = standings(event, group, false);
        if (!undecided.complete()) {
            throw EventException.conflict("GROUP_NOT_OVER", "The referee breaks a tie once every match is over.");
        }
        var tied = undecided.rows().stream()
                .filter(Row::tied)
                .map(Row::competitorId)
                .toList();
        if (undecided.pendingTie() != GroupStandings.PendingTie.DECIDE
                || !new HashSet<>(tied).equals(new HashSet<>(order))
                || order.size() != tied.size()) {
            throw EventException.conflict("NOT_THE_TIE", "Order exactly the competitors tied for a medal.");
        }
        jdbc.sql("delete from group_tiebreak where group_id = ?").param(groupId).update();
        var now = Timestamp.from(clock.instant());
        for (int i = 0; i < order.size(); i++) {
            jdbc.sql("insert into group_tiebreak (group_id, competitor_id, rank, decided_by, decided_at)"
                            + " values (?, ?, ?, ?, ?)")
                    .params(groupId, order.get(i), i, accountId, now)
                    .update();
        }
        return standings(event, group, true);
    }

    /**
     * With «Combate de desempate», the tied ones of a finished group fight each other once more, on the group's mat (or
     * the free ones): those matches only order them. Who may decide a tie may add them.
     */
    @Transactional
    GroupStandings addTiebreak(UUID eventId, UUID groupId, UUID accountId) {
        phase.requireInProgress(eventId);
        var groupMatches = matches.lockByGroupId(groupId);
        var group = group(eventId, groupId);
        requireRefereeOf(eventId, group, accountId);
        var event = events.lock(eventId);
        var current = standings(event, group, true);
        if (current.pendingTie() != GroupStandings.PendingTie.MATCH) {
            throw EventException.conflict("NO_TIEBREAK_DUE", "No tie of this group waits for a tiebreak match.");
        }
        var tied =
                current.rows().stream().filter(Row::tied).map(Row::competitorId).toList();
        var category = categories.findById(group.getCategoryId()).orElseThrow();
        var test =
                category.getTestIds().isEmpty() ? null : category.getTestIds().getFirst();
        var order = groupMatches.stream().mapToInt(Match::getOrderIndex).max().orElse(-1);
        for (var pair : RoundRobin.pairs(tied.size(), false)) {
            matches.save(Match.tiebreak(
                    group, ++order, tied.get(pair.red()), tied.get(pair.blue()), category.isTeam(), test));
        }
        matSync.changed(eventId);
        return standings(event, group, true);
    }

    private void requireRefereeOf(UUID eventId, FightGroup group, UUID accountId) {
        if (access.has(eventId, accountId, EventPermission.CONTROL)) {
            return;
        }
        var ownMat = group.getMatId() != null
                && access.has(eventId, accountId, EventPermission.OWN_MAT)
                && mats.findById(group.getMatId())
                        .map(m -> accountId.equals(m.getRefereeAccountId()))
                        .orElse(false);
        if (!ownMat) {
            throw EventException.forbidden();
        }
    }

    private FightGroup group(UUID eventId, UUID groupId) {
        return groups.findById(groupId)
                .filter(g -> g.getEventId().equals(eventId))
                .orElseThrow(EventException::notFound);
    }

    private GroupStandings standings(Event event, FightGroup group, boolean withDecision) {
        var groupMatches = matches.findByEventId(event.getId()).stream()
                .filter(m -> m.getGroupId().equals(group.getId()))
                .toList();
        var decision = withDecision ? decision(group.getId()) : Map.<UUID, Integer>of();
        return standings(event, group, groupMatches, decision, directory.of(event.getId()));
    }

    private GroupStandings standings(
            Event event,
            FightGroup group,
            List<Match> groupMatches,
            Map<UUID, Integer> decision,
            Competitors competitors) {
        var groupMembers = members.findByGroupIdInOrderByPosition(List.of(group.getId()));
        var tallies = new HashMap<UUID, Tally>();
        groupMembers.stream()
                .filter(m -> !m.isGhost())
                .forEach(m -> tallies.put(m.getCompetitorId(), new Tally(m.getCompetitorId())));
        var regular = groupMatches.stream().filter(m -> !m.isTiebreak()).toList();
        var finished = regular.stream()
                .filter(m -> m.getStatus() == Match.Status.FINISHED)
                .toList();
        var counted = warnings.of(event, finished);
        for (var m : finished) {
            count(tallies.get(m.getRedId()), m, Side.RED, m.getRedScore(), m.getBlueScore(), counted.get(m.getId()));
            count(tallies.get(m.getBlueId()), m, Side.BLUE, m.getBlueScore(), m.getRedScore(), counted.get(m.getId()));
        }
        var complete = finished.size() == regular.size();
        var results = groupMatches.stream().map(GroupStandingsService::result).toList();
        var category = categories.findById(group.getCategoryId()).orElseThrow();
        var outcome = GroupRanking.rank(
                new ArrayList<>(tallies.values()), results, options.podium(event, category), decision, complete);
        var rows = outcome.rows().stream()
                .map(r -> {
                    var c = competitors.get(r.tally().id);
                    return new Row(
                            r.tally().id,
                            c == null ? null : c.name(),
                            c == null ? null : c.teamNumber(),
                            r.tally().wins,
                            r.tally().points,
                            r.tally().warnings,
                            r.position(),
                            r.medal(),
                            r.tied());
                })
                .toList();
        var pending = outcome.pending() == null
                ? null
                : GroupStandings.PendingTie.valueOf(outcome.pending().name());
        return new GroupStandings(group.getId(), group.getNumber(), complete, pending != null, pending, rows);
    }

    private static GroupRanking.Result result(Match m) {
        var winner = Side.RED.name().equals(m.getWinnerSide())
                ? m.getRedId()
                : Side.BLUE.name().equals(m.getWinnerSide()) ? m.getBlueId() : null;
        return new GroupRanking.Result(
                m.getRedId(), m.getBlueId(), winner, m.isTiebreak(), m.getStatus() == Match.Status.FINISHED);
    }

    // A wildcard is no tally: only its rival's side counts.
    private static void count(Tally tally, Match m, Side side, int score, int against, MatchWarnings.Count warned) {
        if (tally == null) {
            return;
        }
        tally.wins += side.name().equals(m.getWinnerSide()) ? 1 : 0;
        tally.points += score;
        tally.against += against;
        tally.warnings += warned.of(side);
    }

    private Map<UUID, Integer> decision(UUID groupId) {
        var ranks = new HashMap<UUID, Integer>();
        jdbc.sql("select competitor_id, rank from group_tiebreak where group_id = ?")
                .param(groupId)
                .query(rs -> {
                    ranks.put(rs.getObject("competitor_id", UUID.class), rs.getInt("rank"));
                });
        return ranks;
    }
}
