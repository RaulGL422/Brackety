package dev.rgal.brackety.setup;

import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import java.time.Instant;
import java.util.UUID;
import org.hibernate.annotations.JdbcTypeCode;
import org.hibernate.type.SqlTypes;

/**
 * The creation assistant's work, saved to go on later on any device (docs/producto/asistente-eventos.md). The server
 * keeps it as the app sends it: nothing is created until the club finishes the assistant.
 */
@Entity
public class EventDraft {

    @Id
    private UUID id;

    private UUID accountId;

    /** Preparing the next phase of this event's league; null: a new event. */
    private UUID eventId;

    private String title;

    @JdbcTypeCode(SqlTypes.JSON)
    private String content;

    private Instant updatedAt;

    protected EventDraft() {}

    EventDraft(UUID accountId, UUID eventId) {
        this.id = UUID.randomUUID();
        this.accountId = accountId;
        this.eventId = eventId;
    }

    void update(String title, String content, Instant now) {
        this.title = title;
        this.content = content;
        this.updatedAt = now;
    }

    public UUID getId() {
        return id;
    }

    public UUID getAccountId() {
        return accountId;
    }

    public UUID getEventId() {
        return eventId;
    }

    public String getTitle() {
        return title;
    }

    public String getContent() {
        return content;
    }

    public Instant getUpdatedAt() {
        return updatedAt;
    }
}
