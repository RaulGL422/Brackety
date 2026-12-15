package dev.rgal.brackety.event;

import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import java.time.Instant;
import java.util.UUID;

@Entity
public class Mat {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;

    private UUID eventId;
    private int number;
    private UUID matManagerAccountId;

    /** Out of use since then (F1-1); null while in use. */
    private Instant disabledAt;

    /** The mat manager it had when put out of use: "Enable" gives it back. */
    private UUID disabledMatManagerAccountId;

    protected Mat() {}

    public Mat(UUID eventId, int number, UUID matManagerAccountId) {
        this.eventId = eventId;
        this.number = number;
        this.matManagerAccountId = matManagerAccountId;
    }

    public UUID getId() {
        return id;
    }

    public UUID getEventId() {
        return eventId;
    }

    public int getNumber() {
        return number;
    }

    public UUID getMatManagerAccountId() {
        return matManagerAccountId;
    }

    public Instant getDisabledAt() {
        return disabledAt;
    }

    public UUID getDisabledMatManagerAccountId() {
        return disabledMatManagerAccountId;
    }

    public boolean isDisabled() {
        return disabledAt != null;
    }

    /** A mat manager assigned in the settings also puts a mat out of use back in use. */
    void assignMatManager(UUID matManagerAccountId) {
        this.matManagerAccountId = matManagerAccountId;
        if (matManagerAccountId != null) {
            this.disabledAt = null;
            this.disabledMatManagerAccountId = null;
        }
    }

    /**
     * Out of use: it gets no groups and takes no team matches until it is enabled again or gets a mat manager in the
     * settings. A mat that just has no mat manager yet is still in use (Raul, 2026-11-22).
     */
    public void disable(Instant at) {
        this.disabledMatManagerAccountId = matManagerAccountId;
        this.disabledAt = at;
        this.matManagerAccountId = null;
    }

    /** Without {@code accountId} as mat manager, also the one it would get back when enabled. */
    public boolean release(UUID accountId) {
        var held = accountId.equals(matManagerAccountId) || accountId.equals(disabledMatManagerAccountId);
        if (accountId.equals(matManagerAccountId)) {
            matManagerAccountId = null;
        }
        if (accountId.equals(disabledMatManagerAccountId)) {
            disabledMatManagerAccountId = null;
        }
        return held;
    }

    /** Back in use with the mat manager it had. */
    public void enable() {
        this.matManagerAccountId = disabledMatManagerAccountId;
        this.disabledAt = null;
        this.disabledMatManagerAccountId = null;
    }
}
