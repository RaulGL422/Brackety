package dev.rgal.brackety.event;

import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import java.time.Instant;
import java.util.Arrays;
import java.util.Collection;
import java.util.EnumSet;
import java.util.Set;
import java.util.UUID;
import java.util.stream.Collectors;

/** A PDF of interest the club shares with its staff: who sees it is {@link #audience}. */
@Entity
public class EventDocument {

    public static final String ALL = "ALL";

    @Id
    private UUID id;

    private UUID eventId;
    private String name;
    private String description;
    private String audience;
    private String fileName;
    private byte[] content;
    private Instant uploadedAt;

    protected EventDocument() {}

    public EventDocument(
            UUID eventId,
            String name,
            String description,
            Set<EventRole> audience,
            String fileName,
            byte[] content,
            Instant uploadedAt) {
        this.id = UUID.randomUUID();
        this.eventId = eventId;
        this.fileName = fileName;
        this.content = content;
        this.uploadedAt = uploadedAt;
        edit(name, description, audience);
    }

    public void edit(String name, String description, Set<EventRole> audience) {
        this.name = name;
        this.description = description;
        this.audience =
                audience.isEmpty() ? ALL : audience.stream().map(Enum::name).collect(Collectors.joining(","));
    }

    /** Empty means all the staff. */
    public Set<EventRole> audience() {
        var roles = EnumSet.noneOf(EventRole.class);
        if (!ALL.equals(audience)) {
            Arrays.stream(audience.split(",")).map(EventRole::valueOf).forEach(roles::add);
        }
        return roles;
    }

    public boolean seenBy(Collection<EventRole> roles) {
        var audience = audience();
        return roles.contains(EventRole.CLUB)
                || audience.isEmpty()
                || roles.stream().anyMatch(audience::contains);
    }

    public UUID getId() {
        return id;
    }

    public UUID getEventId() {
        return eventId;
    }

    public String getName() {
        return name;
    }

    public String getDescription() {
        return description;
    }

    public String getFileName() {
        return fileName;
    }

    public byte[] getContent() {
        return content;
    }

    public Instant getUploadedAt() {
        return uploadedAt;
    }
}
