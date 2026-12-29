package dev.rgal.brackety.report;

import dev.rgal.brackety.auth.AuthException;
import dev.rgal.brackety.auth.account.AccountRepository;
import dev.rgal.brackety.event.EventAccess;
import dev.rgal.brackety.event.EventException;
import dev.rgal.brackety.report.dto.ReportRequest;
import dev.rgal.brackety.report.dto.ReportView;
import java.time.Clock;
import java.time.Duration;
import java.util.List;
import java.util.UUID;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/** Reports of the users: whoever is signed in, also by QR, tells the superadmin and follows how it goes. */
@Service
public class ReportService {

    /** Each one emails the superadmin: an account cannot flood that inbox. */
    static final int MAX_PER_DAY = 10;

    static final int LISTED = 50;

    private final ReportRepository reports;
    private final AccountRepository accounts;
    private final EventAccess access;
    private final ReportEmails emails;
    private final JdbcClient jdbc;
    private final Clock clock;

    ReportService(
            ReportRepository reports,
            AccountRepository accounts,
            EventAccess access,
            ReportEmails emails,
            JdbcClient jdbc,
            Clock clock) {
        this.reports = reports;
        this.accounts = accounts;
        this.access = access;
        this.emails = emails;
        this.jdbc = jdbc;
        this.clock = clock;
    }

    @Transactional
    void create(UUID accountId, ReportRequest request) {
        checkEvent(accountId, request);
        // The row lock queues the requests of one account, so two at once cannot both be the last allowed.
        accounts.lockById(accountId).orElseThrow(AuthException::invalidSession);
        var now = clock.instant();
        if (reports.countByAccountIdAndCreatedAtAfter(accountId, now.minus(Duration.ofDays(1))) >= MAX_PER_DAY) {
            throw EventException.conflict("TOO_MANY_REPORTS", "At most " + MAX_PER_DAY + " reports a day.");
        }
        reports.save(new Report(
                request.type(),
                request.reason().strip(),
                request.description().strip(),
                accountId,
                request.eventId(),
                now));
        emails.created(request.type());
    }

    /** The account's latest ones, newest first. */
    @Transactional(readOnly = true)
    List<ReportView> mine(UUID accountId) {
        return jdbc.sql("""
                        select r.id, r.type, r.reason, r.description, e.name as event_name, r.status, r.created_at
                        from report r left join event e on e.id = r.event_id
                        where r.account_id = ? order by r.created_at desc limit ?""")
                .params(accountId, LISTED)
                .query((rs, n) -> new ReportView(
                        rs.getObject("id", UUID.class),
                        ReportType.valueOf(rs.getString("type")),
                        rs.getString("reason"),
                        rs.getString("description"),
                        rs.getString("event_name"),
                        ReportStatus.valueOf(rs.getString("status")),
                        rs.getTimestamp("created_at").toInstant()))
                .list();
    }

    /** By the superadmin; returns the status it had. */
    @Transactional
    public ReportStatus review(UUID reportId, ReportStatus status, String notes) {
        var report = reports.findById(reportId).orElseThrow(EventException::notFound);
        var before = report.getStatus();
        report.review(status, notes, clock.instant());
        return before;
    }

    // Someone without a role in the event gets a 404: a report does not reveal that it exists.
    private void checkEvent(UUID accountId, ReportRequest request) {
        if ((request.type() == ReportType.EVENT) != (request.eventId() != null)) {
            throw EventException.invalid("eventId goes with EVENT and only with it.");
        }
        if (request.eventId() != null
                && access.roles(request.eventId(), accountId).isEmpty()) {
            throw EventException.notFound();
        }
    }
}
