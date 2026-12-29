package dev.rgal.brackety.event;

import java.sql.Timestamp;
import java.time.Clock;
import java.util.List;
import java.util.UUID;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.dao.DataAccessException;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;
import org.springframework.transaction.support.TransactionOperations;

/** Deleted events go for good after the grace, with the people only they had. One transaction each. */
@Component
class DeletedEventPurge {

    private static final Logger log = LoggerFactory.getLogger(DeletedEventPurge.class);

    // Whoever points to another goes first; the rest goes with the event (on delete cascade).
    private static final List<String> FIRST = List.of("fight_match", "fight_group", "team");

    private final EventRepository events;
    private final OrganizationRepository organizations;
    private final JdbcClient jdbc;
    private final TransactionOperations transactions;
    private final Clock clock;

    DeletedEventPurge(
            EventRepository events,
            OrganizationRepository organizations,
            JdbcClient jdbc,
            TransactionOperations transactions,
            Clock clock) {
        this.events = events;
        this.organizations = organizations;
        this.jdbc = jdbc;
        this.transactions = transactions;
        this.clock = clock;
    }

    @Scheduled(initialDelayString = "PT30M", fixedDelayString = "P1D")
    public void run() {
        var deletedBefore = clock.instant().minus(Event.DELETION_GRACE);
        int purged = 0;
        for (var id : events.findIdsDeletedBefore(deletedBefore)) {
            try {
                transactions.executeWithoutResult(status -> purge(id, Timestamp.from(deletedBefore)));
                purged++;
            } catch (DataAccessException e) {
                log.error(
                        "Deleted event {} could not be purged: {}",
                        id,
                        e.getMostSpecificCause().getMessage());
            }
        }
        log.info("Deleted events purged for good: {}", purged);
    }

    private void purge(UUID id, Timestamp deletedBefore) {
        // Read again under the lock: it may have been restored meanwhile.
        var found = jdbc.sql(
                        "select owner_account_id, league_id from event where id = ? and deleted_at <= ? for update")
                .params(id, deletedBefore)
                .query((rs, n) -> new Found(rs.getObject(1, UUID.class), rs.getObject(2, UUID.class)))
                .optional();
        if (found.isEmpty()) {
            return;
        }
        var people = jdbc.sql("select distinct person_id from participant where event_id = ?")
                .param(id)
                .query(UUID.class)
                .list();
        // The accounts let in by QR, but those that went on to another phase.
        jdbc.sql("""
                        delete from account a where a.temporary
                        and exists (select 1 from temporary_access t where t.account_id = a.id and t.event_id = :event)
                        and not exists (
                            select 1 from temporary_access t where t.account_id = a.id and t.event_id <> :event)""").param("event", id).update();
        FIRST.forEach(table -> jdbc.sql("delete from " + table + " where event_id = ?")
                .param(id)
                .update());
        jdbc.sql("delete from event where id = ?").param(id).update();
        if (!people.isEmpty()) {
            jdbc.sql("""
                            delete from person where id in (:ids)
                            and not exists (select 1 from participant p where p.person_id = person.id)""").param("ids", people).update();
        }
        jdbc.sql("delete from league where id = ? and not exists (select 1 from event where league_id = league.id)")
                .param(found.get().league())
                .update();
        organizations.deleteOfOwnerWithoutEvents(found.get().owner());
    }

    private record Found(UUID owner, UUID league) {}
}
