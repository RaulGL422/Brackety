package dev.rgal.brackety.setup;

import dev.rgal.brackety.event.Event;
import dev.rgal.brackety.event.EventCategory.Format;
import dev.rgal.brackety.event.EventCategoryService;
import dev.rgal.brackety.event.EventException;
import dev.rgal.brackety.event.EventKind;
import dev.rgal.brackety.event.EventOptions;
import dev.rgal.brackety.event.EventOptionsService;
import dev.rgal.brackety.event.EventService;
import dev.rgal.brackety.event.PodiumRules;
import dev.rgal.brackety.event.dto.CategoriesRequest;
import dev.rgal.brackety.event.dto.CategoryRequest;
import dev.rgal.brackety.event.dto.MeasureRulesRequest;
import dev.rgal.brackety.event.sport.SportCatalog;
import dev.rgal.brackety.league.LeaguePlanner;
import dev.rgal.brackety.league.LeagueService;
import dev.rgal.brackety.league.NewEventService;
import dev.rgal.brackety.league.dto.LeagueDtos.NewEventRequest;
import dev.rgal.brackety.setup.SetupDtos.EventSetupRequest;
import dev.rgal.brackety.setup.SetupDtos.SetupResponse;
import dev.rgal.brackety.setup.SetupDtos.SetupStaff;
import dev.rgal.brackety.staff.StaffService;
import dev.rgal.brackety.staff.TemporaryAccessService;
import dev.rgal.brackety.staff.dto.TemporaryAccessResponse;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/**
 * Creates what the assistant set up, all at once (docs/producto/asistente-eventos.md): the event, its categories and
 * tests, medals, measures, the league's planned phases and its team. Each part goes through the service the settings
 * use, with the same checks; anything refused leaves nothing behind.
 */
@Service
class EventSetupService {

    private final NewEventService newEvents;
    private final EventService events;
    private final EventCategoryService categories;
    private final EventOptionsService options;
    private final TestSetup tests;
    private final LeagueService leagues;
    private final LeaguePlanner planner;
    private final StaffService staff;
    private final TemporaryAccessService accesses;
    private final EventDraftRepository drafts;

    EventSetupService(
            NewEventService newEvents,
            EventService events,
            EventCategoryService categories,
            EventOptionsService options,
            TestSetup tests,
            LeagueService leagues,
            LeaguePlanner planner,
            StaffService staff,
            TemporaryAccessService accesses,
            EventDraftRepository drafts) {
        this.newEvents = newEvents;
        this.events = events;
        this.categories = categories;
        this.options = options;
        this.tests = tests;
        this.leagues = leagues;
        this.planner = planner;
        this.staff = staff;
        this.accesses = accesses;
        this.drafts = drafts;
    }

    @Transactional
    SetupResponse create(UUID accountId, EventSetupRequest request) {
        var league = request.kind() == EventKind.LEAGUE;
        var created = newEvents.create(
                accountId,
                new NewEventRequest(
                        request.name(),
                        request.date(),
                        SportCatalog.orOther(request.discipline()),
                        request.mats(),
                        request.kind(),
                        true,
                        league && Boolean.TRUE.equals(request.globalStandings())));
        var eventId = created.eventId();
        var event = events.get(eventId);
        event.setup().setPlace(request.place());
        setPodium(event, request.podium());
        events.updateMeasures(eventId, accountId, new MeasureRulesRequest(request.weight(), request.height()));
        categories.update(eventId, accountId, categoriesOf(request));
        tests.apply(eventId, accountId, request.tests(), request.order(), request.wildcards());
        if (league && request.plannedPhases() != null) {
            planner.plan(
                    leagues.leagueOf(eventId),
                    request.plannedPhases(),
                    request.phases() == null ? List.of() : request.phases());
        }
        var made = team(eventId, accountId, request.staff() == null ? List.of() : request.staff());
        if (request.draftId() != null) {
            drafts.findByIdAndAccountId(request.draftId(), accountId).ifPresent(drafts::delete);
        }
        return new SetupResponse(eventId, made);
    }

    // The event's medals live with its options.
    private void setPodium(Event event, PodiumRules podium) {
        if (podium == null) {
            return;
        }
        if (podium.problem() != null) {
            throw EventException.invalid("PODIUM_INVALID", podium.problem());
        }
        var current = options.of(event);
        options.set(
                event.getId(),
                new EventOptions(
                        current.multipleTests(),
                        current.teamCategories(),
                        current.wildcards(),
                        current.sharedMats(),
                        podium,
                        current.severalSports()));
    }

    /** Only names and ages: how they compete is each test's (docs/producto/asistente-eventos.md). */
    private static CategoriesRequest categoriesOf(EventSetupRequest request) {
        return new CategoriesRequest(request.categories().stream()
                .map(c -> new CategoryRequest(
                        null,
                        c.name(),
                        c.minAge(),
                        c.maxAge(),
                        Format.INDIVIDUAL,
                        null,
                        null,
                        null,
                        null,
                        null,
                        null,
                        null,
                        c.podium(),
                        c.division() == null ? null : List.of(c.division())))
                .toList());
    }

    // Last: an invitation sends an email, so nothing after it may refuse the event.
    private List<TemporaryAccessResponse> team(UUID eventId, UUID accountId, List<SetupStaff> people) {
        for (var p : people) {
            if (p.byQr() && (p.name() == null || p.name().isBlank())) {
                throw EventException.invalid("STAFF_NAME_REQUIRED", "A QR access needs the person's name.");
            }
            if (!p.byQr() && (p.email() == null || p.email().isBlank())) {
                throw EventException.invalid("STAFF_EMAIL_REQUIRED", "An invitation needs an email.");
            }
        }
        var made = new ArrayList<TemporaryAccessResponse>();
        for (var p : people.stream().filter(SetupStaff::byQr).toList()) {
            made.add(accesses.create(eventId, accountId, p.name(), null, null, p.permissions()));
        }
        for (var p : people.stream().filter(p -> !p.byQr()).toList()) {
            staff.invite(eventId, accountId, p.email(), null, p.permissions(), Boolean.TRUE.equals(p.thisPhaseOnly()));
        }
        return made;
    }
}
