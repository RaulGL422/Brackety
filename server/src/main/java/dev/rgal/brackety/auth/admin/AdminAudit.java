package dev.rgal.brackety.auth.admin;

import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import java.time.Instant;
import java.util.UUID;

@Entity
class AdminAudit {

    enum Action {
        ADMIN_LOGIN,
        LOCK_REVOKED,
        ORGANIZER_VALIDATED,
        MATCH_RESET,
        GROUP_DISSOLVED,
        COMPETITION_CLEARED,
        USER_SUSPENDED,
        USER_UNSUSPENDED,
        USER_DELETED,
        /** A change from the control panel (MatchControlService); the reason says which. */
        CONTROL_CHANGE,
        /** Debug environment only: a scenario loaded or the clock moved (docs/modulos/entornos.md). */
        DEBUG_CHANGE,
        /** Support enabled or disabled for an account; the reason says which. */
        SUPPORT_CHANGED,
        /** A user's report taken on, closed or reopened; the reason says from which status to which. */
        REPORT_REVIEWED,
        EVENT_BLOCKED,
        EVENT_UNBLOCKED,
        EVENT_DELETED,
        EVENT_RESTORED,
        /** Its name, date or owner; the reason says from what to what. */
        EVENT_CHANGED
    }

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;

    private Instant at;

    @Enumerated(EnumType.STRING)
    private Action action;

    private String target;

    /** Why: required for the event operations, null for the rest. */
    private String reason;

    protected AdminAudit() {}

    AdminAudit(Action action, String target, Instant at) {
        this(action, target, null, at);
    }

    AdminAudit(Action action, String target, String reason, Instant at) {
        this.action = action;
        this.target = target;
        this.reason = reason;
        this.at = at;
    }
}
