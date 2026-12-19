package dev.rgal.brackety.event;

import dev.rgal.brackety.event.CategoryDivision.Measure;
import dev.rgal.brackety.event.EventCategory.Format;
import dev.rgal.brackety.event.dto.CategoriesRequest;
import dev.rgal.brackety.event.dto.CategoryRequest;
import dev.rgal.brackety.event.dto.EventSettingsResponse.CategoryResponse;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Objects;
import java.util.Set;
import java.util.UUID;
import java.util.function.Function;
import java.util.stream.Collectors;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/** The club sets the event's categories: age bands and whether they compete individually or as teams. */
@Service
public class EventCategoryService {

    private final EventCategoryRepository categories;
    private final EventService events;
    private final EventAccess access;
    private final EventOptionsService options;

    EventCategoryService(
            EventCategoryRepository categories, EventService events, EventAccess access, EventOptionsService options) {
        this.options = options;
        this.categories = categories;
        this.events = events;
        this.access = access;
    }

    @Transactional
    public List<CategoryResponse> update(UUID eventId, UUID accountId, CategoriesRequest request) {
        access.require(eventId, accountId, EventRole.CLUB);
        // Same lock as group and team creation, so none is made for a category being changed.
        events.lock(eventId);
        var current = categories.findByEventIdOrderByMinAge(eventId).stream()
                .collect(Collectors.toMap(EventCategory::getId, Function.identity()));
        var inUse = new HashSet<>(categories.findInUse(eventId));
        var requested = withoutReplacedAllAges(request.categories(), current, inUse);
        requested.forEach(EventCategoryService::check);
        checkNoOverlap(requested);
        var event = events.get(eventId);
        var tests = List.copyOf(Modality.names(event).keySet());
        requested.forEach(c -> checkTests(c, tests));
        if (requested.stream().anyMatch(c -> c.format() == Format.TEAM)) {
            options.set(eventId, options.of(event).withTeamCategories());
        }

        askForWhatDivisionsNeed(event, requested);

        var kept = requested.stream()
                .map(CategoryRequest::id)
                .filter(Objects::nonNull)
                .toList();
        if (!current.keySet().containsAll(kept) || new HashSet<>(kept).size() != kept.size()) {
            throw EventException.invalid("Unknown category.");
        }
        var removed = current.keySet().stream().filter(id -> !kept.contains(id)).toList();
        if (removed.stream().anyMatch(inUse::contains)) {
            throw EventException.conflict("CATEGORY_IN_USE", "A category with groups or teams cannot be removed.");
        }
        categories.deleteAllById(removed);
        for (var c : requested) {
            var teamSize = c.format() == Format.TEAM ? c.teamSize() : null;
            if (c.id() == null) {
                var created = new EventCategory(eventId, c.name().strip(), c.minAge(), c.maxAge(), teamSize);
                created.setMatchSeconds(c.matchSeconds());
                created.setTestIds(c.testIds() == null ? List.of() : c.testIds());
                created.setGroups(EventCategory.NEW_MIN_GROUP_SIZE, EventCategory.NEW_MAX_GROUP_SIZE, false);
                setGroups(created, c);
                setMatsAndPodium(created, c);
                categories.save(created);
                continue;
            }
            updateExisting(current.get(c.id()), c, teamSize, inUse.contains(c.id()));
        }
        return categories.findByEventIdOrderByMinAge(eventId).stream()
                .map(CategoryResponse::of)
                .toList();
    }

    // «Peso y estatura» are not set apart: a division by them makes the event ask for them.
    private static void askForWhatDivisionsNeed(Event event, List<CategoryRequest> requested) {
        var divided = requested.stream()
                .flatMap(c -> divisionsOf(c).stream())
                .map(CategoryDivision::measure)
                .toList();
        var weight = divided.contains(Measure.WEIGHT) && event.weightRequirement() == MeasureRequirement.OFF;
        var height = divided.contains(Measure.HEIGHT) && event.heightRequirement() == MeasureRequirement.OFF;
        event.setMeasureRequirements(
                weight ? MeasureRequirement.REQUIRED : event.getOwnWeightRequirement(),
                height ? MeasureRequirement.REQUIRED : event.getOwnHeightRequirement());
    }

    /**
     * The club's first own category replaces «Todas las edades» (docs/producto/montar-evento.md) while that one has no
     * groups and is sent as it was: it covers every age, so both could not be kept anyway.
     */
    private static List<CategoryRequest> withoutReplacedAllAges(
            List<CategoryRequest> requested, Map<UUID, EventCategory> current, Set<UUID> inUse) {
        var allAges = current.values().stream()
                .filter(c -> c.isAllAges() && !inUse.contains(c.getId()))
                .findFirst();
        if (allAges.isEmpty() || requested.stream().noneMatch(c -> c.id() == null)) {
            return requested;
        }
        var id = allAges.get().getId();
        var kept = requested.stream()
                .filter(c -> !(id.equals(c.id()) && unchanged(allAges.get(), c)))
                .toList();
        return kept.isEmpty() ? requested : kept;
    }

