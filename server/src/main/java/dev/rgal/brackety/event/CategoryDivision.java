package dev.rgal.brackety.event;

import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotNull;
import java.math.BigDecimal;

/**
 * A weight or height class inside a category's ages, as in any martial art: over {@code over} and up to {@code upTo}
 * (kg or cm), either open. «-40 kg» is {@code upTo} 40; «+40 kg», {@code over} 40.
 */
public record CategoryDivision(
        @NotNull Measure measure,
        @Min(1) @Max(300) Integer over,
        @Min(1) @Max(300) Integer upTo) {

    public enum Measure {
        WEIGHT,
        HEIGHT
    }

    /** {@code null} when the measure is unknown. */
    public boolean fits(Integer heightCm, BigDecimal weightKg) {
        var value = measure == Measure.WEIGHT ? weightKg : heightCm == null ? null : BigDecimal.valueOf(heightCm);
        return value != null
                && (over == null || value.compareTo(BigDecimal.valueOf(over)) > 0)
                && (upTo == null || value.compareTo(BigDecimal.valueOf(upTo)) <= 0);
    }

    public boolean empty() {
        return over != null && upTo != null && over >= upTo;
    }

    /** Two classes of the same ages leave no one in both. */
    public static boolean apart(CategoryDivision a, CategoryDivision b) {
        if (a == null || b == null || a.measure != b.measure) {
            return false;
        }
        return (a.upTo != null && b.over != null && a.upTo <= b.over)
                || (b.upTo != null && a.over != null && b.upTo <= a.over);
    }
}
