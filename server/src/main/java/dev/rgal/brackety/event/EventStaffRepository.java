package dev.rgal.brackety.event;

import java.util.List;
import java.util.UUID;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;

public interface EventStaffRepository extends JpaRepository<EventStaff, UUID> {

    List<EventStaff> findByAccountId(UUID accountId);

    List<EventStaff> findByEventId(UUID eventId);

    /** None in a deleted event, whose staff stays until it goes for good: every permission starts here. */
    @Query("select s from EventStaff s where s.eventId = :eventId and s.accountId = :accountId"
            + " and exists (select 1 from Event e where e.id = s.eventId)")
    List<EventStaff> findByEventIdAndAccountId(UUID eventId, UUID accountId);

    List<EventStaff> findByEventIdAndRole(UUID eventId, EventRole role);

    /** Without those for this phase only: the accounts let in by QR and whoever the club said (a new phase does not copy them). */
    @Query(value = """
            select s.* from event_staff s join account a on a.id = s.account_id
            where s.event_id = :eventId and not a.temporary and not s.this_phase_only""", nativeQuery = true)
    List<EventStaff> findLastingByEventId(UUID eventId);
}
