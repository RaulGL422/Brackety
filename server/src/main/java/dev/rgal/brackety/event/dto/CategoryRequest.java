package dev.rgal.brackety.event.dto;

import dev.rgal.brackety.event.EventCategory.Format;
import dev.rgal.brackety.event.EventCategory.MatMode;
import dev.rgal.brackety.event.PodiumRules;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import java.util.List;
import java.util.UUID;

/**
 * {@code id} is null for a new category; {@code teamSize} only for TEAM; {@code matchSeconds} only when the category's
 * matches last other than its modality's (grappling: 4 min for U13, U15 and veterans). Groups have
 * {@code minGroupSize} to {@code maxGroupSize} members and {@code returnLeg} makes them fight everyone twice; null
 * keeps what the category had (a new one: groups of 4, one leg). {@code testIds}: its tests in order, of the event's
 * (Trofeo de Navidad); null keeps them, empty fights on the event's own rules. {@code matMode}: null keeps it (a new
 * one: OWN). {@code podium}: its own medals and ties; null follows the event's.
 */
public record CategoryRequest(
        UUID id,
        @NotBlank @Size(max = 40) String name,
        @Min(0) @Max(120) int minAge,
        @Min(0) @Max(120) int maxAge,
        @NotNull Format format,
        @Min(2) @Max(5) Integer teamSize,
        @Min(2) @Max(8) Integer minGroupSize,
        @Min(2) @Max(8) Integer maxGroupSize,
        Boolean returnLeg,
        @Min(30) @Max(1200) Integer matchSeconds,
        @Size(max = 10) List<@NotNull UUID> testIds,
        MatMode matMode,
        PodiumRules podium) {

    /** Without the mats and podium choices: they keep what the category had, and the podium follows the event. */
    public CategoryRequest(
            UUID id,
            String name,
            int minAge,
            int maxAge,
            Format format,
            Integer teamSize,
            Integer minGroupSize,
            Integer maxGroupSize,
            Boolean returnLeg,
            Integer matchSeconds,
            List<UUID> testIds) {
        this(
                id,
                name,
                minAge,
                maxAge,
                format,
                teamSize,
                minGroupSize,
                maxGroupSize,
                returnLeg,
                matchSeconds,
                testIds,
                null,
                null);
    }
}
