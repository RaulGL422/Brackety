package dev.rgal.brackety.event;

import java.util.List;
import java.util.UUID;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;

public interface EventDocumentRepository extends JpaRepository<EventDocument, UUID> {

    /** Without the PDF itself, for the lists. */
    interface Info {
        UUID getId();

        String getName();

        String getDescription();

        String getAudience();

        String getFileName();

        int getSizeBytes();
    }

    // Native: JPQL has no length for binary columns.
    @Query(
            value = "select id, name, description, audience, file_name as fileName,"
                    + " octet_length(content) as sizeBytes from event_document"
                    + " where event_id = :eventId order by uploaded_at, name",
            nativeQuery = true)
    List<Info> findInfo(UUID eventId);
}
