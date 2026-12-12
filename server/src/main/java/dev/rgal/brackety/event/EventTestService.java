package dev.rgal.brackety.event;

import dev.rgal.brackety.event.Modality.FormatRules;
import dev.rgal.brackety.event.dto.EventSettingsResponse.TestResponse;
import dev.rgal.brackety.event.dto.TestsRequest;
import java.util.HashSet;
import java.util.List;
import java.util.Locale;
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
class EventTestService {

    private final EventService events;
    private final EventRepository eventRepository;
    private final EventCategoryRepository categories;
    private final EventAccess access;
    private final EventOptionsService options;

    EventTestService(
            EventService events,
            EventRepository eventRepository,
            EventCategoryRepository categories,
            EventAccess access,
            EventOptionsService options) {
        this.options = options;
        this.events = events;
        this.eventRepository = eventRepository;
        this.categories = categories;
        this.access = access;
    }

    @Transactional
    List<TestResponse> update(UUID eventId, UUID accountId, TestsRequest request) {
        access.require(eventId, accountId, EventRole.CLUB);
        // Same lock as categories and groups: no group is made on a test being removed.
        var event = events.lock(eventId);
        var requested = request.tests();
        checkNames(requested);
        var current = event.tests().stream().collect(Collectors.toMap(Modality::getId, m -> m));
        var kept = requested.stream()
                .map(TestsRequest.Test::id)
                .filter(Objects::nonNull)
                .toList();
        if (!current.keySet().containsAll(kept) || new HashSet<>(kept).size() != kept.size()) {
            throw EventException.invalid("Unknown test.");
        }
        var used = categories.findByEventIdOrderByMinAge(eventId).stream()
                .flatMap(c -> c.getTestIds().stream())
                .collect(Collectors.toSet());
        var removed =
                current.values().stream().filter(m -> !kept.contains(m.getId())).toList();
        if (removed.stream().anyMatch(m -> used.contains(m.getId()))) {
            throw EventException.conflict("TEST_IN_USE", "A test some category fights cannot be removed.");
        }
        event.modalities().removeAll(removed);
        if (!requested.isEmpty()) {
            options.set(eventId, options.of(event).withMultipleTests());
        }
        for (var t : requested) {
            var individual = new FormatRules(t.matchSeconds(), t.pointsLimit());
            if (t.id() == null) {
                Modality.addTest(event, t.name().strip(), individual, t.scoring(), t.minRestSeconds())
                        .setWarningReasons(t.warningReasons());
                continue;
            }
            var test = current.get(t.id());
            var sameRules = individual.equals(test.individual()) && t.scoring().equals(test.scoring());
            // Its matches already played keep the rules they were scored by.
            if (!sameRules && eventRepository.hasStartedMatchesOf(test.getId())) {
                throw EventException.conflict(
                        "TEST_RULES_LOCKED", "A test with matches already started only changes its name.");
            }
            test.updateTest(t.name().strip(), individual, t.scoring(), t.minRestSeconds());
            // Only names: changing them never touches a score.
            test.setWarningReasons(t.warningReasons());
        }
        eventRepository.flush();
        return event.tests().stream().map(TestResponse::of).toList();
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
