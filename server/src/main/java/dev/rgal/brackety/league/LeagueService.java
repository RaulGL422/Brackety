package dev.rgal.brackety.league;

import dev.rgal.brackety.common.Names;
import dev.rgal.brackety.event.Event;
import dev.rgal.brackety.event.EventAccess;
import dev.rgal.brackety.event.EventBlock;
import dev.rgal.brackety.event.EventCategory;
import dev.rgal.brackety.event.EventCategoryRepository;
import dev.rgal.brackety.event.EventException;
import dev.rgal.brackety.event.EventOrganization;
import dev.rgal.brackety.event.EventOrganizationRepository;
import dev.rgal.brackety.event.EventRepository;
import dev.rgal.brackety.event.EventRole;
import dev.rgal.brackety.event.EventService;
import dev.rgal.brackety.event.sport.SportCatalog;
import dev.rgal.brackety.league.dto.LeagueDtos.Candidate;
import dev.rgal.brackety.league.dto.LeagueDtos.CategoryPodiumDto;
import dev.rgal.brackety.league.dto.LeagueDtos.DisciplineResponse;
import dev.rgal.brackety.league.dto.LeagueDtos.LeagueRequest;
import dev.rgal.brackety.league.dto.LeagueDtos.LeagueResponse;
import dev.rgal.brackety.league.dto.LeagueDtos.PhaseResponse;
import dev.rgal.brackety.league.dto.LeagueDtos.ReenrolRequest;
import dev.rgal.brackety.league.dto.LeagueDtos.ReenrolResponse;
import dev.rgal.brackety.legal.LegalService;
import dev.rgal.brackety.participant.Participant;
import dev.rgal.brackety.participant.ParticipantRepository;
import dev.rgal.brackety.participant.ParticipantService;
import java.time.Clock;
import java.util.Comparator;
import java.util.HashMap;
import java.util.HashSet;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.function.Function;
import java.util.stream.Collectors;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/**
 * A league by phases: each phase is an event with its own entries; the same person keeps one person id across
 * phases, so their points add up (docs/modulos/liga-fases.md). Only the club of a phase manages its league.
 */
@Service
public class LeagueService {

    private final LeagueRepository leagues;
    private final LeaguePlanner planner;
    private final CategoryPodiumRepository podiums;
    private final EventRepository events;
    private final EventService eventService;
    private final PhaseCarryOver carryOver;
    private final EventCategoryRepository categories;
    private final EventOrganizationRepository organizations;
    private final ParticipantRepository participants;
    private final EventAccess access;
    private final EventBlock block;
    private final SportCatalog sports;
    private final ApplicationEventPublisher publisher;
    private final LegalService legal;
    private final Clock clock;

    LeagueService(
            LeagueRepository leagues,
            LeaguePlanner planner,
            CategoryPodiumRepository podiums,
            EventRepository events,
            EventService eventService,
            PhaseCarryOver carryOver,
            EventCategoryRepository categories,
            EventOrganizationRepository organizations,
            ParticipantRepository participants,
            EventAccess access,
            EventBlock block,
            SportCatalog sports,
            ApplicationEventPublisher publisher,
            LegalService legal,
            Clock clock) {
        this.leagues = leagues;
        this.planner = planner;
        this.podiums = podiums;
        this.events = events;
        this.eventService = eventService;
        this.carryOver = carryOver;
        this.categories = categories;
        this.organizations = organizations;
        this.participants = participants;
        this.access = access;
        this.block = block;
        this.sports = sports;
        this.publisher = publisher;
        this.legal = legal;
        this.clock = clock;
    }

    @Transactional(readOnly = true)
    public LeagueResponse league(UUID eventId, UUID accountId) {
        access.require(eventId, accountId, EventRole.CLUB);
        return response(leagueOf(eventId));
    }

