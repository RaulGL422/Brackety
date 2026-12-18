package dev.rgal.brackety.ranking;

import dev.rgal.brackety.event.Event;
import dev.rgal.brackety.event.EventAccess;
import dev.rgal.brackety.event.EventCategory;
import dev.rgal.brackety.event.EventCategoryRepository;
import dev.rgal.brackety.event.EventException;
import dev.rgal.brackety.event.EventPermission;
import dev.rgal.brackety.event.EventRepository;
import dev.rgal.brackety.event.EventRole;
import dev.rgal.brackety.event.EventService;
import dev.rgal.brackety.event.PhaseState;
import dev.rgal.brackety.event.StaffNames;
import dev.rgal.brackety.league.League;
import dev.rgal.brackety.league.LeaguePrizeDelivery;
import dev.rgal.brackety.league.LeaguePrizeDeliveryRepository;
import dev.rgal.brackety.league.LeagueRepository;
import dev.rgal.brackety.ranking.GroupStandingsService.GroupState;
import dev.rgal.brackety.ranking.dto.LeaguePrize;
import dev.rgal.brackety.ranking.dto.LeagueStandings.Row;
import java.time.Clock;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.UUID;
import java.util.function.Function;
import java.util.stream.Collectors;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/**
 * The league's prizes, per category of the final standings, and who handed them out (docs/producto/premios.md, A).
 * The club, and helpers with «Podios» in the last phase, see and mark them.
 */
@Service
class LeaguePrizeService {

    private final EventService eventService;
    private final EventRepository events;
    private final EventAccess access;
    private final LeagueRepository leagues;
    private final LeagueStandingsService standings;
    private final GroupStandingsService groups;
    private final EventCategoryRepository categories;
    private final LeaguePrizeDeliveryRepository deliveries;
    private final StaffNames staffNames;
    private final Clock clock;

    LeaguePrizeService(
            EventService eventService,
            EventRepository events,
            EventAccess access,
            LeagueRepository leagues,
            LeagueStandingsService standings,
            GroupStandingsService groups,
            EventCategoryRepository categories,
            LeaguePrizeDeliveryRepository deliveries,
            StaffNames staffNames,
            Clock clock) {
        this.eventService = eventService;
        this.events = events;
        this.access = access;
        this.leagues = leagues;
        this.standings = standings;
        this.groups = groups;
        this.categories = categories;
        this.deliveries = deliveries;
        this.staffNames = staffNames;
        this.clock = clock;
    }

    @Transactional(readOnly = true)
    List<LeaguePrize> prizes(UUID eventId, UUID accountId) {
        var event = allowed(eventId, accountId);
        var delivered = deliveries.findByLeagueId(event.getLeagueId()).stream()
                .collect(Collectors.toMap(LeaguePrizeDelivery::getCategoryName, Function.identity()));
        var who = staffNames.shortLabels(eventId);
        var podiums = podiums(event);
        var ready = readyCategories(event, podiums.keySet());
        return podiums.entrySet().stream()
                .map(e -> {
                    var d = delivered.get(e.getKey());
                    var podium = snapshot(e.getValue());
                    return new LeaguePrize(
                            e.getKey(),
                            ready.contains(e.getKey()),
                            e.getValue().stream()
                                    .map(r -> new LeaguePrize.Place(
                                            r.medal(),
                                            r.position(),
                                            r.firstName(),
                                            r.lastName(),
                                            r.organizationName(),
                                            r.total()))
                                    .toList(),
                            d == null ? null : d.getDeliveredAt(),
                            d == null || d.getDeliveredBy() == null ? null : who.get(d.getDeliveredBy()),
                            d == null || d.getPodium().equals(podium)
                                    ? null
                                    : List.of(d.getPodium().split("\n")));
                })
                .toList();
    }

    /** Idempotent, for the device without network: marking twice keeps the first time. */
    @Transactional
    void deliver(UUID eventId, String categoryName, UUID accountId, boolean delivered) {
        var event = allowed(eventId, accountId);
        var key = new LeaguePrizeDelivery.Key(event.getLeagueId(), categoryName);
        var podium = podiums(event).get(categoryName);
        // Undoing one handed out stays possible if the category has gone from the standings since.
        if (podium == null && !(!delivered && deliveries.existsById(key))) {
            throw EventException.notFound();
        }
        if (!delivered) {
            deliveries.deleteById(key);
            return;
        }
        if (!readyCategories(event, Set.of(categoryName)).contains(categoryName)) {
            throw EventException.conflict("LEAGUE_CATEGORY_NOT_OVER", "The category still fights in the last phase.");
        }
        if (!deliveries.existsById(key)) {
            deliveries.save(new LeaguePrizeDelivery(
                    event.getLeagueId(), categoryName, accountId, clock.instant(), snapshot(podium)));
        }
    }

    // The club, or «Podios» in the league's last phase.
    private Event allowed(UUID eventId, UUID accountId) {
        var roles = access.roles(eventId, accountId);
        if (roles.isEmpty()) {
            throw EventException.notFound();
        }
        var event = eventService.get(eventId);
        if (!roles.contains(EventRole.CLUB)
                && !(access.has(eventId, accountId, EventPermission.PODIUMS) && isLastPhase(event))) {
            throw EventException.forbidden();
        }
        return event;
    }

    private boolean isLastPhase(Event event) {
        var league = leagues.findById(event.getLeagueId()).orElseThrow();
        var latest = events.findByLeagueIdOrderByPhaseNumber(league.getId()).getLast();
        return latest.getId().equals(event.getId()) && isFinal(league, latest);
    }

    private static boolean isFinal(League league, Event latest) {
        return league.getPlannedPhases() == null || latest.getPhaseNumber() >= league.getPlannedPhases();
    }

    // Category → its people with a medal, in order; every category of the standings, even with none.
    private Map<String, List<Row>> podiums(Event event) {
        var result = new LinkedHashMap<String, List<Row>>();
        for (var r : standings.of(event).rows()) {
            if (r.categoryName().equals(LeagueStandingsService.NO_CATEGORY)) {
                continue;
            }
            var places = result.computeIfAbsent(r.categoryName(), k -> new ArrayList<>());
            if (r.medal() != null) {
                places.add(r);
            }
        }
        return result;
    }

    // In the last phase: every group of the category over, or the phase finished.
    private Set<String> readyCategories(Event event, Set<String> all) {
        var league = leagues.findById(event.getLeagueId()).orElseThrow();
        var last = events.findByLeagueIdOrderByPhaseNumber(league.getId()).getLast();
        if (!isFinal(league, last)) {
            return Set.of();
        }
        var names = categories.findByEventIdOrderByMinAge(last.getId()).stream()
                .collect(Collectors.toMap(EventCategory::getId, EventCategory::getName));
        if (last.phaseState() == PhaseState.FINISHED) {
            return all;
        }
        var byCategory = groups.all(last).stream()
                .collect(Collectors.groupingBy(g -> names.getOrDefault(g.group().getCategoryId(), "")));
        return byCategory.entrySet().stream()
                .filter(e -> e.getValue().stream().allMatch(GroupState::over))
                .map(Map.Entry::getKey)
                .collect(Collectors.toSet());
    }

    private static String snapshot(List<Row> podium) {
        return podium.stream()
                .map(r -> r.medal() + " " + r.firstName() + " " + r.lastName())
                .collect(Collectors.joining("\n"));
    }
}
