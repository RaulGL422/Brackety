package dev.rgal.brackety.admin;

import dev.rgal.brackety.admin.dto.AdminReportDtos.ReportPage;
import dev.rgal.brackety.admin.dto.AdminReportDtos.ReportRow;
import dev.rgal.brackety.auth.admin.AdminAuditLog;
import dev.rgal.brackety.event.EventException;
import dev.rgal.brackety.report.ReportService;
import dev.rgal.brackety.report.ReportStatus;
import dev.rgal.brackety.report.ReportType;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.UUID;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/** The users' reports: read them all, take one on and close it (audited). */
@Service
class AdminReportService {

    private static final String WHERE = " where :status = '' or r.status = :status";

    private final JdbcClient jdbc;
    private final ReportService reports;
    private final AdminAuditLog audit;

    AdminReportService(JdbcClient jdbc, ReportService reports, AdminAuditLog audit) {
        this.jdbc = jdbc;
        this.reports = reports;
        this.audit = audit;
    }

    /** Newest first; a null {@code status} is all of them. */
    @Transactional(readOnly = true)
    public ReportPage list(ReportStatus status, int page, int size) {
        if (page < 0 || size < 1 || size > AdminEventService.MAX_PAGE_SIZE) {
            throw EventException.invalid("page from 0, size from 1 to " + AdminEventService.MAX_PAGE_SIZE + ".");
        }
        var wanted = status == null ? "" : status.name();
        // The sign-in of someone let in by QR says nothing: the name the club typed does.
        var rows = jdbc.sql("""
                        select r.*, e.name as event_name,
                               coalesce((select t.name from temporary_access t where t.account_id = a.id
                                         order by t.created_at desc limit 1), a.email) as author
                        from report r
                        left join account a on a.id = r.account_id
                        left join event e on e.id = r.event_id""" + WHERE + " order by r.created_at desc, r.id limit :size offset :offset")
                .param("status", wanted)
                .param("size", size)
                .param("offset", (long) page * size)
                .query(AdminReportService::row)
                .list();
        var total = jdbc.sql("select count(*) from report r" + WHERE)
                .param("status", wanted)
                .query(Long.class)
                .single();
        return new ReportPage(rows, page, size, total);
    }

    @Transactional
    public void review(UUID reportId, ReportStatus status, String notes) {
        var before = reports.review(reportId, status, notes.strip());
        // Without the notes: they may name someone, and the audit outlives the report.
        audit.reportReviewed(reportId, before + " -> " + status);
    }

    private static ReportRow row(ResultSet rs, int n) throws SQLException {
        var closedAt = rs.getTimestamp("closed_at");
        return new ReportRow(
                rs.getObject("id", UUID.class),
                ReportType.valueOf(rs.getString("type")),
                rs.getString("reason"),
                rs.getString("description"),
                rs.getString("author"),
                rs.getString("event_name"),
                ReportStatus.valueOf(rs.getString("status")),
                rs.getString("notes"),
                rs.getTimestamp("created_at").toInstant(),
                closedAt == null ? null : closedAt.toInstant());
    }
}
