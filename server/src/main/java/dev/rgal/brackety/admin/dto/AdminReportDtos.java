package dev.rgal.brackety.admin.dto;

import dev.rgal.brackety.report.ReportStatus;
import dev.rgal.brackety.report.ReportType;
import dev.rgal.brackety.report.dto.ReportRequest;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;
import java.time.Instant;
import java.util.List;
import java.util.UUID;

/** The users' reports as the superadmin sees them (docs/modulos/superadmin-reportes.md). */
public final class AdminReportDtos {

    private AdminReportDtos() {}

    public record ReportPage(List<ReportRow> items, int page, int size, long total) {}

    /**
     * {@code author}: the email, or the name the club gave to someone let in by QR; null once the account is gone.
     * {@code eventName}: null without an event, or once it is gone.
     */
    public record ReportRow(
            UUID id,
            ReportType type,
            String reason,
            String description,
            String author,
            String eventName,
            ReportStatus status,
            String notes,
            Instant createdAt,
            Instant closedAt) {}

    public record ReviewRequest(
            @NotNull ReportStatus status,

            @NotNull @Size(max = 1000) @Pattern(regexp = ReportRequest.NO_NUL)
            String notes) {}
}
