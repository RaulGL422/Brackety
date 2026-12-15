package dev.rgal.brackety.event;

import java.util.List;
import java.util.UUID;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;

public interface TestRulebookRepository extends JpaRepository<TestRulebook, UUID> {

    /** Which tests of the event have their own rulebook, without the PDFs. */
    interface Info {
        UUID getTestId();

        String getTestName();

        String getFileName();

        int getSizeBytes();
    }

    @Query(
            value = "select r.modality_id as testId, m.name as testName, r.file_name as fileName,"
                    + " octet_length(r.content) as sizeBytes from test_rulebook r"
                    + " join modality m on m.id = r.modality_id where r.event_id = :eventId order by m.position",
            nativeQuery = true)
    List<Info> findInfo(UUID eventId);

    List<TestRulebook> findByEventId(UUID eventId);
}
