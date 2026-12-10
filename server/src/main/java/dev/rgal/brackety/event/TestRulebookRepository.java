package dev.rgal.brackety.event;

import java.util.List;
import java.util.UUID;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;

public interface TestRulebookRepository extends JpaRepository<TestRulebook, UUID> {

    /** Which tests of the event have their own rulebook, without the PDFs. */
    interface Info {
        UUID getTestId();

        String getFileName();

        int getSizeBytes();
    }

    @Query(
            value = "select modality_id as testId, file_name as fileName, octet_length(content) as sizeBytes"
                    + " from test_rulebook where event_id = :eventId",
            nativeQuery = true)
    List<Info> findInfo(UUID eventId);

    List<TestRulebook> findByEventId(UUID eventId);
}
