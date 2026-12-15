package dev.rgal.brackety.event;

import com.fasterxml.jackson.annotation.JsonIgnore;
import com.fasterxml.jackson.annotation.JsonInclude;
import jakarta.validation.Valid;
import jakarta.validation.constraints.AssertTrue;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotEmpty;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import java.util.HashSet;
import java.util.List;
import java.util.Optional;
import java.util.stream.Stream;

/**
 * How a sport scores a match, as data: each modality keeps its own copy, so an event never changes when a sport's
 * defaults do. A sport's version (docs/producto/plantillas-deporte.md) holds the ones a new event starts with.
 *
 * @param actions the scoring buttons of the mat manager, each with its points; several may share a value, told apart by
 *     their label, which a point carries as its reason
 * @param warningPoints what the rival gets for each warning of a fighter, in order, starting over when the list
 *     ends: tambo [0, 1] (every second one), grappling [1] (every one), a ladder like [0, 1, 2] elsewhere
 * @param warningsToDisqualify the warning that disqualifies; 0 = none
 * @param superiorityGap the points difference that ends the match; 0 = none
 * @param pointsAfterTime the last action's point still counts once the clock shows 0:00
 * @param disqualificationScores a disqualification scores 0 for the disqualified and the limit for the rival
 * @param oneHandWarnings the one-hand warning exists (tambo, ages 4 to 8)
 * @param finishes the actions that win the match at once (grappling: a submission), by name; empty: none
 * @param tiebreaks what breaks a tie on points, in order; empty: the tie stands (tambo)
 * @param classification the points each way of winning gives (FELODA, art. 39); empty: ranked by the points scored
 */
