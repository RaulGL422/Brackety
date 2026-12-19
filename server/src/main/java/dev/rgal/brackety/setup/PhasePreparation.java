package dev.rgal.brackety.setup;

import dev.rgal.brackety.event.Event;
import dev.rgal.brackety.event.EventAccess;
import dev.rgal.brackety.event.EventCategoryRepository;
import dev.rgal.brackety.event.EventException;
import dev.rgal.brackety.event.EventKind;
import dev.rgal.brackety.event.EventRepository;
import dev.rgal.brackety.event.EventRole;
import dev.rgal.brackety.event.EventService;
import dev.rgal.brackety.event.PhaseCreated;
import dev.rgal.brackety.event.sport.SportCatalog;
import dev.rgal.brackety.league.LeaguePlanner;
import dev.rgal.brackety.league.LeagueService;
import dev.rgal.brackety.league.PhaseCarryOver;
import dev.rgal.brackety.league.dto.LeagueDtos.Carry;
import dev.rgal.brackety.league.dto.LeagueDtos.PhaseResponse;
import dev.rgal.brackety.league.dto.LeagueDtos.ReenrolRequest;
import dev.rgal.brackety.legal.LegalService;
import dev.rgal.brackety.setup.SetupDtos.PrepareRequest;
import java.time.Clock;
import java.util.Objects;
import java.util.UUID;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/**
 * «Preparar la fase» (docs/producto/asistente-eventos.md): the league's next phase from the one it is asked from,
 * with what the club brings, its own tests and the people it enters again. All at once or nothing.
 */
@Service
public class PhasePreparation {

    private final EventService eventService;
    private final EventRepository events;
    private final EventAccess access;
    private final EventCategoryRepository categories;
    private final LeagueService leagues;
    private final LeaguePlanner planner;
    private final PhaseCarryOver carryOver;
    private final TestSetup tests;
    private final SportCatalog sports;
    private final LegalService legal;
    private final EventDraftRepository drafts;
    private final ApplicationEventPublisher publisher;
    private final Clock clock;

    PhasePreparation(
            EventService eventService,
            EventRepository events,
            EventAccess access,
            EventCategoryRepository categories,
            LeagueService leagues,
            LeaguePlanner planner,
            PhaseCarryOver carryOver,
            TestSetup tests,
            SportCatalog sports,
            LegalService legal,
            EventDraftRepository drafts,
            ApplicationEventPublisher publisher,
            Clock clock) {
        this.eventService = eventService;
        this.events = events;
        this.access = access;
        this.categories = categories;
        this.leagues = leagues;
        this.planner = planner;
        this.carryOver = carryOver;
        this.tests = tests;
        this.sports = sports;
        this.legal = legal;
        this.drafts = drafts;
        this.publisher = publisher;
        this.clock = clock;
    }

    @Transactional
    public PhaseResponse prepare(UUID eventId, UUID accountId, PrepareRequest request) {
        access.require(eventId, accountId, EventRole.CLUB);
        legal.requirePrivacyContact();
        var sport = sports.playable(SportCatalog.orOther(request.discipline()), accountId);
        var source = eventService.get(eventId);
        if (source.getKind() == EventKind.COMPETITION) {
            throw EventException.conflict("COMPETITION_HAS_NO_PHASES", "A competition is a single event.");
        }
        var phases = events.findByLeagueIdOrderByPhaseNumber(source.getLeagueId());
        var number = phases.getLast().getPhaseNumber() + 1;
        var phase = events.save(source.nextPhase(
                number,
                sport,
                request.name().strip(),
                request.date(),
                Objects.requireNonNullElse(
                        request.attendancePoints(), leagues.leagueOf(eventId).getAttendancePoints()),
                clock.instant()));
        phase.setup().setPlace(request.place());
        var carry = Objects.requireNonNullElse(request.carry(), Carry.DEFAULT);
        if (!carry.measures()) {
            phase.setMeasureRequirements(null, null);
        }
        bringOver(source, phase.getId(), carry, request);
        var sourceCategories = categories.findByEventIdOrderByMinAge(source.getId());
        if (request.tests() != null && !request.tests().isEmpty()) {
            tests.apply(phase.getId(), accountId, request.tests(), request.order(), null);
        } else if (carry.tests() && carry.categories() && !source.tests().isEmpty()) {
            tests.apply(
                    phase.getId(),
                    accountId,
                    TestSetup.of(source, sourceCategories),
                    TestSetup.orderOf(source, sourceCategories),
                    null);
        }
        var league = leagues.leagueOf(phase.getId());
        if (league.getPlannedPhases() != null) {
            planner.plan(
                    league,
                    Math.max(league.getPlannedPhases(), number),
                    planner.ahead(league).stream()
                            .filter(p -> p.number() != number)
                            .toList());
        }
        var added = request.reenrol() == null || request.reenrol().isEmpty()
                ? 0
                : leagues.reenrol(
                                phase.getId(),
                                accountId,
                                new ReenrolRequest(request.reenrol(), Boolean.TRUE.equals(request.guardianConsent())))
                        .added();
        if (request.draftId() != null) {
            drafts.findByIdAndAccountId(request.draftId(), accountId).ifPresent(drafts::delete);
        }
        publisher.publishEvent(new PhaseCreated(eventId, phase.getId()));
        return PhaseResponse.of(phase, added);
    }

    // The mats' managers are checked once their team is in the new phase.
    private void bringOver(Event source, UUID phaseId, Carry carry, PrepareRequest request) {
        carryOver.copy(source, phaseId, carry, request.mats(), request.matManagers());
        events.flush();
        if (request.matManagers() != null) {
            eventService.requireEventMatManagers(phaseId, request.matManagers());
        }
    }
}
