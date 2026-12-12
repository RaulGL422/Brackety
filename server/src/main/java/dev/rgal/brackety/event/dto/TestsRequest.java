package dev.rgal.brackety.event.dto;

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
 * new one; {@code matchSeconds} 0 is a test without a clock; {@code pointsLimit} 0, no limit.
 */
public record TestsRequest(@NotNull @Size(max = 20) List<@NotNull @Valid Test> tests) {

    public record Test(
            UUID id,
            @NotBlank @Size(max = 60) String name,
            @Min(0) @Max(1200) int matchSeconds,
            @Min(0) @Max(100) int pointsLimit,
            @NotNull @Valid ScoringRules scoring,
            @Min(0) @Max(600) Integer minRestSeconds,
            @Size(max = 20) List<@NotBlank @Size(max = 60) String> warningReasons) {}
}
