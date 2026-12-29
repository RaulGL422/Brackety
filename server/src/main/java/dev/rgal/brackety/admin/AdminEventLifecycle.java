package dev.rgal.brackety.admin;

import dev.rgal.brackety.admin.dto.AdminEventDtos.EventChange;
import dev.rgal.brackety.auth.account.Account;
import dev.rgal.brackety.auth.account.AccountRepository;
import dev.rgal.brackety.auth.account.ProfileRepository;
import dev.rgal.brackety.auth.account.ProfileType;
import dev.rgal.brackety.auth.admin.AdminAuditLog;
import dev.rgal.brackety.event.EventException;
import dev.rgal.brackety.event.EventKind;
import dev.rgal.brackety.event.EventLifecycle;
import dev.rgal.brackety.event.EventRepository;
import dev.rgal.brackety.league.LeagueRepository;
import dev.rgal.brackety.scoreboard.MatchPause;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/** Blocking, deleting and correcting an event, each one audited with its reason. */
@Service
class AdminEventLifecycle {

    private static final Logger log = LoggerFactory.getLogger(AdminEventLifecycle.class);

    private final EventLifecycle lifecycle;
    private final MatchPause matchPause;
    private final EventRepository events;
    private final LeagueRepository leagues;
    private final AccountRepository accounts;
    private final ProfileRepository profiles;
    private final AdminAuditLog audit;

    AdminEventLifecycle(
            EventLifecycle lifecycle,
            MatchPause matchPause,
            EventRepository events,
            LeagueRepository leagues,
            AccountRepository accounts,
            ProfileRepository profiles,
            AdminAuditLog audit) {
        this.lifecycle = lifecycle;
        this.matchPause = matchPause;
        this.events = events;
        this.leagues = leagues;
        this.accounts = accounts;
        this.profiles = profiles;
        this.audit = audit;
    }

    /** The matches it caught in progress, with their clocks stopped. */
    @Transactional
    public List<UUID> block(UUID eventId, String reason) {
        var paused = matchPause.pauseAll(eventId);
        if (lifecycle.block(eventId)) {
            audit.eventBlocked(eventId, reason.strip());
            log.info("Superadmin blocked event {}", eventId);
        }
        return paused;
    }

    @Transactional
    public void unblock(UUID eventId, String reason) {
        if (lifecycle.unblock(eventId)) {
            audit.eventUnblocked(eventId, reason.strip());
            log.info("Superadmin unblocked event {}", eventId);
        }
    }

    @Transactional
    public LocalDate delete(UUID eventId, String reason) {
        var deletesOn = lifecycle.delete(eventId);
        audit.eventDeleted(eventId, reason.strip());
        log.info("Superadmin deleted event {}", eventId);
        return deletesOn;
    }

    @Transactional
    public void restore(UUID eventId, String reason) {
        lifecycle.restore(eventId);
        audit.eventRestored(eventId, reason.strip());
        log.info("Superadmin restored event {}", eventId);
    }

    /** The owner changes for the whole league: every phase of it goes to the new club. */
    @Transactional
    public void change(UUID eventId, EventChange change) {
        var event = events.findById(eventId).orElseThrow(EventException::notFound);
        var what = new ArrayList<String>();
        if (!event.getName().equals(change.name().strip())) {
            what.add("name");
        }
        if (!event.getEventDate().equals(change.date())) {
            what.add("date " + event.getEventDate() + " to " + change.date());
        }
        var previous = event.getOwnerAccountId();
        var newOwner = !previous.equals(change.ownerAccountId());
        if (newOwner) {
            what.add("owner " + previous + " to " + change.ownerAccountId());
        }
        if (what.isEmpty()) {
            return;
        }
        // A competition is a league of one phase, and «Mis eventos» shows the league's name.
        if (event.getKind() == EventKind.COMPETITION) {
            leagues.findById(event.getLeagueId())
                    .orElseThrow()
                    .rename(change.name().strip());
        }
        lifecycle.update(eventId, change.name(), change.date());
        if (newOwner) {
            requireClub(change.ownerAccountId());
            leagues.findById(event.getLeagueId()).orElseThrow().changeOwner(change.ownerAccountId());
            lifecycle.changeOwner(event.getLeagueId(), change.ownerAccountId());
        }
        // Which fields apart from the names: those may be of a person.
        audit.eventChanged(
                eventId, String.join(", ", what) + ": " + change.reason().strip());
        log.info("Superadmin changed event {}", eventId);
    }

    private void requireClub(UUID accountId) {
        accounts.lockById(accountId)
                .filter(Account::isActive)
                .filter(a -> !a.isSuspended())
                .orElseThrow(() -> EventException.invalid("The account cannot own events."));
        if (profiles.findByAccountId(accountId).stream().noneMatch(p -> p.getType() == ProfileType.CLUB)) {
            throw EventException.invalid("The account has no Club profile.");
        }
    }
}
