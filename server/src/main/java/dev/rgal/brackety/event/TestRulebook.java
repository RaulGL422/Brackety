package dev.rgal.brackety.event;

import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import java.time.Instant;
import java.util.UUID;

/** A test's own rulebook PDF (Raul, 2026-12-10); the mat managers read it over the event's one. */
@Entity
@Table(name = "test_rulebook")
public class TestRulebook {

    @Id
    private UUID modalityId;

    private UUID eventId;
    private String fileName;
    private byte[] content;
    private Instant uploadedAt;

    protected TestRulebook() {}

    TestRulebook(UUID modalityId, UUID eventId, String fileName, byte[] content, Instant uploadedAt) {
        this.modalityId = modalityId;
        this.eventId = eventId;
        this.fileName = fileName;
        this.content = content;
        this.uploadedAt = uploadedAt;
    }

    public UUID getModalityId() {
        return modalityId;
    }

    public String getFileName() {
        return fileName;
    }

    public byte[] getContent() {
        return content;
    }
}
