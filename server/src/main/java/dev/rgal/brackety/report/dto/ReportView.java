package dev.rgal.brackety.report.dto;

import dev.rgal.brackety.report.ReportStatus;
import dev.rgal.brackety.report.ReportType;
import java.time.Instant;
import java.util.UUID;

/** A report as its author sees it; {@code eventName} is null without an event, or once it is gone. */
public record ReportView(
        UUID id,
        ReportType type,
        String reason,
        String description,
        String eventName,
        ReportStatus status,
        Instant createdAt) {}
