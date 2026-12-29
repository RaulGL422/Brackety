package dev.rgal.brackety.report;

import java.time.Instant;
import java.util.UUID;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;

interface ReportRepository extends JpaRepository<Report, UUID> {

    int countByAccountIdAndCreatedAtAfter(UUID accountId, Instant since);

    @Modifying
    @Query("""
            delete from Report r
            where r.closedAt <= :closedBefore or (r.closedAt is null and r.createdAt <= :sentBefore)""")
    int deleteOld(Instant closedBefore, Instant sentBefore);
}
