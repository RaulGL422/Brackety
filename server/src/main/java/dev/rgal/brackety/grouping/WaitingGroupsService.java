package dev.rgal.brackety.grouping;

import dev.rgal.brackety.event.EventAccess;
import dev.rgal.brackety.event.EventCategory;
import dev.rgal.brackety.event.EventCategoryRepository;
import dev.rgal.brackety.event.EventException;
import dev.rgal.brackety.event.EventPermission;
import dev.rgal.brackety.event.EventPhase;
import dev.rgal.brackety.event.EventService;
import dev.rgal.brackety.event.StaffNames;
import dev.rgal.brackety.grouping.dto.MatGroups.Member;
import dev.rgal.brackety.grouping.dto.SendGroupsRequest;
import dev.rgal.brackety.grouping.dto.SentGroup;
import dev.rgal.brackety.grouping.dto.WaitingGroup;
import java.util.Comparator;
import java.util.HashSet;
import java.util.List;
import java.util.UUID;
import java.util.function.Function;
import java.util.stream.Collectors;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/** The groups made that wait to be sent to a mat, one by one or all at once (TR-2). */
@Service
class WaitingGroupsService {

    private static final Logger log = LoggerFactory.getLogger(WaitingGroupsService.class);

    /** Whoever makes groups or runs the mats from the panel. */
    private static final EventPermission[] SEND = {EventPermission.GROUPS, EventPermission.CONTROL};

    private final FightGroupRepository groups;
    private final GroupMemberRepository members;
    private final EventCategoryRepository categories;
    private final CompetitorDirectory directory;
    private final StaffNames staffNames;
    private final GroupDispatch dispatch;
    private final EventService events;
    private final EventPhase phase;
    private final EventAccess access;

    WaitingGroupsService(
            FightGroupRepository groups,
            GroupMemberRepository members,
            EventCategoryRepository categories,
            CompetitorDirectory directory,
            StaffNames staffNames,
            GroupDispatch dispatch,
            EventService events,
            EventPhase phase,
            EventAccess access) {
        this.groups = groups;
        this.members = members;
        this.categories = categories;
        this.directory = directory;
        this.staffNames = staffNames;
        this.dispatch = dispatch;
        this.events = events;
        this.phase = phase;
        this.access = access;
    }

    @Transactional(readOnly = true)
    List<WaitingGroup> list(UUID eventId, UUID accountId) {
        access.require(eventId, accountId, SEND);
        var waiting = groups.findByEventIdAndWaitingTrueOrderByNumber(eventId);
        if (waiting.isEmpty()) {
            return List.of();
        }
        var event = events.get(eventId);
        var byId = categories.findByEventIdOrderByMinAge(eventId).stream()
                .collect(Collectors.toMap(EventCategory::getId, Function.identity()));
        var competitors = directory.of(eventId);
        var labels = staffNames.labels(eventId);
        var membersByGroup =
                members
                        .findByGroupIdInOrderByPosition(
                                waiting.stream().map(FightGroup::getId).toList())
                        .stream()
                        .collect(Collectors.groupingBy(GroupMember::getGroupId));
        return waiting.stream()
                .map(g -> {
                    var category = byId.get(g.getCategoryId());
                    return new WaitingGroup(
                            g.getId(),
                            g.getNumber(),
                            category.getName(),
                            membersByGroup.getOrDefault(g.getId(), List.of()).stream()
                                    .map(m -> new Member(competitors.name(m.getCompetitorId()), m.isGhost()))
                                    .toList(),
                            dispatch.sharesMats(event, category),
                            labels.get(g.getCreatedBy()));
                })
                .toList();
    }

    /**
     * In number order, so each mat plays them as they were made. All or none: if someone else sent or undid one
     * meanwhile, whoever sends looks at the list again.
     */
    @Transactional
    List<SentGroup> send(UUID eventId, UUID accountId, SendGroupsRequest request) {
        access.require(eventId, accountId, SEND);
        phase.requireInProgress(eventId);
        var event = events.lock(eventId);
        var ids = new HashSet<>(request.groupIds());
        var chosen = groups.findAllById(ids).stream()
                .filter(g -> g.getEventId().equals(eventId))
                .sorted(Comparator.comparingInt(FightGroup::getNumber))
                .toList();
        if (chosen.size() != ids.size()) {
            throw EventException.notFound();
        }
        if (!chosen.stream().allMatch(FightGroup::isWaiting)) {
            throw EventException.conflict("GROUP_ALREADY_SENT", "One of the groups is already on a mat.");
        }
        return chosen.stream()
                .map(group -> {
                    var category = categories.findById(group.getCategoryId()).orElseThrow();
                    var mat = dispatch.sharesMats(event, category) ? null : dispatch.matFor(event, request.matId());
                    dispatch.send(group, category, mat);
                    var number = mat == null ? null : mat.getNumber();
                    log.info("Group {} sent to mat {} by {}", group.getId(), number, accountId);
                    return new SentGroup(group.getId(), group.getNumber(), number);
                })
                .toList();
    }
}
