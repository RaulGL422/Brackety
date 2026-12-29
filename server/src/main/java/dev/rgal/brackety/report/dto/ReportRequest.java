package dev.rgal.brackety.report.dto;

import dev.rgal.brackety.report.ReportType;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;
import java.util.UUID;

/** {@code eventId}: required for EVENT and only for it. */
public record ReportRequest(
        @NotNull ReportType type,
        @NotBlank @Size(max = 120) @Pattern(regexp = NO_NUL) String reason,

        @NotBlank @Size(max = 2000) @Pattern(regexp = NO_NUL)
        String description,

        UUID eventId) {

    /** PostgreSQL stores no NUL character in a text. */
    public static final String NO_NUL = "[^\\x00]*";
}
