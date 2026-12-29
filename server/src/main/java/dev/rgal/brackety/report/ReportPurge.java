package dev.rgal.brackety.report;

import java.time.Clock;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

/** A report is kept for a year after it is closed; one never closed, for two after it was sent (Raul, 2026-12-29). */
@Component
class ReportPurge {

    private static final Logger log = LoggerFactory.getLogger(ReportPurge.class);

    private final ReportRepository reports;
    private final Clock clock;

    ReportPurge(ReportRepository reports, Clock clock) {
        this.reports = reports;
        this.clock = clock;
    }

    @Scheduled(initialDelayString = "PT30M", fixedDelayString = "P1D")
    @Transactional
    public void purge() {
        var now = clock.instant().atZone(clock.getZone());
        log.info(
                "Reports purged: {}",
                reports.deleteOld(
                        now.minusYears(1).toInstant(), now.minusYears(2).toInstant()));
    }
}
