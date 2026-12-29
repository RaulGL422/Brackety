package dev.rgal.brackety.report;

import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import java.time.Instant;
import java.util.UUID;

/** What a user tells the superadmin; the author is null once their account is gone. */
@Entity
class Report {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;

    @Enumerated(EnumType.STRING)
    private ReportType type;

    private String reason;
    private String description;
    private UUID accountId;
    private UUID eventId;

    @Enumerated(EnumType.STRING)
    private ReportStatus status = ReportStatus.OPEN;

    private String notes = "";
    private Instant createdAt;
    private Instant updatedAt;
    private Instant closedAt;

    protected Report() {}

    Report(ReportType type, String reason, String description, UUID accountId, UUID eventId, Instant now) {
        this.type = type;
        this.reason = reason;
        this.description = description;
        this.accountId = accountId;
        this.eventId = eventId;
        this.createdAt = now;
        this.updatedAt = now;
    }

    /** The year until the purge counts from the last time it was closed. */
    void review(ReportStatus status, String notes, Instant now) {
        if (status != ReportStatus.CLOSED) {
            closedAt = null;
        } else if (closedAt == null) {
            closedAt = now;
        }
        this.status = status;
        this.notes = notes;
        this.updatedAt = now;
    }

    ReportStatus getStatus() {
        return status;
    }
}
