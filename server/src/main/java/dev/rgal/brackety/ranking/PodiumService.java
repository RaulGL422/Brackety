package dev.rgal.brackety.ranking;

import dev.rgal.brackety.event.EventAccess;
import dev.rgal.brackety.event.EventCategory;
import dev.rgal.brackety.event.EventCategoryRepository;
import dev.rgal.brackety.event.EventOrganizationRepository;
import dev.rgal.brackety.event.EventPermission;
import dev.rgal.brackety.event.EventService;
import dev.rgal.brackety.event.Mat;
import dev.rgal.brackety.event.MatRepository;
import dev.rgal.brackety.grouping.CompetitorDirectory;
import dev.rgal.brackety.grouping.Competitors;
import dev.rgal.brackety.participant.ParticipantService;
import dev.rgal.brackety.ranking.GroupStandingsService.FinishedGroup;
import dev.rgal.brackety.ranking.dto.Podium;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.stream.Collectors;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/** The finished groups and their medals: what the helper at the medal table needs, and nothing else. */
@Service
class PodiumService {

    private final EventService events;
    private final EventAccess access;
    private final GroupStandingsService standings;
    private final CompetitorDirectory directory;
    private final EventCategoryRepository categories;
    private final MatRepository mats;
    private final EventOrganizationRepository organizations;

    PodiumService(
            EventService events,
            EventAccess access,
            GroupStandingsService standings,
            CompetitorDirectory directory,
            EventCategoryRepository categories,
            MatRepository mats,
            EventOrganizationRepository organizations) {
        this.events = events;
        this.access = access;
        this.standings = standings;
        this.directory = directory;
        this.categories = categories;
        this.mats = mats;
        this.organizations = organizations;
    }

    @Transactional(readOnly = true)
    List<Podium> podiums(UUID eventId, UUID accountId) {
        access.require(
                eventId,
                accountId,
                EventPermission.PODIUMS,
                EventPermission.VIEW,
                EventPermission.CONTROL,
                EventPermission.REVIEWS);
        var event = events.get(eventId);
        var competitors = directory.of(eventId);
        var categoryNames = categories.findByEventIdOrderByMinAge(eventId).stream()
                .collect(Collectors.toMap(EventCategory::getId, EventCategory::getName));
        var matNumbers =
                mats.findByEventIdOrderByNumber(eventId).stream().collect(Collectors.toMap(Mat::getId, Mat::getNumber));
        var clubs = ParticipantService.organizationNames(organizations, eventId);
        return standings.finished(event).stream()
                .map(f -> podium(f, competitors, categoryNames, matNumbers, clubs))
                .toList();
    }

    private static Podium podium(
            FinishedGroup finished,
            Competitors competitors,
            Map<UUID, String> categoryNames,
            Map<UUID, Integer> matNumbers,
            Map<UUID, String> clubs) {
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
                finished.standings().awaitsReferee(),
                places);
    }
}
