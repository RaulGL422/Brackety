package dev.rgal.brackety.staff;

import jakarta.persistence.LockModeType;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Lock;
import org.springframework.data.jpa.repository.Query;

interface TemporaryAccessRepository extends JpaRepository<TemporaryAccess, UUID> {

    // Locked so one code scanned twice at once cannot open two sessions.
    @Lock(LockModeType.PESSIMISTIC_WRITE)
    Optional<TemporaryAccess> findByTokenHash(String tokenHash);

    List<TemporaryAccess> findByEventIdOrderByCreatedAt(UUID eventId);

    List<TemporaryAccess> findByEventIdAndEndedAtIsNull(UUID eventId);

    List<TemporaryAccess> findByAccountIdAndEndedAtIsNull(UUID accountId);

    /** Whether it still opens some phase; a deleted one does not count. */
    @Query("""
            select count(a) > 0 from TemporaryAccess a join Event e on e.id = a.eventId
            where a.accountId = :accountId and a.endedAt is null""")
    boolean isOpenSomewhere(UUID accountId);

    long countByEventId(UUID eventId);
}
