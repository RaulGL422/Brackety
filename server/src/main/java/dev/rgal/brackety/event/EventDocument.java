package dev.rgal.brackety.event;

import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import java.time.Instant;
import java.util.Arrays;
import java.util.EnumSet;
import java.util.Set;
import java.util.UUID;
import java.util.stream.Collectors;

/** A PDF of interest the club shares with its staff: who sees it is its audience. */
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
            Set<StaffKind> audience,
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

    public void edit(String name, String description, Set<StaffKind> audience) {
        this.name = name;
        this.description = description;
        this.audience =
                audience.isEmpty() ? ALL : audience.stream().map(Enum::name).collect(Collectors.joining(","));
    }

    /** Empty means all the staff. */
    public static Set<StaffKind> audience(String saved) {
        var kinds = EnumSet.noneOf(StaffKind.class);
        if (!ALL.equals(saved)) {
            Arrays.stream(saved.split(",")).map(StaffKind::valueOf).forEach(kinds::add);
        }
        return kinds;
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

    /** As saved: «ALL» or the kinds, comma separated. */
    public String getAudience() {
        return audience;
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
