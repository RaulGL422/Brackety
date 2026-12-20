package dev.rgal.brackety.event;

import dev.rgal.brackety.event.Modality.FormatRules;
import dev.rgal.brackety.event.dto.EventSettingsResponse.TestResponse;
import dev.rgal.brackety.event.dto.TestsRequest;
import dev.rgal.brackety.event.sport.SportCatalog;
import java.util.HashSet;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Objects;
import java.util.UUID;
import java.util.stream.Collectors;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/**
 * The club sets the event's tests (Trofeo de Navidad, docs/producto/competicion-2026-12-20.md): modalities after the
 * event's own rules, each with its name, length, limit and scoring. A new one goes last; categories choose their order.
 */
@Service
public class EventTestService {

    private final EventService events;
    private final EventRepository eventRepository;
    private final EventCategoryRepository categories;
    private final EventAccess access;
    private final EventOptionsService options;
    private final SportCatalog sports;

    EventTestService(
            EventService events,
            EventRepository eventRepository,
            EventCategoryRepository categories,
            EventAccess access,
            EventOptionsService options,
            SportCatalog sports) {
        this.sports = sports;
        this.options = options;
        this.events = events;
        this.eventRepository = eventRepository;
        this.categories = categories;
        this.access = access;
    }

    @Transactional
    public List<TestResponse> update(UUID eventId, UUID accountId, TestsRequest request) {
        access.require(eventId, accountId, EventRole.CLUB);
        // Same lock as categories and groups: no group is made on a test being removed.
        var event = events.lock(eventId);
        var requested = request.tests();
        checkNames(requested);
        checkSports(event, accountId, requested);
        requested.stream()
                .map(TestsRequest.Test::tieRules)
                .filter(Objects::nonNull)
                .map(PodiumRules::problem)
                .filter(Objects::nonNull)
                .findFirst()
                .ifPresent(problem -> {
                    throw EventException.invalid("PODIUM_INVALID", problem);
                });
        var current = event.tests().stream().collect(Collectors.toMap(Modality::getId, m -> m));
        var kept = requested.stream()
                .map(TestsRequest.Test::id)
                .filter(Objects::nonNull)
                .toList();
        if (!current.keySet().containsAll(kept) || new HashSet<>(kept).size() != kept.size()) {
            throw EventException.invalid("Unknown test.");
        }
        var eventCategories = categories.findByEventIdOrderByMinAge(eventId);
        var used =
                eventCategories.stream().flatMap(c -> c.getTestIds().stream()).collect(Collectors.toSet());
        var removedIds =
                current.keySet().stream().filter(id -> !kept.contains(id)).collect(Collectors.toSet());
        // A test goes with its variants.
        var removed = event.modalities().stream()
                .filter(m -> removedIds.contains(m.getId()) || removedIds.contains(m.getVariantOf()))
                .toList();
        if (removed.stream().anyMatch(m -> used.contains(m.getId()))) {
            throw EventException.conflict("TEST_IN_USE", "A test some category fights cannot be removed.");
        }
        event.modalities().removeAll(removed);
        // Gone before a new test takes its place: Hibernate would insert first.
        eventRepository.flush();
        if (!requested.isEmpty()) {
            options.set(eventId, options.of(event).withMultipleTests());
        }
        var bases = requested.stream().map(t -> saveTest(event, current, t)).toList();
        // Variants point at their test, and categories at both: each pass needs the ids of the one before.
        eventRepository.flush();
        var plays = new TestPlays(
                event,
                eventCategories,
                new HashSet<>(categories.findInUse(eventId)),
                eventRepository::hasStartedMatchesOf);
        plays.variants(requested, bases);
        eventRepository.flush();
        plays.plays(requested, bases);
        eventRepository.flush();
        plays.removeStale();
        updateOptions(event, plays, request.wildcards());
        eventRepository.flush();
        return event.modalities().stream().skip(1).map(TestResponse::of).toList();
    }

    /** A new test goes last; one kept changes in place, its rules only while none of its matches has started. */
    private Modality saveTest(Event event, Map<UUID, Modality> current, TestsRequest.Test t) {
        var individual = new FormatRules(t.matchSeconds(), t.pointsLimit());
        if (t.id() == null) {
            var test = Modality.addTest(event, t.name().strip(), individual, t.scoring(), t.minRestSeconds());
            test.setWarningReasons(t.warningReasons(), Boolean.TRUE.equals(t.includeGeneralReasons()));
            test.setSportCode(blankToNull(t.sportCode()));
            test.setTieRules(t.tieRules());
            return test;
        }
        var test = current.get(t.id());
        var sameRules = individual.equals(test.individual()) && t.scoring().equals(test.scoring());
        // Its matches already played keep the rules they were scored by.
        if (!sameRules && eventRepository.hasStartedMatchesOf(test.getId())) {
            throw EventException.conflict(
                    "TEST_RULES_LOCKED", "A test with matches already started only changes its name.");
        }
        if (!Objects.equals(blankToNull(t.sportCode()), test.getSportCode())
                && eventRepository.hasStartedMatchesOf(test.getId())) {
            throw EventException.conflict("TEST_SPORT_LOCKED", "A test with matches already started keeps its sport.");
        }
        test.updateTest(t.name().strip(), individual, t.scoring(), t.minRestSeconds());
        // Only names: changing them never touches a score.
        test.setWarningReasons(t.warningReasons(), Boolean.TRUE.equals(t.includeGeneralReasons()));
        test.setSportCode(blankToNull(t.sportCode()));
        test.setTieRules(t.tieRules());
        return test;
    }

    private static String blankToNull(String s) {
        return s == null || s.isBlank() ? null : s.strip();
    }

    /** A test of its own sport needs the option on and a sport the club may use. */
    private void checkSports(Event event, UUID accountId, List<TestsRequest.Test> requested) {
        var several = options.of(event).severalSports();
        for (var t : requested) {
            var code = blankToNull(t.sportCode());
            if (code == null) {
                continue;
            }
            if (!several) {
                throw EventException.conflict("SPORTS_MODE_OFF", "The event has a single sport.");
            }
            sports.playable(code, accountId);
        }
    }

    // Teams, shared mats and wildcards show where the tests use them.
    // What the tests use turns on by itself: no separate option to remember (docs/producto/asistente-eventos.md).
    private void updateOptions(Event event, TestPlays plays, Boolean wildcards) {
        var eventOptions = options.of(event);
        if (plays.anyTeams()) {
            eventOptions = eventOptions.withTeamCategories();
        }
        if (plays.anyShared()) {
            eventOptions = eventOptions.withSharedMats();
        }
        if (wildcards != null) {
            eventOptions = eventOptions.withWildcards(wildcards);
        }
        options.set(event.getId(), eventOptions);
    }

    private static void checkNames(List<TestsRequest.Test> tests) {
        var names = tests.stream()
                .map(t -> t.name().strip().toLowerCase(Locale.ROOT))
                .collect(Collectors.toSet());
        if (names.size() != tests.size()) {
            throw EventException.invalid("TEST_NAME_REPEATED", "Two tests have the same name.");
        }
    }
}