    private static boolean unchanged(EventCategory category, CategoryRequest c) {
        return category.getName().equals(c.name().strip())
                && category.getMinAge() == c.minAge()
                && category.getMaxAge() == c.maxAge()
                && c.format() == Format.INDIVIDUAL;
    }

    private static void check(CategoryRequest c) {
        if (c.minAge() > c.maxAge()) {
            throw EventException.invalid("CATEGORY_AGES_INVERTED", "The minimum age is above the maximum.");
        }
        if (c.format() == Format.TEAM && c.teamSize() == null) {
            throw EventException.invalid("A team category needs a team size.");
        }
        if (divisionsOf(c).stream().anyMatch(CategoryDivision::empty)) {
            throw EventException.invalid("CATEGORY_DIVISION_EMPTY", "A division has no limit or no one fits it.");
        }
        if (c.podium() != null && c.podium().problem() != null) {
            throw EventException.invalid("PODIUM_INVALID", c.podium().problem());
        }
    }

    private static void updateExisting(EventCategory category, CategoryRequest c, Integer teamSize, boolean inUse) {
        if (inUse && changesWhoFights(category, c, teamSize)) {
            throw EventException.conflict(
                    "CATEGORY_ONLY_NAME", "A category with groups or teams only changes its name.");
        }
        // Its groups would be scored over one or two legs at once.
        if (inUse && c.returnLeg() != null && c.returnLeg() != category.isReturnLeg()) {
            throw EventException.conflict(
                    "RETURN_LEG_IN_USE", "A category with groups keeps whether it has a return leg.");
        }
        // Its groups' matches were made for the tests it had.
        if (inUse && c.testIds() != null && !c.testIds().equals(category.getTestIds())) {
            throw EventException.conflict("TESTS_IN_USE", "A category with groups keeps its tests.");
        }
        category.update(c.name().strip(), c.minAge(), c.maxAge(), teamSize);
        category.setMatchSeconds(c.matchSeconds());
        if (c.testIds() != null) {
            category.setTestIds(c.testIds());
        }
        setGroups(category, c);
        setMatsAndPodium(category, c);
    }

    // Both only apply from now on: groups already made keep their mat, and finished ones are ranked again.
    private static void setMatsAndPodium(EventCategory category, CategoryRequest c) {
        category.setDivisions(divisionsOf(c));
        if (c.matMode() != null) {
            category.setMatMode(c.matMode());
        }
        category.setPodium(c.podium());
    }

    private static List<CategoryDivision> divisionsOf(CategoryRequest c) {
        return c.divisions() == null ? List.of() : c.divisions();
    }

    private static void checkTests(CategoryRequest c, List<UUID> eventTests) {
        var ids = c.testIds() == null ? List.<UUID>of() : c.testIds();
        if (!eventTests.containsAll(ids) || new HashSet<>(ids).size() != ids.size()) {
            throw EventException.invalid("UNKNOWN_TEST", "A category's tests must be the event's, each once.");
        }
    }

    // A new range only applies to the groups made after it: those already made keep their matches.
    private static void setGroups(EventCategory category, CategoryRequest c) {
        var min = c.minGroupSize() == null ? category.getMinGroupSize() : c.minGroupSize();
        var max = c.maxGroupSize() == null ? category.getMaxGroupSize() : c.maxGroupSize();
        if (min > max) {
            throw EventException.invalid("GROUP_SIZE_INVERTED", "The smallest group is above the largest.");
        }
        category.setGroups(min, max, c.returnLeg() == null ? category.isReturnLeg() : c.returnLeg());
    }

    // Each participant must fall in one category only: the same ages only with apart weight or height classes.
    private static void checkNoOverlap(List<CategoryRequest> requested) {
        for (int i = 0; i < requested.size(); i++) {
            for (int j = i + 1; j < requested.size(); j++) {
                var a = requested.get(i);
                var b = requested.get(j);
                if (a.minAge() <= b.maxAge()
                        && b.minAge() <= a.maxAge()
                        && !CategoryDivision.apart(divisionsOf(a), divisionsOf(b))) {
                    throw EventException.invalid("CATEGORY_AGES_OVERLAP", "Two categories share ages.");
                }
            }
        }
    }

    private static boolean changesWhoFights(EventCategory category, CategoryRequest c, Integer teamSize) {
        return category.getMinAge() != c.minAge()
                || category.getMaxAge() != c.maxAge()
                || !category.getDivisions().equals(divisionsOf(c))
                || !Objects.equals(category.getTeamSize(), teamSize);
    }
}
