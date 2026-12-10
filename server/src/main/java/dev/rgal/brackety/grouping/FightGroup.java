package dev.rgal.brackety.grouping;

import dev.rgal.brackety.event.EventException;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import java.time.Instant;
import java.util.UUID;

@Entity
public class FightGroup {

    /** Its medals are handed out: its results are locked until «Entregado» is undone (Raul, 2026-12-10). */
    public static final String MEDALS_DELIVERED = "MEDALS_DELIVERED";

    public static final String DELIVERED_DETAIL = "The group's medals are handed out: undo it in the podiums first.";

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;

    private UUID eventId;
    private UUID categoryId;
    private UUID matId;
    private int number;
    private UUID createdBy;
    private Instant createdAt;
    private Instant deliveredAt;
    private UUID deliveredBy;

    protected FightGroup() {}

    FightGroup(UUID eventId, UUID categoryId, UUID matId, int number, UUID createdBy, Instant now) {
        this.eventId = eventId;
        this.categoryId = categoryId;
        this.matId = matId;
        this.number = number;
        this.createdBy = createdBy;
        this.createdAt = now;
    }

    public UUID getId() {
        return id;
    }

    public UUID getEventId() {
        return eventId;
    }

    public UUID getCategoryId() {
        return categoryId;
    }

    public UUID getMatId() {
        return matId;
    }

    void moveTo(UUID matId) {
        this.matId = matId;
    }

    public int getNumber() {
        return number;
    }

    public UUID getCreatedBy() {
        return createdBy;
    }

    public Instant getCreatedAt() {
        return createdAt;
    }

    public Instant getDeliveredAt() {
        return deliveredAt;
    }

    public UUID getDeliveredBy() {
        return deliveredBy;
    }

    /** Medals handed out; marking it again keeps who did it first. */
    public void deliver(UUID accountId, Instant now) {
        if (deliveredAt == null) {
            deliveredAt = now;
            deliveredBy = accountId;
        }
    }

    public void requireNotDelivered() {
        if (deliveredAt != null) {
            throw EventException.conflict(MEDALS_DELIVERED, DELIVERED_DETAIL);
        }
    }

    public void undeliver() {
        deliveredAt = null;
        deliveredBy = null;
    }
}
