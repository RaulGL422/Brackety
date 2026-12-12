package dev.rgal.brackety.event;

import dev.rgal.brackety.event.Modality.FormatRules;
import dev.rgal.brackety.event.dto.TestsRequest;
import dev.rgal.brackety.event.dto.TestsRequest.Play;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Objects;
import java.util.Optional;
import java.util.Set;
import java.util.UUID;
import java.util.function.Predicate;

/**
 * Who plays each test and how (docs/producto/asistente-eventos.md). The test says its categories, their format and
 * each one's variant; the format is written on the categories, which is what groups and matches read, and a variant
 * with its own length, limit or actions is a modality of its own, so a match is scored by it whole.
 */
final class TestPlays {

    private final Event event;
    private final Map<UUID, EventCategory> categories;
    private final Set<UUID> inUse;
    private final Predicate<UUID> started;
    private final List<Modality> stale = new ArrayList<>();

    TestPlays(Event event, List<EventCategory> categories, Set<UUID> inUse, Predicate<UUID> started) {
        this.event = event;
        this.categories = new HashMap<>();
        categories.forEach(c -> this.categories.put(c.getId(), c));
        this.inUse = inUse;
        this.started = started;
    }

    /** First pass, before the ids exist: the variants each test needs, and none it no longer does. */
    void variants(List<TestsRequest.Test> requested, List<Modality> bases) {
        for (int i = 0; i < requested.size(); i++) {
            var t = requested.get(i);
            var base = bases.get(i);
            if (t.format() != null) {
                base.rules(base.individual());
            }
            var wanted = new HashMap<UUID, Play>();
            if (t.plays() != null) {
                for (var p : t.plays()) {
                    if (!categories.containsKey(p.categoryId()) || wanted.put(p.categoryId(), p) != null) {
                        throw EventException.invalid(
                                "UNKNOWN_CATEGORY", "A test names a category twice or not one of the event's.");
                    }
                }
            }
            for (var variant : variantsOf(base)) {
                var play = wanted.get(variant.getCategoryId());
                var keep = t.plays() == null || (play != null && differs(base, play));
                if (!keep) {
                    if (started.test(variant.getId())) {
                        throw EventException.conflict(
                                "TEST_RULES_LOCKED", "A test with matches already started only changes its name.");
                    }
                    stale.add(variant);
                }
            }
            wanted.values().stream().filter(p -> differs(base, p)).forEach(p -> setVariant(base, p));
            variantsOf(base).forEach(v -> v.updateVariant(base, v.individual(), v.scoring()));
        }
    }

    /** Second pass, with the ids: each category's tests and format. */
    void plays(List<TestsRequest.Test> requested, List<Modality> bases) {
        var formats = new HashMap<UUID, Integer>();
        for (int i = 0; i < requested.size(); i++) {
            var t = requested.get(i);
            var base = bases.get(i);
            if (t.plays() == null) {
                continue;
            }
            var playing = new HashSet<UUID>();
            for (var p : t.plays()) {
                var category = categories.get(p.categoryId());
                playing.add(category.getId());
                play(
                        category,
                        base,
                        variantOf(base, category.getId()).map(Modality::getId).orElse(base.getId()));
                if (t.format() == null) {
                    continue;
                }
                var teamSize = p.teamSize() == null ? t.format().teamSize() : p.teamSize() == 1 ? null : p.teamSize();
                var before = formats.putIfAbsent(category.getId(), Objects.requireNonNullElse(teamSize, 0));
                if (before != null && before != Objects.requireNonNullElse(teamSize, 0)) {
                    throw EventException.conflict("FORMAT_DIFFERS", "A category plays all its tests in one format.");
                }
                format(category, t.format(), teamSize);
            }
            categories.values().stream()
                    .filter(c -> !playing.contains(c.getId()))
                    .forEach(c -> stopPlaying(c, base));
        }
    }

    boolean anyShared() {
        return categories.values().stream().anyMatch(c -> c.getMatMode() == EventCategory.MatMode.SHARED);
    }

    boolean anyTeams() {
        return categories.values().stream().anyMatch(EventCategory::isTeam);
    }