    @Transactional
    public LeagueResponse update(UUID eventId, UUID accountId, LeagueRequest request) {
        access.require(eventId, accountId, EventRole.CLUB);
        var league = leagueOf(eventId);
        var names = new HashSet<String>();
        for (var c : request.categoryPodiums()) {
            if (!names.add(c.categoryName().strip())) {
                throw EventException.invalid("PODIUM_TWICE", "A category has two podiums.");
            }
        }
        league.update(
                request.name().strip(),
                request.podium(),
                request.globalStandings() == null ? league.hasGlobalStandings() : request.globalStandings());
        podiums.deleteByLeague(league.getId());
        for (var c : request.categoryPodiums()) {
            podiums.save(new CategoryPodium(league.getId(), c.categoryName().strip(), c.podium()));
        }
        if (request.plannedPhases() != null) {
            planner.plan(league, request.plannedPhases(), request.plan() == null ? List.of() : request.plan());
        }
        if (request.attendancePoints() != null) {
            league.setAttendancePoints(request.attendancePoints());
            var own = request.phaseAttendance() == null ? Map.<Integer, Integer>of() : request.phaseAttendance();
            for (var phase : events.findByLeagueIdOrderByPhaseNumber(league.getId())) {
                int points = own.getOrDefault(phase.getPhaseNumber(), request.attendancePoints());
                if (points != phase.getAttendancePoints()) {
                    block.requireNotBlocked(phase);
                    events.setAttendancePoints(phase.getId(), points);
                }
            }
        }
        return response(league);
    }

    /** «Cerrar la liga»: it goes to «Finalizados»; results can still be corrected. Open again with {@code closed} false. */
    @Transactional
    public LeagueResponse close(UUID eventId, UUID accountId, boolean closed) {
        access.require(eventId, accountId, EventRole.CLUB);
        var league = leagueOf(eventId);
        league.setClosedAt(closed ? clock.instant() : null);
        return response(league);
    }

    /** People of the other phases not entered in this one, with their latest entry, by name. */
    @Transactional(readOnly = true)
    public List<Candidate> candidates(UUID eventId, UUID accountId) {
        return candidates(eventId, accountId, false);
    }

    /**
     * {@code forNext}: for the phase still to prepare from this one (docs/producto/asistente-eventos.md): everyone of
     * the league, this phase's people included.
     */
    @Transactional(readOnly = true)
    public List<Candidate> candidates(UUID eventId, UUID accountId, boolean forNext) {
        access.require(eventId, accountId, EventRole.CLUB);
        var event = eventService.get(eventId);
        var latest = latestEntries(event, forNext);
        var phaseNumbers = phaseNumbers(event.getLeagueId());
        var organizationNames = new HashMap<UUID, String>();
        var eventsById = events.findAllById(phaseNumbers.keySet()).stream()
                .collect(Collectors.toMap(Event::getId, Function.identity()));
        var categoriesByEvent = new HashMap<UUID, List<EventCategory>>();
        return latest.values().stream()
                .map(p -> {
                    var phase = eventsById.get(p.getEventId());
                    var phaseCategories =
                            categoriesByEvent.computeIfAbsent(p.getEventId(), categories::findByEventIdOrderByMinAge);
                    var organizationName = p.getOrganizationId() == null
                            ? null
                            : organizationNames.computeIfAbsent(
                                    p.getOrganizationId(),
                                    id -> organizations
                                            .findById(id)
                                            .map(EventOrganization::getName)
                                            .orElse(null));
                    return new Candidate(
                            p.getPersonId(),
                            p.getFirstName(),
                            p.getLastName(),
                            p.getBirthDate(),
                            event.ageOf(p.getBirthDate()),
                            organizationName,
                            p.categoryIn(phase, phaseCategories)
                                    .map(EventCategory::getName)
                                    .orElse(null),
                            phase.getPhaseNumber());
                })
                .sorted(Comparator.comparing(Candidate::firstName, Names.ORDER)
                        .thenComparing(Candidate::lastName, Names.ORDER))
                .toList();
    }

