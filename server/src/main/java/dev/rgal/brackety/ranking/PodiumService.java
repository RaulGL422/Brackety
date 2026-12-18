package dev.rgal.brackety.ranking;

import dev.rgal.brackety.event.Event;
import dev.rgal.brackety.event.EventAccess;
import dev.rgal.brackety.event.EventCategory;
import dev.rgal.brackety.event.EventCategoryRepository;
import dev.rgal.brackety.event.EventException;
import dev.rgal.brackety.event.EventOrganizationRepository;
import dev.rgal.brackety.event.EventPermission;
import dev.rgal.brackety.event.EventService;
import dev.rgal.brackety.event.Mat;
import dev.rgal.brackety.event.MatRepository;
import dev.rgal.brackety.event.StaffNames;
import dev.rgal.brackety.grouping.CompetitorDirectory;
import dev.rgal.brackety.grouping.Competitors;
import dev.rgal.brackety.grouping.FightGroupRepository;
import dev.rgal.brackety.participant.ParticipantService;
import dev.rgal.brackety.ranking.GroupStandingsService.GroupState;
import dev.rgal.brackety.ranking.dto.GroupResult;
import dev.rgal.brackety.ranking.dto.GroupStandings;
import dev.rgal.brackety.ranking.dto.Podium;
import java.time.Clock;
import java.util.Comparator;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.stream.Collectors;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/**
 * The finished groups and their medals: what the helper at the medal table needs, and nothing else. And every group
 * with its places so far, for the club's «Resultados».
 */
@Service
class PodiumService {

    private final EventService events;
    private final EventAccess access;
    private final GroupStandingsService standings;
    private final CompetitorDirectory directory;
    private final EventCategoryRepository categories;
    private final MatRepository mats;
    private final EventOrganizationRepository organizations;
    private final FightGroupRepository groups;
    private final StaffNames staffNames;
    private final Clock clock;

    PodiumService(
            EventService events,
            EventAccess access,
            GroupStandingsService standings,
            CompetitorDirectory directory,
            EventCategoryRepository categories,
            MatRepository mats,
            EventOrganizationRepository organizations,
            FightGroupRepository groups,
            StaffNames staffNames,
            Clock clock) {
        this.events = events;
        this.access = access;
        this.standings = standings;
        this.directory = directory;
        this.categories = categories;
        this.mats = mats;
        this.organizations = organizations;
        this.groups = groups;
        this.staffNames = staffNames;
        this.clock = clock;
    }

    @Transactional(readOnly = true)
    List<Podium> podiums(UUID eventId, UUID accountId) {
        var event = readable(eventId, accountId);
        var competitors = directory.of(eventId);
        var categoryNames = categories.findByEventIdOrderByMinAge(eventId).stream()
                .collect(Collectors.toMap(EventCategory::getId, EventCategory::getName));
        var matNumbers = matNumbers(eventId);
        var clubs = ParticipantService.organizationNames(organizations, eventId);
        var who = staffNames.shortLabels(eventId);
        return standings.finished(event).stream()
                .map(f -> podium(f, competitors, categoryNames, matNumbers, clubs, who))
                .toList();
    }

    /**
     * Medals of a finished group handed out, or undone. Anyone who sees the podiums may; a tie still waiting for
     * the mat manager may not be marked.
     */
    @Transactional
    void deliver(UUID eventId, UUID groupId, UUID accountId, boolean delivered) {
        var event = readable(eventId, accountId);
        var group = groups.findById(groupId)
                .filter(g -> g.getEventId().equals(eventId))
                .orElseThrow(EventException::notFound);
        if (!delivered) {
            group.undeliver();
            return;
        }
        var finished = standings.finished(event).stream()
                .filter(f -> f.group().getId().equals(groupId))
                .findFirst()
                .orElseThrow(() -> EventException.conflict("GROUP_NOT_OVER", "The group is not over."));
        if (finished.standings().awaitsMatManager()) {
            throw EventException.conflict("PODIUM_AWAITS_MAT_MANAGER", "A tie waits for the mat manager.");
        }
        group.deliver(accountId, clock.instant());
    }