    private static boolean differs(Modality base, Play p) {
        return (p.matchSeconds() != null
                        && p.matchSeconds() != base.individual().matchSeconds())
                || (p.pointsLimit() != null
                        && p.pointsLimit() != base.individual().pointsLimit())
                || (p.scoring() != null && !p.scoring().equals(base.scoring()));
    }

    private void setVariant(Modality base, Play p) {
        var rules = new FormatRules(
                Objects.requireNonNullElse(p.matchSeconds(), base.individual().matchSeconds()),
                Objects.requireNonNullElse(p.pointsLimit(), base.individual().pointsLimit()));
        var scoring = Objects.requireNonNullElse(p.scoring(), base.scoring());
        var existing = variantOf(base, p.categoryId());
        if (existing.isEmpty()) {
            Modality.addVariant(event, base, p.categoryId(), rules, scoring);
            return;
        }
        var variant = existing.get();
        var same = rules.equals(variant.individual()) && scoring.equals(variant.scoring());
        // Its matches already played keep the rules they were scored by.
        if (!same && started.test(variant.getId())) {
            throw EventException.conflict(
                    "TEST_RULES_LOCKED", "A test with matches already started only changes its name.");
        }
        variant.updateVariant(base, rules, scoring);
    }

    /** Last pass, once no category points at them: the variants no longer needed. */
    void removeStale() {
        event.modalities().removeAll(stale);
    }

    private List<Modality> variantsOf(Modality base) {
        return event.modalities().stream()
                .filter(m -> base.getId() != null && base.getId().equals(m.getVariantOf()))
                .filter(m -> !stale.contains(m))
                .toList();
    }

    private Optional<Modality> variantOf(Modality base, UUID categoryId) {
        return variantsOf(base).stream()
                .filter(v -> v.getCategoryId().equals(categoryId))
                .findFirst();
    }

    /** The test's place in the category's order stays; a new one goes last. */
    private void play(EventCategory category, Modality base, UUID id) {
        var ids = new ArrayList<>(category.getTestIds());
        var at = indexOf(ids, base);
        if (at >= 0 && ids.get(at).equals(id)) {
            return;
        }
        requireFree(category);
        if (at >= 0) {
            ids.set(at, id);
        } else {
            ids.add(id);
        }
        category.setTestIds(ids);
    }

    private void stopPlaying(EventCategory category, Modality base) {
        var ids = new ArrayList<>(category.getTestIds());
        var at = indexOf(ids, base);
        if (at < 0) {
            return;
        }
        requireFree(category);
        ids.remove(at);
        category.setTestIds(ids);
    }

    private int indexOf(List<UUID> ids, Modality base) {
        var own = new HashSet<UUID>();
        own.add(base.getId());
        // Also those about to go: the category may still point at one.
        event.modalities().stream()
                .filter(m -> base.getId().equals(m.getVariantOf()))
                .forEach(v -> own.add(v.getId()));
        for (int i = 0; i < ids.size(); i++) {
            if (own.contains(ids.get(i))) {
                return i;
            }
        }
        return -1;
    }

    // Its groups' matches were made for the tests it had.
    private void requireFree(EventCategory category) {
        if (inUse.contains(category.getId())) {
            throw EventException.conflict("TESTS_IN_USE", "A category with groups keeps its tests.");
        }
    }

    private void format(EventCategory category, TestsRequest.Format f, Integer teamSize) {
        var busy = inUse.contains(category.getId());
        if (busy && !Objects.equals(category.getTeamSize(), teamSize)) {
            throw EventException.conflict(
                    "CATEGORY_ONLY_NAME", "A category with groups or teams only changes its name.");
        }
        if (busy && f.returnLeg() != category.isReturnLeg()) {
            throw EventException.conflict(
                    "RETURN_LEG_IN_USE", "A category with groups keeps whether it has a return leg.");
        }
        if (f.minGroupSize() > f.maxGroupSize()) {
            throw EventException.invalid("GROUP_SIZE_INVERTED", "The smallest group is above the largest.");
        }
        category.update(category.getName(), category.getMinAge(), category.getMaxAge(), teamSize);
        category.setGroups(f.minGroupSize(), f.maxGroupSize(), f.returnLeg());
        category.setMatMode(f.matMode());
    }
}
