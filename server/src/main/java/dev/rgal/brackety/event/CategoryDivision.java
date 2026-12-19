package dev.rgal.brackety.event;

import dev.rgal.brackety.participant.Sex;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotNull;
import java.math.BigDecimal;
import java.util.List;

/**
 * One level of a category's divisions, as in any sport: a weight or height class (over {@code over} and up to
 * {@code upTo}, kg or cm, either open: «-40 kg» is {@code upTo} 40, «+40 kg» {@code over} 40) or a {@code sex}. A
 * category with several levels (sex › weight) takes only who fits all of them.
 */
public record CategoryDivision(
        @NotNull Measure measure,
        @Min(1) @Max(300) Integer over,
        @Min(1) @Max(300) Integer upTo,
        Sex sex) {

    public enum Measure {
        WEIGHT,
        HEIGHT,
        SEX
    }

    public CategoryDivision(Measure measure, Integer over, Integer upTo) {
        this(measure, over, upTo, null);
    }

    /** Whether the participant's value for this measure is known. */
    public boolean known(Integer heightCm, BigDecimal weightKg, Sex participantSex) {
        return value(heightCm, weightKg, participantSex) != null;
    }

    /** False when the measure is unknown. */
    public boolean fits(Integer heightCm, BigDecimal weightKg, Sex participantSex) {
        if (measure == Measure.SEX) {
            return sex != null && sex == participantSex;
        }
        var value = value(heightCm, weightKg, participantSex);
        return value != null
                && (over == null || value.compareTo(BigDecimal.valueOf(over)) > 0)
                && (upTo == null || value.compareTo(BigDecimal.valueOf(upTo)) <= 0);
    }

    private BigDecimal value(Integer heightCm, BigDecimal weightKg, Sex participantSex) {
        return switch (measure) {
            case WEIGHT -> weightKg;
            case HEIGHT -> heightCm == null ? null : BigDecimal.valueOf(heightCm);
            case SEX -> participantSex == null ? null : BigDecimal.ONE;
        };
    }

    public boolean empty() {
        return measure == Measure.SEX ? sex == null : over != null && upTo != null && over >= upTo;
    }

    /** Two levels of the same measure that leave no one in both. */
    public static boolean apart(CategoryDivision a, CategoryDivision b) {
        if (a == null || b == null || a.measure != b.measure) {
            return false;
        }
        if (a.measure == Measure.SEX) {
            return a.sex != b.sex;
        }
        return (a.upTo != null && b.over != null && a.upTo <= b.over)
                || (b.upTo != null && a.over != null && b.upTo <= a.over);
    }

    /** Two categories of the same ages leave no one in both when any pair of their levels is apart. */
    public static boolean apart(List<CategoryDivision> a, List<CategoryDivision> b) {
        return a.stream().anyMatch(x -> b.stream().anyMatch(y -> apart(x, y)));
    }
}
