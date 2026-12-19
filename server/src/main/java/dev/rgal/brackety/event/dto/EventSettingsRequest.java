package dev.rgal.brackety.event.dto;

import dev.rgal.brackety.event.PodiumRules;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotEmpty;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import java.time.LocalDate;
import java.util.List;
import java.util.UUID;

/**
 * {@code managersByMat} has one entry per mat, in mat order (mat 1 first): its size is the number of
 * mats and each entry is the mat manager's account id, or null for a mat without mat manager yet.
 * {@code matchSeconds} (30 s to 20 min), {@code pointsLimit}, {@code attendancePoints}, {@code teamMatchSeconds},
 * {@code teamPointsLimit} (0 = no limit, both; grappling has none), {@code minRestSeconds} and {@code superiorityGap}
 * (the points difference that ends a match, 0 = none), {@code multipleTests}, {@code teamCategories}, {@code wildcards} and
 * {@code sharedMats}, {@code severalSports} (the advanced options, docs/producto/montar-evento.md) and {@code podium} (the event's medals and
 * ties): null keeps the current value. {@code place}: where it is held; null or blank, nowhere said.
 */
public record EventSettingsRequest(
        @NotBlank @Size(max = 120) String name,
        @NotNull LocalDate date,
        @NotEmpty @Size(max = 20) List<UUID> managersByMat,
        @Min(30) @Max(1200) Integer matchSeconds,
        @Min(0) @Max(99) Integer pointsLimit,
        @Min(0) @Max(100) Integer attendancePoints,
        @Min(30) @Max(1200) Integer teamMatchSeconds,
        @Min(0) @Max(99) Integer teamPointsLimit,
        @Min(0) @Max(600) Integer minRestSeconds,
        @Min(0) @Max(100) Integer superiorityGap,
        Boolean multipleTests,
        Boolean teamCategories,
        Boolean wildcards,
        Boolean sharedMats,
        Boolean severalSports,
        PodiumRules podium,
        @Size(max = 120) String place) {}
