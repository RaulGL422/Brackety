package dev.rgal.brackety.event.dto;

import dev.rgal.brackety.event.EventCategory.MatMode;
import dev.rgal.brackety.event.PodiumRules;
import dev.rgal.brackety.event.ScoringRules;
import jakarta.validation.Valid;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import java.util.List;
import java.util.UUID;

/**
 * The event's tests in order (Trofeo de Navidad), all of them: a test left out is removed. {@code id} is null for a
 * new one; {@code matchSeconds} 0 is a test without a clock; {@code pointsLimit} 0, no limit. {@code wildcards}: whether
 * helpers may fill a group with wildcards (null keeps it).
 */
public record TestsRequest(@NotNull @Size(max = 20) List<@NotNull @Valid Test> tests, Boolean wildcards) {

    public TestsRequest(List<Test> tests) {
        this(tests, null);
    }

    /**
     * {@code format}: how its categories compete (null leaves them as they are); {@code plays}: the categories that
     * play it, each with what it changes (null leaves who plays it as it is). Docs/producto/asistente-eventos.md.
     */
    public record Test(
            UUID id,
            @NotBlank @Size(max = 60) String name,
            @Min(0) @Max(1200) int matchSeconds,
            @Min(0) @Max(100) int pointsLimit,
            @NotNull @Valid ScoringRules scoring,
            @Min(0) @Max(600) Integer minRestSeconds,
            @Size(max = 20) List<@NotBlank @Size(max = 60) String> warningReasons,
            @Valid Format format,
            @Size(max = 30) List<@NotNull @Valid Play> plays,
            @Size(max = 40) String sportCode,
            @Valid PodiumRules tieRules,
            Boolean includeGeneralReasons) {

        public Test(
                UUID id,
                String name,
                int matchSeconds,
                int pointsLimit,
                ScoringRules scoring,
                Integer minRestSeconds,
                List<String> warningReasons,
                Format format,
                List<Play> plays) {
            this(
                    id,
                    name,
                    matchSeconds,
                    pointsLimit,
                    scoring,
                    minRestSeconds,
                    warningReasons,
                    format,
                    plays,
                    null,
                    null,
                    null);
        }

        public Test(
                UUID id,
                String name,
                int matchSeconds,
                int pointsLimit,
                ScoringRules scoring,
                Integer minRestSeconds,
                List<String> warningReasons) {
            this(
                    id,
                    name,
                    matchSeconds,
                    pointsLimit,
                    scoring,
                    minRestSeconds,
                    warningReasons,
                    null,
                    null,
                    null,
                    null,
                    null);
        }
    }

    /** {@code teamSize} null: individual. Groups of {@code minGroupSize} to {@code maxGroupSize}. */
    public record Format(
            @Min(2) @Max(5) Integer teamSize,
            @Min(2) @Max(8) int minGroupSize,
            @Min(2) @Max(8) int maxGroupSize,
            boolean returnLeg,
            @NotNull MatMode matMode) {}

    /**
     * A category that plays the test. Its variant: {@code teamSize} (null as the test, 1 individual, 2-5 teams),
     * {@code matchSeconds}, {@code pointsLimit} and {@code scoring} (null as the test).
     */
    public record Play(
            @NotNull UUID categoryId,
            @Min(1) @Max(5) Integer teamSize,
            @Min(0) @Max(1200) Integer matchSeconds,
            @Min(0) @Max(100) Integer pointsLimit,
            @Valid ScoringRules scoring) {}
}