public record ScoringRules(
        @NotEmpty @Size(max = 10) List<@Valid Action> actions,
        @NotEmpty @Size(max = 10) List<@NotNull @Min(0) @Max(20) Integer> warningPoints,
        @Min(0) @Max(10) int warningsToDisqualify,
        @Min(0) @Max(100) int superiorityGap,
        boolean pointsAfterTime,
        boolean disqualificationScores,
        boolean oneHandWarnings,
        @Size(max = 5) List<@NotBlank @Size(max = 40) String> finishes,
        @Size(max = 4) List<@NotNull Tiebreak> tiebreaks,
        @Size(max = 10) List<@Valid Classification> classification) {

    /**
     * A scoring button: what the mat manager saw and the points it gives, and when a fighter may score it (each fighter on
     * their own).
     *
     * @param repeat how often it scores; null is {@link Repeat#FREE}
     * @param unlockedBy for {@link Repeat#UNTIL}: the actions (by label) that free it again; a position reset always
     *     does
     * @param requires the actions (by label) the fighter must have scored first (Trofeo de Navidad: the juji gatame
     *     after the rest)
     */
    @JsonInclude(JsonInclude.Include.NON_EMPTY)
    public record Action(
            @Min(1) @Max(20) int value,
            @NotBlank @Size(max = 60) String label,

            @JsonInclude(value = JsonInclude.Include.CUSTOM, valueFilter = Repeat.FreeFilter.class)
            Repeat repeat,

            @Size(max = 10) List<@NotBlank @Size(max = 60) String> unlockedBy,
            @Size(max = 10) List<@NotBlank @Size(max = 60) String> requires) {

        public Action {
            repeat = repeat == null ? Repeat.FREE : repeat;
            unlockedBy = unlockedBy == null ? List.of() : List.copyOf(unlockedBy);
            requires = requires == null ? List.of() : List.copyOf(requires);
        }

        public Action(int value, String label) {
            this(value, label, Repeat.FREE, List.of(), List.of());
        }
    }

    /** How often a fighter may score an action. */
    public enum Repeat {
        FREE,
        /** Once per match, unless it is taken back. */
        ONCE,
        /** Not again until the fighter scores one of its {@code unlockedBy} or the mat manager resets the position. */
        UNTIL;

        /** Leaves {@link #FREE} out of the JSON, as rules from before it were stored. */
        static final class FreeFilter {
            @Override
            public boolean equals(Object value) {
                return value == FREE;
            }

            @Override
            public int hashCode() {
                return FREE.hashCode();
            }
        }
    }

    /** A way to break a tie on points, checked in the order the rules list them. */
    public enum Tiebreak {
        /** The action of most value, then how many of it (grappling, art. 31). */
        BEST_ACTION,
        FEWER_WARNINGS,
        /** Whoever scored the last action still in force. */
        LAST_TO_SCORE,
        /** Still tied: an extra time decides, and the mat manager says who won it (grappling, art. 32). */
        EXTRA_TIME,
        /** Still tied: the mat manager names the winner, with no extra time (Trofeo de Navidad). */
        MAT_MANAGER
    }

    /**
     * What a win that ended as {@code end} (a match end reason: SUBMISSION, SUPERIORITY…) gives the winner, the loser,
     * and the loser if they scored.
     */
    public record Classification(
            @NotBlank @Size(max = 20) String end,
            @Min(0) @Max(10) int winner,
            @Min(0) @Max(10) int loser,
            @Min(0) @Max(10) int loserWhoScored) {}

    public ScoringRules {
        actions = List.copyOf(actions);
        warningPoints = List.copyOf(warningPoints);
        finishes = finishes == null ? List.of() : List.copyOf(finishes);
        tiebreaks = tiebreaks == null ? List.of() : List.copyOf(tiebreaks);
        // Rules stored before classification existed are tambo's: ranked by points.
        classification = classification == null ? List.of() : List.copyOf(classification);
    }

    /** Ranked by classification points and wins (grappling) rather than by the points scored (tambo). */
    public boolean ranksByClassification() {
        return !classification.isEmpty();
    }

    /** What the rival gets for a fighter's {@code n}th warning (1: the first). */
    public int warningPoints(int n) {
        return warningPoints.get((n - 1) % warningPoints.size());
    }

    public boolean hasExtraTime() {
        return tiebreaks.contains(Tiebreak.EXTRA_TIME);
    }

    public boolean hasMatManagerDecision() {
        return tiebreaks.contains(Tiebreak.MAT_MANAGER);
    }

    /** Some action waits for a reset, so the mat manager has the button. */
    public boolean hasPositionReset() {
        return actions.stream().anyMatch(a -> a.repeat() == Repeat.UNTIL);
    }

    public List<Action> actionsWorth(int value) {
        return actions.stream().filter(a -> a.value() == value).toList();
    }

    /**
     * The action a point of {@code value} names in {@code reason}; with no reason, the only action of that value.
     * Empty when the reason names none of that value, or when it says none and several share it.
     */
    public Optional<Action> action(int value, String reason) {
        var worth = actionsWorth(value);
        if (reason == null) {
            return worth.size() == 1 ? Optional.of(worth.getFirst()) : Optional.empty();
        }
        return worth.stream().filter(a -> a.label().equals(reason)).findFirst();
    }

    /** Labels are unique, and what an action is unlocked by or requires names actions of these rules. */
    @JsonIgnore
    @AssertTrue(message = "Action names must be unique and refer to actions of the same rules.")
    public boolean isConsistent() {
        var labels = new HashSet<String>();
        if (!actions.stream().allMatch(a -> labels.add(a.label()))) {
            return false;
        }
        return actions.stream()
                .flatMap(a -> Stream.concat(a.unlockedBy().stream(), a.requires().stream()))
                .allMatch(labels::contains);
    }

    public ScoringRules withSuperiorityGap(int gap) {
        return new ScoringRules(
                actions,
                warningPoints,
                warningsToDisqualify,
                gap,
                pointsAfterTime,
                disqualificationScores,
                oneHandWarnings,
                finishes,
                tiebreaks,
                classification);
    }

    /** The most one action is worth. */
    public int maxPointValue() {
        return actions.stream().mapToInt(Action::value).max().orElse(1);
    }
}
