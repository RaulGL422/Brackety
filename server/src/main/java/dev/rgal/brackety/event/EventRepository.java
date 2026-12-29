package dev.rgal.brackety.event;

import jakarta.persistence.LockModeType;
import java.time.Instant;
import java.time.LocalDate;
import java.util.Collection;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Lock;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;

public interface EventRepository extends JpaRepository<Event, UUID> {

    boolean existsByOwnerAccountId(UUID ownerAccountId);

    List<Event> findByLeagueIdOrderByPhaseNumber(UUID leagueId);

    boolean existsByLeagueIdAndPhaseNumber(UUID leagueId, int phaseNumber);

    @Modifying(flushAutomatically = true, clearAutomatically = true)
    @Query("update Event e set e.name = :name, e.eventDate = :date where e.id = :eventId")
    void reschedule(UUID eventId, String name, LocalDate date);

    @Modifying(flushAutomatically = true, clearAutomatically = true)
    @Query(value = "update event set owner_account_id = :owner where league_id = :leagueId", nativeQuery = true)
    void changeOwner(UUID leagueId, UUID owner);

    // Native: the entity leaves deleted events out.
    @Query(value = "select * from event where id = :eventId for update", nativeQuery = true)
    Optional<Event> lockEvenDeleted(UUID eventId);

    @Query(
            value = "select * from event where league_id = :leagueId order by phase_number for update",
            nativeQuery = true)
    List<Event> lockLeagueEvenDeleted(UUID leagueId);

    @Query(value = "select id from event where deleted_at <= :deletedBefore", nativeQuery = true)
    List<UUID> findIdsDeletedBefore(Instant deletedBefore);

    @Query(
            value = "select a.status = 'ACTIVE' from event e join account a on a.id = e.owner_account_id"
                    + " where e.id = :eventId",
            nativeQuery = true)
    boolean isOwnerActive(UUID eventId);

    /** The league sets it (docs/producto/premios.md, A): what was loaded before is read again. */
    @Modifying(flushAutomatically = true, clearAutomatically = true)
    @Query("update Event e set e.attendancePoints = :points where e.id = :eventId")
    void setAttendancePoints(UUID eventId, int points);

    // Serializes group creation in one event: mat choice and group numbers need a stable view.
    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("select e from Event e where e.id = :eventId")
    Optional<Event> lockById(UUID eventId);

    /**
     * Locks the row and reads its phase as committed now, past what this transaction already loaded. Same rule
     * as {@link Event#phaseState()}.
     */
    @Query(
            value =
                    "select case when finished_at is not null then 'FINISHED' when started_at is null"
                            + " then 'NOT_STARTED' else 'IN_PROGRESS' end from event where id = :eventId and deleted_at is null for update",
            nativeQuery = true)
    Optional<String> lockPhase(UUID eventId);

    // Native so this package does not depend on grouping, which depends on it.
    @Query(
            value = "select exists(select 1 from fight_group where event_id = :eventId)"
                    + " or exists(select 1 from team where event_id = :eventId)",
            nativeQuery = true)
    boolean hasGroupsOrTeams(UUID eventId);

    /** Matches nobody will play once the phase finishes: pending, never started. */
    @Query(
            value = "select count(*) from fight_match where event_id = :eventId and status = 'PENDING'",
            nativeQuery = true)
    int countPendingMatches(UUID eventId);

    @Query(
            value = "select exists(select 1 from fight_match where event_id = :eventId"
                    + " and (status = 'IN_PROGRESS' or review_reason is not null))",
            nativeQuery = true)
    boolean hasMatchInProgressOrReview(UUID eventId);

    @Query(value = "select min(created_at) from fight_group where event_id = :eventId", nativeQuery = true)
    Instant firstGroupAt(UUID eventId);

    /** Both in one read: every device asks for the phase every few seconds. */
    @Query(
            value = "select (select count(*) from fight_match where event_id = :eventId and status = 'PENDING')"
                    + " as pendingMatches,"
                    + " (select count(*) from fight_group where event_id = :eventId and waiting) as waitingGroups",
            nativeQuery = true)
    Unplayed countUnplayed(UUID eventId);

    /** What finishing the phase now leaves unplayed; {@code waitingGroups}: made and never sent to a mat. */
    interface Unplayed {
        int getPendingMatches();

        int getWaitingGroups();
    }

    /** Started phases whose day is over and that nobody finished. */
    @Query("select e from Event e where e.startedAt is not null and e.finishedAt is null and e.blockedAt is null"
            + " and e.eventDate < :today")
    List<Event> findOpenBefore(LocalDate today);

    @Query(
            value = "select exists(select 1 from fight_match where modality_id = :modalityId and status <> 'PENDING')",
            nativeQuery = true)
    boolean hasStartedMatchesOf(UUID modalityId);

    @Modifying(flushAutomatically = true)
    @Query(
            value = "update fight_match m set modality_id = :to from fight_group g"
                    + " where g.id = m.group_id and g.category_id = :categoryId and m.modality_id = :from",
            nativeQuery = true)
    void changeTestOfMatches(UUID categoryId, UUID from, UUID to);

    @Query(value = "select exists(select 1 from fight_group where mat_id in (:matIds))", nativeQuery = true)
    boolean hasGroupsOnMats(Collection<UUID> matIds);

    /** Matches still to play there: pending or in progress. */
    @Query(
            value = "select exists(select 1 from fight_match where mat_id = :matId and status <> 'FINISHED')",
            nativeQuery = true)
    boolean hasMatchesToPlayOn(UUID matId);
}
