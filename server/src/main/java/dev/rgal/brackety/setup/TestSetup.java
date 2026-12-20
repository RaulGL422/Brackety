package dev.rgal.brackety.setup;

import dev.rgal.brackety.event.Event;
import dev.rgal.brackety.event.EventCategory;
import dev.rgal.brackety.event.EventCategoryRepository;
import dev.rgal.brackety.event.EventException;
import dev.rgal.brackety.event.EventTestService;
import dev.rgal.brackety.event.Modality;
import dev.rgal.brackety.event.dto.TestsRequest;
import dev.rgal.brackety.setup.SetupDtos.SetupPlay;
import dev.rgal.brackety.setup.SetupDtos.SetupTest;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.stream.Collectors;
import org.springframework.stereotype.Component;

/**
 * Puts the assistant's tests in an event whose categories already exist: through the same service the settings use,
 * so what the assistant creates is what the settings edit (docs/producto/asistente-eventos.md).
 */
@Component
class TestSetup {

    private final EventTestService tests;
    private final EventCategoryRepository categories;

    TestSetup(EventTestService tests, EventCategoryRepository categories) {
        this.tests = tests;
        this.categories = categories;
    }

    void apply(
            UUID eventId, UUID accountId, List<SetupTest> setup, Map<String, List<String>> order, Boolean wildcards) {
        var byName = categories.findByEventIdOrderByMinAge(eventId).stream()
                .collect(Collectors.toMap(c -> c.getName().strip(), EventCategory::getId));
        var requested = setup.stream()
                .map(t -> new TestsRequest.Test(
                        null,
                        t.name(),
                        t.matchSeconds(),
                        t.pointsLimit(),
                        t.scoring(),
                        t.minRestSeconds(),
                        t.warningReasons(),
                        t.format(),
                        t.plays().stream()
                                .map(p -> new TestsRequest.Play(
                                        categoryId(byName, p.category()),
                                        p.teamSize(),
                                        p.matchSeconds(),
                                        p.pointsLimit(),
                                        p.scoring()))
                                .toList(),
                        null,
                        null,
                        t.includeGeneralReasons()))
                .toList();
        var created = tests.update(eventId, accountId, new TestsRequest(requested, wildcards));
        if (order != null) {
            var names = created.stream().collect(Collectors.toMap(t -> t.id(), t -> t.name()));
            order.forEach((category, testNames) -> reorder(categoryId(byName, category), testNames, names));
        }
    }

    /** The tests of {@code source} as the assistant would send them: each with its categories and their variants. */
    static List<SetupTest> of(Event source, List<EventCategory> sourceCategories) {
        var result = new ArrayList<SetupTest>();
        for (var test : source.tests()) {
            var plays = new ArrayList<SetupPlay>();
            for (var c : sourceCategories) {
                var playing = c.getTestIds().stream()
                        .map(id -> Modality.find(source, id).orElseThrow())
                        .filter(m ->
                                m.getId().equals(test.getId()) || test.getId().equals(m.getVariantOf()))
                        .findFirst();
                playing.ifPresent(m -> plays.add(
                        m.isVariant()
                                ? new SetupPlay(
                                        c.getName(),
                                        null,
                                        m.individual().matchSeconds(),
                                        m.individual().pointsLimit(),
                                        m.scoring())
                                : new SetupPlay(c.getName(), null, null, null, null)));
            }
            result.add(new SetupTest(
                    test.getName(),
                    test.individual().matchSeconds(),
                    test.individual().pointsLimit(),
                    test.scoring(),
                    test.getMinRestSeconds(),
                    test.getOwnWarningReasons(),
                    null,
                    plays,
                    test.isIncludeGeneralReasons()));
        }
        return result;
    }

    /** Each category's tests by name, in the order it plays them. */
    static Map<String, List<String>> orderOf(Event source, List<EventCategory> sourceCategories) {
        return sourceCategories.stream()
                .collect(Collectors.toMap(
                        EventCategory::getName,
                        c -> c.getTestIds().stream()
                                .map(id ->
                                        Modality.find(source, id).orElseThrow().getName())
                                .toList()));
    }

    private void reorder(UUID categoryId, List<String> wanted, Map<UUID, String> names) {
        var category = categories.findById(categoryId).orElseThrow();
        var ids = category.getTestIds();
        var byName = ids.stream().collect(Collectors.toMap(names::get, id -> id));
        if (wanted.size() != ids.size() || !byName.keySet().equals(new HashSet<>(wanted))) {
            throw EventException.invalid("ORDER_INVALID", "A category's order must name each of its tests once.");
        }
        category.setTestIds(wanted.stream().map(byName::get).toList());
    }

    private static UUID categoryId(Map<String, UUID> byName, String name) {
        var id = byName.get(name.strip());
        if (id == null) {
            throw EventException.invalid("UNKNOWN_CATEGORY", "A test names a category the event does not have.");
        }
        return id;
    }
}
