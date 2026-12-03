package dev.rgal.brackety.ranking;

import dev.rgal.brackety.event.Event;
import dev.rgal.brackety.event.EventAccess;
import dev.rgal.brackety.event.EventException;
import dev.rgal.brackety.event.EventPermission;
import dev.rgal.brackety.event.EventService;
import dev.rgal.brackety.event.MatRepository;
import dev.rgal.brackety.grouping.CompetitorDirectory;
import dev.rgal.brackety.grouping.Competitors;
import dev.rgal.brackety.grouping.FightGroup;
import dev.rgal.brackety.grouping.FightGroupRepository;
import dev.rgal.brackety.grouping.GroupMember;
import dev.rgal.brackety.grouping.GroupMemberRepository;
import dev.rgal.brackety.grouping.Match;
import dev.rgal.brackety.grouping.MatchRepository;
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
 * Who is first, second and third in a group (Trofeo de Navidad, docs/producto/competicion-2026-12-20.md), counting
 * every test: most wins, then most points, then fewest warnings; still tied for first or second, the referee chooses.
 * Everyone from the third place down is third. A wildcard is not ranked, but its matches count for its rivals.
 */
@Service
class GroupStandingsService {

    /** Places beyond this one are all this one: one first, one second and the rest third. */
    private static final int LAST_PLACE = 3;

    private static final Comparator<Tally> BEST_FIRST = Comparator.<Tally>comparingInt(t -> t.wins)
            .reversed()
            .thenComparing(Comparator.<Tally>comparingInt(t -> t.points).reversed())
            .thenComparingInt(t -> t.warnings);

    private static final class Tally {
        final UUID id;
        int wins;
        int points;
        int warnings;

        Tally(UUID id) {
            this.id = id;
        }

        private List<Integer> key() {
            return List.of(wins, points, warnings);
        }
    }

    private final EventService events;
    private final EventAccess access;
    private final FightGroupRepository groups;
    private final GroupMemberRepository members;
    private final MatchRepository matches;
    private final MatRepository mats;
    private final CompetitorDirectory directory;
    private final MatchWarnings warnings;
    private final JdbcClient jdbc;
    private final Clock clock;

    GroupStandingsService(
            EventService events,
            EventAccess access,
            FightGroupRepository groups,
            GroupMemberRepository members,
            MatchRepository matches,
            MatRepository mats,
            CompetitorDirectory directory,
            MatchWarnings warnings,
            JdbcClient jdbc,
            Clock clock) {
        this.events = events;
        this.access = access;
        this.groups = groups;
        this.members = members;
        this.matches = matches;
        this.mats = mats;
        this.directory = directory;
        this.warnings = warnings;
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

    /** Every group of the event whose matches are all over, with its final places, the latest finished first. */
    @Transactional(readOnly = true)
    List<FinishedGroup> finished(Event event) {
        var byGroup = matches.findByEventId(event.getId()).stream().collect(Collectors.groupingBy(Match::getGroupId));
        var competitors = directory.of(event.getId());
        var result = new ArrayList<FinishedGroup>();
        for (var group : groups.findByEventId(event.getId())) {
            var groupMatches = byGroup.getOrDefault(group.getId(), List.of());
            var over = !groupMatches.isEmpty()
                    && groupMatches.stream().allMatch(m -> m.getStatus() == Match.Status.FINISHED);
            if (over) {
                var finishedAt = groupMatches.stream()
                        .map(Match::getFinishedAt)
                        .filter(Objects::nonNull)
                        .max(Comparator.naturalOrder())
                        .orElse(null);
                result.add(new FinishedGroup(
                        group,
                        finishedAt,
                        standings(event, group, groupMatches, decision(group.getId()), competitors)));
            }
        }
        result.sort(Comparator.comparing(
                FinishedGroup::finishedAt, Comparator.nullsLast(Comparator.<Instant>reverseOrder())));
        return result;
    }

    record FinishedGroup(FightGroup group, Instant finishedAt, GroupStandings standings) {}

    /**
     * The referee orders the competitors of a tie for first or second that nothing else settles, once the group is
     * over. Only the club, the control panel or the referee of the group's mat.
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
        if (tied.isEmpty() || !new HashSet<>(tied).equals(new HashSet<>(order)) || order.size() != tied.size()) {
            throw EventException.conflict("NOT_THE_TIE", "Order exactly the competitors tied for first or second.");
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
        var ghosts = groupMembers.stream()
                .filter(GroupMember::isGhost)
                .map(GroupMember::getCompetitorId)
                .toList();
        var tallies = new HashMap<UUID, Tally>();
        groupMembers.stream()
                .filter(m -> !m.isGhost())
                .forEach(m -> tallies.put(m.getCompetitorId(), new Tally(m.getCompetitorId())));
        var finished = groupMatches.stream()
                .filter(m -> m.getStatus() == Match.Status.FINISHED)
                .toList();
        var counted = warnings.of(event, finished);
        for (var m : finished) {
            count(tallies.get(m.getRedId()), m, Side.RED, m.getRedScore(), counted.get(m.getId()));
            count(tallies.get(m.getBlueId()), m, Side.BLUE, m.getBlueScore(), counted.get(m.getId()));
        }
        var complete = finished.size() == groupMatches.size();
        var rows = rank(new ArrayList<>(tallies.values()), decision, complete, competitors);
        return new GroupStandings(
                group.getId(), group.getNumber(), complete, rows.stream().anyMatch(Row::tied) && complete, rows);
    }

    // A wildcard is no tally: only its rival's side counts.
    private static void count(Tally tally, Match m, Side side, int score, MatchWarnings.Count warned) {
        if (tally == null) {
            return;
        }
        tally.wins += side.name().equals(m.getWinnerSide()) ? 1 : 0;
        tally.points += score;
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

    private List<Row> rank(
            List<Tally> tallies, Map<UUID, Integer> decision, boolean complete, Competitors competitors) {
        tallies.sort(BEST_FIRST);
        var rows = new ArrayList<Row>();
        for (int i = 0; i < tallies.size(); ) {
            var key = tallies.get(i).key();
            var block = new ArrayList<Tally>();
            while (i < tallies.size() && tallies.get(i).key().equals(key)) {
                block.add(tallies.get(i++));
            }
            var position = rows.size() + 1;
            // Only a tie for first or second matters: everyone below is third anyway.
            var matters = block.size() > 1 && position < LAST_PLACE;
            var decided = matters && decision.keySet().equals(ids(block));
            if (decided) {
                block.sort(Comparator.comparingInt(t -> decision.get(t.id)));
            }
            for (int j = 0; j < block.size(); j++) {
                var t = block.get(j);
                var place = Math.min(decided ? position + j : position, LAST_PLACE);
                var c = competitors.get(t.id);
                rows.add(new Row(
                        t.id,
                        c == null ? null : c.name(),
                        c == null ? null : c.teamNumber(),
                        t.wins,
                        t.points,
                        t.warnings,
                        place,
                        matters && !decided && complete));
            }
        }
        return rows;
    }

    private static HashSet<UUID> ids(List<Tally> block) {
        var ids = new HashSet<UUID>();
        block.stream().map(t -> t.id).filter(Objects::nonNull).forEach(ids::add);
        return ids;
    }
}
