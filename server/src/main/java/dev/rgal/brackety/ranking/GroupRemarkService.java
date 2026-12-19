package dev.rgal.brackety.ranking;

import dev.rgal.brackety.event.EventException;
import dev.rgal.brackety.event.EventService;
import dev.rgal.brackety.event.StaffNames;
import dev.rgal.brackety.grouping.GroupMember;
import dev.rgal.brackety.grouping.GroupMemberRepository;
import dev.rgal.brackety.grouping.Match;
import dev.rgal.brackety.grouping.MatchRepository;
import dev.rgal.brackety.ranking.GroupRemarks.Kind;
import dev.rgal.brackety.ranking.GroupRemarks.Stored;
import dev.rgal.brackety.ranking.dto.GroupRemark;
import dev.rgal.brackety.scoreboard.MatchEventType;
import dev.rgal.brackety.scoreboard.MatchSnapshots;
import dev.rgal.brackety.scoreboard.Side;
import java.time.Clock;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.List;
import java.util.UUID;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/**
 * Warnings and notes on a group's competitor away from any match («Clasificación», Raul 2026-12-18): for the whole
 * group, not one test. A warning counts for «fewer warnings» and gives the rival nothing; once the medals are handed
 * out it can neither be put nor removed, a note still can. Who may decide a tie may put and remove them; who sees the
 * standings sees them.
 */
@Service
class GroupRemarkService {

    private final EventService events;
    private final GroupMemberRepository members;
    private final GroupManagers managers;
    private final GroupRemarks remarks;
    private final StaffNames staffNames;
    private final MatchRepository matches;
    private final MatchSnapshots snapshots;
    private final Clock clock;

    GroupRemarkService(
            EventService events,
            GroupMemberRepository members,
            GroupManagers managers,
            GroupRemarks remarks,
            StaffNames staffNames,
            MatchRepository matches,
            MatchSnapshots snapshots,
            Clock clock) {
        this.events = events;
        this.members = members;
        this.managers = managers;
        this.remarks = remarks;
        this.staffNames = staffNames;
        this.matches = matches;
        this.snapshots = snapshots;
        this.clock = clock;
    }

    @Transactional(readOnly = true)
    GroupRemark.All list(UUID eventId, UUID groupId, UUID accountId) {
        // Why each warning was given is for the club and the group's mat manager (Raul, 2026-12-18: minors).
        managers.require(eventId, managers.group(eventId, groupId), accountId);
        return views(eventId, groupId);
    }

    /** {@code id}: chosen by the app, so sending it again after a lost answer adds nothing. */
    @Transactional
    GroupRemark.All add(
            UUID eventId, UUID groupId, UUID accountId, UUID id, UUID competitorId, Kind kind, String text) {
        var group = managers.group(eventId, groupId);
        managers.require(eventId, group, accountId);
        if (kind == Kind.WARNING) {
            group.requireNotDelivered();
        }
        var ranked = members.findByGroupIdInOrderByPosition(List.of(groupId)).stream()
                .filter(m -> !m.isGhost())
                .map(GroupMember::getCompetitorId)
                .anyMatch(competitorId::equals);
        if (!ranked) {
            throw EventException.invalid("NOT_IN_GROUP", "Only a ranked member of the group gets a warning or a note.");
        }
        remarks.add(new Stored(id, groupId, competitorId, kind, text.strip(), accountId, clock.instant()));
        return views(eventId, groupId);
    }

    @Transactional
    GroupRemark.All remove(UUID eventId, UUID groupId, UUID remarkId, UUID accountId) {
        var group = managers.group(eventId, groupId);
        managers.require(eventId, group, accountId);
        var remark =
                remarks.find(remarkId).filter(r -> r.groupId().equals(groupId)).orElseThrow(EventException::notFound);
        if (remark.warning()) {
            group.requireNotDelivered();
        }
        remarks.remove(remarkId, accountId, clock.instant());
        return views(eventId, groupId);
    }

    // Those away from any match, the latest first; then each match's that stand, in the order they were fought.
    private GroupRemark.All views(UUID eventId, UUID groupId) {
        var names = staffNames.shortLabels(eventId);
        var result = new ArrayList<GroupRemark>();
        for (var r : remarks.ofGroup(groupId)) {
            result.add(new GroupRemark(
                    r.id(),
                    r.competitorId(),
                    r.kind().name(),
                    r.text(),
                    names.get(r.createdBy()),
                    r.createdAt(),
                    null,
                    null,
                    null,
                    null,
                    null));
        }
        matches.findByEventId(eventId).stream()
                .filter(m -> m.getGroupId().equals(groupId) && m.getStatus() != Match.Status.PENDING)
                .sorted(Comparator.comparingInt(Match::getOrderIndex))
                .forEach(m -> {
                    var view = snapshots.of(m);
                    for (var side : Side.values()) {
                        var fighter = side == Side.RED ? m.getRedId() : m.getBlueId();
                        var rival = side == Side.RED ? view.blue() : view.red();
                        ParticipantRecordService.incidents(view.timeline(), side).stream()
                                .filter(i -> !i.kind().equals(ParticipantRecordService.OVERTIME_POINT))
                                .forEach(i -> result.add(new GroupRemark(
                                        null,
                                        fighter,
                                        i.kind().equals(MatchEventType.DISQUALIFICATION.name())
                                                ? "MATCH_DISQUALIFICATION"
                                                : "MATCH_WARNING",
                                        i.kind().equals(MatchEventType.ONE_HAND_WARNING.name()) ? null : i.reason(),
                                        i.by(),
                                        null,
                                        m.getOrderIndex() + 1,
                                        view.test(),
                                        m.getId(),
                                        rival == null ? null : rival.name(),
                                        i.clockMs())));
                    }
                });
        return new GroupRemark.All(events.get(eventId).warningReasons(), result);
    }
}
