package dev.rgal.brackety.grouping;

import dev.rgal.brackety.event.Event;
import dev.rgal.brackety.event.EventCategory;
import dev.rgal.brackety.event.Modality;
import dev.rgal.brackety.grouping.dto.MatOverview.MatMatch;
import dev.rgal.brackety.grouping.dto.MatOverview.Result;
import dev.rgal.brackety.grouping.dto.MatOverview.Stretch;
import java.time.Instant;
import java.util.Comparator;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.function.Function;
import java.util.stream.Collectors;

/**
 * What the club's live view shows of one mat (TN-2): the match on it now, the next one, how many are played and its
 * day as stretches, one per group, from what was played and what the planner expects; and its last results.
 */
class MatProgress {

    record Of(MatMatch current, MatMatch next, int played, int total, List<Stretch> timeline, List<Result> recent) {}

    static final int RECENT = 5;

    /** "Lucha pie", 3 of 3: by its category's order of tests. */
    record TestPlace(String name, int number, int of) {}

    private final Event event;
    private final MatFloor.Floor floor;
    private final Map<UUID, EventCategory> categories;
    private final Map<UUID, String> testNames;
    private final Instant now;

    MatProgress(Event event, MatFloor.Floor floor, List<EventCategory> categories, Instant now) {
        this.event = event;
        this.floor = floor;
        this.categories = categories.stream().collect(Collectors.toMap(EventCategory::getId, Function.identity()));
        this.testNames = Modality.names(event);
        this.now = now;
    }

    /** {@code planned}: the mat's expected queue, the pool's team matches it would take included. */
    Of of(UUID matId, List<MatPlanner.Planned> planned) {
        var byId = floor.matches().stream().collect(Collectors.toMap(Match::getId, Function.identity()));
        var plannedAt = planned.stream()
                .collect(Collectors.toMap(MatPlanner.Planned::matchId, MatPlanner.Planned::startsAt, (a, b) -> a));
        var onMat = floor.matches().stream()
                .filter(m -> matId.equals(m.getMatId()) || plannedAt.containsKey(m.getId()))
                .toList();
        var current = onMat.stream()
                .filter(m -> m.getStatus() == Match.Status.IN_PROGRESS)
                .findFirst()
                .map(this::match)
                .orElse(null);
        var next = planned.stream()
                .map(p -> byId.get(p.matchId()))
                .filter(m -> m != null && m.getStatus() == Match.Status.PENDING)
                .findFirst()
                .map(this::match)
                .orElse(null);
        var played = (int) onMat.stream()
                .filter(m -> m.getStatus() == Match.Status.FINISHED)
                .count();
        return new Of(current, next, played, onMat.size(), timeline(onMat, plannedAt), recent(onMat));
    }

    private List<Result> recent(List<Match> onMat) {
        return onMat.stream()
                .filter(m -> m.getStatus() == Match.Status.FINISHED && m.getFinishedAt() != null)
                .sorted(Comparator.comparing(Match::getFinishedAt).reversed())
                .limit(RECENT)
                .map(m -> new Result(
                        m.getId(),
                        match(m),
                        m.getWinnerSide(),
                        m.getFinishedAt(),
                        m.getElapsedMs() / 1000,
                        m.getEndReason(),
                        m.getDisqualifiedSide()))
                .toList();
    }

    /** Null for a match without a test. A category's tests load on first use: an event without tests reads none. */
    static TestPlace testPlace(EventCategory category, Map<UUID, String> testNames, Match m) {
        if (m.getModalityId() == null) {
            return null;
        }
        var order = category == null ? List.<UUID>of() : category.getTestIds();
        return new TestPlace(testNames.get(m.getModalityId()), order.indexOf(m.getModalityId()) + 1, order.size());
    }

    private MatMatch match(Match m) {
        var group = floor.groups().get(m.getGroupId());
        var category = categories.get(group.getCategoryId());
        var test = testPlace(category, testNames, m);
        return new MatMatch(
                floor.competitors().get(m.getRedId()).name(),
                floor.competitors().get(m.getBlueId()).name(),
                m.getRedScore(),
                m.getBlueScore(),
                group.getNumber(),
                category == null ? null : category.getName(),
                test == null ? null : test.name(),
                test == null ? null : test.number(),
                test == null ? null : test.of(),
                m.getStatus() == Match.Status.IN_PROGRESS ? m.getStartedAt() : null);
    }

    /** A group's stretch runs from its first start to its last end; a match not yet played uses the plan. */
    private List<Stretch> timeline(List<Match> onMat, Map<UUID, Instant> plannedAt) {
        var byGroup = onMat.stream()
                .sorted(Comparator.comparingInt(Match::getOrderIndex))
                .collect(Collectors.groupingBy(Match::getGroupId, LinkedHashMap::new, Collectors.toList()));
        return byGroup.entrySet().stream()
                .map(e -> stretch(e.getKey(), e.getValue(), plannedAt))
                .filter(s -> s != null)
                .sorted(Comparator.comparing(Stretch::from))
                .toList();
    }

    private Stretch stretch(UUID groupId, List<Match> matches, Map<UUID, Instant> plannedAt) {
        Instant from = null;
        Instant to = null;
        var finished = 0;
        var pending = 0;
        for (var m : matches) {
            var slot = MatFloor.slot(event, m.isTeamMatch());
            var start = switch (m.getStatus()) {
                case PENDING -> plannedAt.get(m.getId());
                case IN_PROGRESS -> m.getStartedAt();
                case FINISHED -> m.getStartedAt() != null ? m.getStartedAt() : m.getFinishedAt();
            };
            var end = switch (m.getStatus()) {
                case PENDING -> start == null ? null : start.plus(slot);
                case IN_PROGRESS -> now;
                case FINISHED -> m.getFinishedAt();
            };
            if (m.getStatus() == Match.Status.FINISHED) finished++;
            if (m.getStatus() == Match.Status.PENDING) pending++;
            if (start != null && (from == null || start.isBefore(from))) from = start;
            if (end != null && (to == null || end.isAfter(to))) to = end;
        }
        if (from == null || to == null) {
            return null;
        }
        var group = floor.groups().get(groupId);
        var category = categories.get(group.getCategoryId());
        var state = finished == matches.size() ? "DONE" : pending == matches.size() ? "TODO" : "LIVE";
        return new Stretch(
                group.getNumber(),
                category == null ? null : category.getName(),
                from,
                to,
                state,
                finished,
                matches.size());
    }
}
