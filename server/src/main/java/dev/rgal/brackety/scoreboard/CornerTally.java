package dev.rgal.brackety.scoreboard;

import dev.rgal.brackety.event.ScoringRules.Action;
import dev.rgal.brackety.event.ScoringRules.Tiebreak;
import java.util.ArrayList;
import java.util.List;
import java.util.Objects;
import java.util.Optional;

/** What one corner has in a match: points, warnings and the actions that scored, for the tiebreaks. */
final class CornerTally {

    // A scoring action still in force, its place among all the match's actions and which action it was (null: a point
    // from before actions had names).
    private record Scored(int value, int order, String label) {}

    int points;
    int warnings;
    int oneHandWarnings;
    // Not the points of the rival's warnings.
    private final List<Scored> actions = new ArrayList<>();

    void score(int value, int order, String label) {
        points += value;
        actions.add(new Scored(value, order, label));
    }

    // The latest action of that value goes; with a label, the latest of that action.
    void takeBack(int value, String label) {
        points = Math.max(0, points - value);
        for (int i = actions.size() - 1; i >= 0; i--) {
            var scored = actions.get(i);
            if (scored.value() == value && (label == null || label.equals(scored.label()))) {
                actions.remove(i);
                return;
            }
        }
    }

    /**
     * Why this corner cannot score {@code action} now: LOCKED by its {@code repeat}, REQUIRES while an action it needs
     * is missing; empty if it can. {@code resetOrder}: how many actions had been scored at the last position reset.
     */
    Optional<Lock> lockOf(Action action, int resetOrder) {
        if (!action.requires().stream().allMatch(this::has)) {
            return Optional.of(Lock.REQUIRES);
        }
        var locked = switch (action.repeat()) {
            case FREE -> false;
            case ONCE -> has(action.label());
            case UNTIL ->
                lastOrderOf(action.label())
                        .filter(order -> order > resetOrder)
                        .filter(order -> actions.stream()
                                .noneMatch(a ->
                                        a.order() > order && action.unlockedBy().contains(a.label())))
                        .isPresent();
        };
        return locked ? Optional.of(Lock.LOCKED) : Optional.empty();
    }

    enum Lock {
        LOCKED,
        REQUIRES
    }

    private boolean has(String label) {
        return actions.stream().anyMatch(a -> Objects.equals(a.label(), label));
    }

    private Optional<Integer> lastOrderOf(String label) {
        return actions.stream()
                .filter(a -> Objects.equals(a.label(), label))
                .map(Scored::order)
                .max(Integer::compare);
    }

    void clear() {
        points = 0;
        warnings = 0;
        oneHandWarnings = 0;
        actions.clear();
    }

    /**
     * Positive when {@code red} leads, negative when {@code blue} does, 0 on a tie. A tie on points goes through
     * {@code tiebreaks} in order; EXTRA_TIME and MAT_MANAGER are not decided here: the mat manager says who won.
     */
    static int compare(CornerTally red, CornerTally blue, List<Tiebreak> tiebreaks) {
        var result = Integer.compare(red.points, blue.points);
        for (var tiebreak : tiebreaks) {
            if (result != 0) {
                return result;
            }
            result = switch (tiebreak) {
                // Grappling, art. 31: a 4 beats any number of 2s, two 2s beat one 2.
                case BEST_ACTION -> {
                    var byBest = Integer.compare(red.best(), blue.best());
                    yield byBest != 0 ? byBest : Long.compare(red.countOf(red.best()), blue.countOf(blue.best()));
                }
                case FEWER_WARNINGS ->
                    Integer.compare(blue.warnings + blue.oneHandWarnings, red.warnings + red.oneHandWarnings);
                case LAST_TO_SCORE -> Integer.compare(red.lastOrder(), blue.lastOrder());
                case EXTRA_TIME, MAT_MANAGER -> 0;
            };
        }
        return result;
    }

    private int best() {
        return actions.stream().mapToInt(Scored::value).max().orElse(0);
    }

    private long countOf(int value) {
        return actions.stream().filter(a -> a.value() == value).count();
    }

    private int lastOrder() {
        return actions.stream().mapToInt(Scored::order).max().orElse(-1);
    }
}
