package dev.rgal.brackety.event;

import jakarta.persistence.EntityManager;
import java.time.Clock;
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.time.format.FormatStyle;
import java.util.List;
import java.util.UUID;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/**
 * What only the superadmin does to an event as a whole: holding it (its staff only looks), deleting it (hidden at
 * once, gone for good after the grace) and handing it to another club. The callers audit it with its reason.
 */
@Service
public class EventLifecycle {

    private final EventRepository events;
    private final EventStaffRepository staff;
    private final EventAccess access;
    private final EventOrganizationRepository eventOrganizations;
    private final OrganizationRepository organizations;
    private final OwnerEmails emails;
    private final JdbcClient jdbc;
    private final EntityManager entities;
    private final Clock clock;

    EventLifecycle(
            EventRepository events,
            EventStaffRepository staff,
            EventAccess access,
            EventOrganizationRepository eventOrganizations,
            OrganizationRepository organizations,
            OwnerEmails emails,
            JdbcClient jdbc,
            EntityManager entities,
            Clock clock) {
        this.events = events;
        this.staff = staff;
        this.access = access;
        this.eventOrganizations = eventOrganizations;
        this.organizations = organizations;
        this.emails = emails;
        this.jdbc = jdbc;
        this.entities = entities;
        this.clock = clock;
    }

    /** False if it already was: nothing changes and nobody is told again. */
    @Transactional
    public boolean block(UUID eventId) {
        var event = lock(eventId);
        if (event.isBlocked()) {
            return false;
        }
        event.block(clock.instant());
        emails.send(event, "email.event-blocked");
        return true;
    }

    /** False if it was not blocked. */
    @Transactional
    public boolean unblock(UUID eventId) {
        var event = lock(eventId);
        if (!event.isBlocked()) {
            return false;
        }
        event.unblock();
        emails.send(event, "email.event-unblocked");
        return true;
    }

    /** The day it goes for good. */
    @Transactional
    public LocalDate delete(UUID eventId) {
        var event = lock(eventId);
        event.markDeleted(clock.instant());
        var deletesOn = event.deletesOn(clock.getZone());
        emails.sendWithoutLink(
                event,
                "email.event-deleted",
                locale -> DateTimeFormatter.ofLocalizedDate(FormatStyle.LONG)
                        .withLocale(locale)
                        .format(deletesOn));
        return deletesOn;
    }

    /** Refused if its club deleted its account or made another phase with its number. */
    @Transactional
    public void restore(UUID eventId) {
        var event = events.lockEvenDeleted(eventId)
                .filter(e -> e.deletesOn(clock.getZone()) != null)
                .orElseThrow(EventException::notFound);
        if (!events.isOwnerActive(eventId)) {
            throw EventException.conflict("OWNER_DELETED", "Its owner's account is deleted.");
        }
        if (events.existsByLeagueIdAndPhaseNumber(event.getLeagueId(), event.getPhaseNumber())) {
            throw EventException.conflict("PHASE_TAKEN", "The league already has another phase with its number.");
        }
        event.restore();
        emails.send(event, "email.event-restored");
    }

    @Transactional
    public void update(UUID eventId, String name, LocalDate date) {
        var event = lock(eventId);
        // The date sets every participant's age, and so the category their group was made for.
        if (!date.equals(event.getEventDate()) && events.hasGroupsOrTeams(eventId)) {
            throw EventException.dateLocked();
        }
        events.reschedule(eventId, name.strip(), date);
    }

    /**
     * Every phase of the league goes together, deleted ones too: a league has one club. The previous owner leaves
     * them, unless they also help in one.
     */
    @Transactional
    public void changeOwner(UUID leagueId, UUID newOwner) {
        var phases = events.lockLeagueEvenDeleted(leagueId);
        var previous = phases.getFirst().getOwnerAccountId();
        events.changeOwner(leagueId, newOwner);
        phases.forEach(event -> handOver(event.getId(), previous, newOwner));
        organizations.flush();
        organizations.deleteOfOwnerWithoutEvents(previous);
    }

    private void handOver(UUID eventId, UUID previous, UUID newOwner) {
        staff.deleteAll(staff.findByEventIdAndRole(eventId, EventRole.CLUB));
        staff.save(new EventStaff(eventId, newOwner, EventRole.CLUB));
        staff.flush();
        if (staff.findByEventIdAndAccountId(eventId, previous).isEmpty()) {
            access.clearPermissions(eventId, previous);
            releaseMats(eventId, previous);
        }
        // The club runs no mat: the settings refuse it.
        releaseMats(eventId, newOwner);
        // Whoever made the QR accesses must stay while they do, and the previous owner may delete their account.
        jdbc.sql("update temporary_access set created_by = ? where event_id = ? and created_by = ?")
                .params(newOwner, eventId, previous)
                .update();
        List<EventOrganization> clubs = eventOrganizations.findWithOrganizationByEventId(eventId);
        clubs.forEach(c -> c.link(organizations.named(newOwner, c.getName(), c.getShortName(), clock.instant())));
    }

    private void releaseMats(UUID eventId, UUID account) {
        jdbc.sql("update mat set mat_manager_account_id = null where event_id = ? and mat_manager_account_id = ?")
                .params(eventId, account)
                .update();
    }

    private Event lock(UUID eventId) {
        var event = events.lockById(eventId).orElseThrow(EventException::notFound);
        // As it is now: the callers read it before, and another change may have held the row meanwhile.
        entities.refresh(event);
        return event;
    }
}