    /**
     * Enters people of other phases in this one with their latest data. The category follows their age here (one
     * chosen by hand is not carried over); the organization is the one with the same name in this phase, if any.
     */
    @Transactional
    public ReenrolResponse reenrol(UUID eventId, UUID accountId, ReenrolRequest request) {
        access.require(eventId, accountId, EventRole.CLUB);
        var event = eventService.get(eventId);
        var latest = latestEntries(event, false);
        // Club → its link in this phase.
        var links = organizations.findByEventIdOrderByName(eventId).stream()
                .collect(Collectors.toMap(o -> o.getOrganization().getId(), EventOrganization::getId));
        var added = 0;
        for (var personId : new HashSet<>(request.personIds())) {
            var previous = latest.get(personId);
            if (previous == null) {
                throw EventException.invalid(
                        "REENROL_INVALID", "Someone is not in another phase of the league, or already entered.");
            }
            var minor = event.ageOf(previous.getBirthDate()) < ParticipantService.ADULT_AGE;
            if (minor && !request.guardianConsent()) {
                throw EventException.invalid("GUARDIAN_CONSENT_REQUIRED", "A minor needs the guardian's consent.");
            }
            var participant = new Participant(eventId, previous.getPerson(), clock.instant());
            participant.setGuardianConsent(minor ? request.guardianConsent() : previous.hasGuardianConsent());
            if (previous.getOrganizationId() != null) {
                organizations
                        .findById(previous.getOrganizationId())
                        .map(o -> links.get(o.getOrganization().getId()))
                        .ifPresent(participant::setOrganizationId);
            }
            participants.save(participant);
            added++;
        }
        return new ReenrolResponse(added);
    }

    /** Person id → their entry in the latest other phase, for those not entered in {@code event}. */
    private Map<UUID, Participant> latestEntries(Event event, boolean everyone) {
        var phaseNumbers = phaseNumbers(event.getLeagueId());
        var here = participants.findByEventIdOrderByFirstNameAscLastNameAsc(event.getId()).stream()
                .map(Participant::getPersonId)
                .collect(Collectors.toSet());
        var others = phaseNumbers.keySet().stream()
                .filter(id -> everyone || !id.equals(event.getId()))
                .toList();
        var latest = new LinkedHashMap<UUID, Participant>();
        participants.findByEventIdIn(others).stream()
                .filter(p -> everyone || !here.contains(p.getPersonId()))
                .sorted(Comparator.comparingInt(p -> phaseNumbers.get(p.getEventId())))
                .forEach(p -> latest.put(p.getPersonId(), p));
        return latest;
    }

    private Map<UUID, Integer> phaseNumbers(UUID leagueId) {
        return events.findByLeagueIdOrderByPhaseNumber(leagueId).stream()
                .collect(Collectors.toMap(Event::getId, Event::getPhaseNumber));
    }

    public League leagueOf(UUID eventId) {
        var event = eventService.get(eventId);
        return leagues.findById(event.getLeagueId()).orElseThrow(EventException::notFound);
    }

    public LeagueResponse response(League league) {
        var phases = events.findByLeagueIdOrderByPhaseNumber(league.getId());
        var counts = participants
                .findByEventIdIn(phases.stream().map(Event::getId).toList())
                .stream()
                .collect(Collectors.groupingBy(Participant::getEventId, Collectors.counting()));
        var categoryNames = phases.stream()
                .flatMap(e -> categories.findByEventIdOrderByMinAge(e.getId()).stream())
                .sorted(Comparator.comparingInt(EventCategory::getMinAge))
                .map(EventCategory::getName)
                .distinct()
                .toList();
        return new LeagueResponse(
                league.getId(),
                league.getName(),
                league.getPodium(),
                league.hasGlobalStandings(),
                podiums.findByLeagueIdOrderByCategoryName(league.getId()).stream()
                        .map(c -> new CategoryPodiumDto(c.getCategoryName(), c.getPodium()))
                        .toList(),
                phases.stream()
                        .map(e -> PhaseResponse.of(
                                e, counts.getOrDefault(e.getId(), 0L).intValue()))
                        .toList(),
                categoryNames,
                sports.visibleTo(league.getOwnerAccountId(), null).stream()
                        .map(DisciplineResponse::of)
                        .toList(),
                league.getPlannedPhases(),
                league.getClosedAt() != null,
                planner.ahead(league),
                league.getAttendancePoints());
    }
}
