package dev.rgal.brackety.event;

import jakarta.persistence.MappedSuperclass;
import java.time.Duration;
import java.time.Instant;
import java.time.LocalDate;
import java.time.ZoneId;
import org.hibernate.annotations.SQLRestriction;

/**
 * What the superadmin does to an event as a whole ({@link EventLifecycle}). Deleted, it is gone for every query but the
 * native ones.
 */
@MappedSuperclass
@SQLRestriction("deleted_at is null")
public abstract class EventHold {

    public static final Duration DELETION_GRACE = Duration.ofDays(30);

    /** Its staff only looks at it (EventBlock). */
    private Instant blockedAt;

    private Instant deletedAt;

    public boolean isBlocked() {
        return blockedAt != null;
    }

    void block(Instant now) {
        blockedAt = now;
    }

    void unblock() {
        blockedAt = null;
    }

    void markDeleted(Instant now) {
        deletedAt = now;
    }

    void restore() {
        deletedAt = null;
    }

    /** Null unless deleted. */
    LocalDate deletesOn(ZoneId zone) {
        return deletesOn(deletedAt, zone);
    }

    public static LocalDate deletesOn(Instant deletedAt, ZoneId zone) {
        return deletedAt == null ? null : LocalDate.ofInstant(deletedAt.plus(DELETION_GRACE), zone);
    }
}
