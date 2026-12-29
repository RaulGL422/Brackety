package dev.rgal.brackety.event;

import dev.rgal.brackety.event.EventPhaseChange.Action;
import java.time.Clock;
import java.time.LocalDate;
import java.time.ZoneId;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

/**
 * Nobody pressed "Finish" (F1-7, Raul 2026-11-18): the day after, a phase with no matches left finishes by itself and
 * the club gets an email. With matches left it stays open and the club is told once.
 */
@Component
class PhaseAutoClose {

    private final EventRepository events;
    private final EventPhase phase;
    private final OwnerEmails emails;
    private final Clock clock;
    private final ZoneId zone;

    PhaseAutoClose(
            EventRepository events,
            EventPhase phase,
            OwnerEmails emails,
            Clock clock,
            @Value("${brackety.time-zone}") String zone) {
        this.events = events;
        this.phase = phase;
        this.emails = emails;
        this.clock = clock;
        this.zone = ZoneId.of(zone);
    }

    @Scheduled(cron = "0 5 0 * * *", zone = "${brackety.time-zone}")
    @Transactional
    void run() {
        for (var event : events.findOpenBefore(LocalDate.now(clock.withZone(zone)))) {
            if (events.hasMatchInProgressOrReview(event.getId()) || events.countPendingMatches(event.getId()) > 0) {
                if (event.autoCloseWarned(clock.instant())) {
                    emails.send(event, "email.phase-not-closed", events.countPendingMatches(event.getId()));
                }
            } else {
                phase.close(event, Action.AUTO_FINISH, null);
                emails.send(event, "email.phase-closed");
            }
        }
    }
}
