package dev.rgal.brackety.ranking;

import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import java.time.Instant;
import java.util.UUID;

/** One person's own version of one of an event's downloads: the custom export's settings, as JSON. */
@Entity
class ExportPreset {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;

    private UUID eventId;
    private UUID accountId;
    private String preset;
    private String config;
    private Instant updatedAt;

    protected ExportPreset() {}

    ExportPreset(UUID eventId, UUID accountId, String preset) {
        this.eventId = eventId;
        this.accountId = accountId;
        this.preset = preset;
    }

    String getConfig() {
        return config;
    }

    void update(String config, Instant now) {
        this.config = config;
        this.updatedAt = now;
    }
}