    /** Every group, by category (youngest first) and number. */
    @Transactional(readOnly = true)
    List<GroupResult> results(UUID eventId, UUID accountId) {
        var event = readable(eventId, accountId);
        var competitors = directory.of(eventId);
        var ordered = categories.findByEventIdOrderByMinAge(eventId);
        var matNumbers = matNumbers(eventId);
        var clubs = ParticipantService.organizationNames(organizations, eventId);
        var categoryOrder = new HashMap<UUID, Integer>();
        for (int i = 0; i < ordered.size(); i++) {
            categoryOrder.put(ordered.get(i).getId(), i);
        }
        var names = ordered.stream().collect(Collectors.toMap(EventCategory::getId, EventCategory::getName));
        return standings.all(event).stream()
                .sorted(Comparator.comparing((GroupState g) ->
                                categoryOrder.getOrDefault(g.group().getCategoryId(), 0))
                        .thenComparing(g -> g.group().getNumber()))
                .map(g -> result(g, competitors, names, matNumbers, clubs))
                .toList();
    }

    private Event readable(UUID eventId, UUID accountId) {
        access.require(
                eventId,
                accountId,
                EventPermission.PODIUMS,
                EventPermission.VIEW,
                EventPermission.CONTROL,
                EventPermission.REVIEWS);
        return events.get(eventId);
    }

    private Map<UUID, Integer> matNumbers(UUID eventId) {
        return mats.findByEventIdOrderByNumber(eventId).stream().collect(Collectors.toMap(Mat::getId, Mat::getNumber));
    }

    private static GroupResult result(
            GroupState state,
            Competitors competitors,
            Map<UUID, String> categoryNames,
            Map<UUID, Integer> matNumbers,
            Map<UUID, String> clubs) {
        var group = state.group();
        GroupStandings table = state.standings();
        var rows = table.rows().stream()
                .map(row -> {
                    var c = competitors.get(row.competitorId());
                    var members = c != null && c.isTeam() ? c.memberNames() : List.<String>of();
                    var club = c == null || c.organizationId() == null ? null : clubs.get(c.organizationId());
                    return new GroupResult.Row(
                            row.competitorId(),
                            row.name(),
                            row.teamNumber(),
                            members,
                            club,
                            row.wins(),
                            row.points(),
                            row.warnings(),
                            row.position(),
                            row.place(),
                            row.tied());
                })
                .toList();
        return new GroupResult(
                group.getId(),
                group.getCategoryId(),
                categoryNames.get(group.getCategoryId()),
                group.getNumber(),
                group.getMatId() == null ? null : matNumbers.get(group.getMatId()),
                state.over() ? "DONE" : state.started() ? "LIVE" : "TODO",
                state.played(),
                state.matches(),
                state.finishedAt(),
                table.pendingTie(),
                rows);
    }

    private static Podium podium(
            GroupState finished,
            Competitors competitors,
            Map<UUID, String> categoryNames,
            Map<UUID, Integer> matNumbers,
            Map<UUID, String> clubs,
            Map<UUID, String> who) {
        var group = finished.group();
        // Only who gets a medal goes to the medal table.
        var places = finished.standings().rows().stream()
                .filter(row -> row.place() > 0)
                .map(row -> {
                    var c = competitors.get(row.competitorId());
                    var members = c != null && c.isTeam() ? c.memberNames() : List.<String>of();
                    var club = c == null || c.organizationId() == null ? null : clubs.get(c.organizationId());
                    return new Podium.Place(row.place(), row.name(), row.teamNumber(), members, club, row.tied());
                })
                .toList();
        return new Podium(
                group.getId(),
                group.getNumber(),
                categoryNames.get(group.getCategoryId()),
                group.getMatId() == null ? null : matNumbers.get(group.getMatId()),
                finished.finishedAt(),
                finished.standings().awaitsMatManager(),
                places,
                group.getDeliveredAt(),
                group.getDeliveredBy() == null ? null : who.get(group.getDeliveredBy()));
    }
}
