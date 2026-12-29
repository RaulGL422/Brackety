package dev.rgal.brackety.admin;

import dev.rgal.brackety.admin.dto.AdminReportDtos.ReportPage;
import dev.rgal.brackety.admin.dto.AdminReportDtos.ReviewRequest;
import dev.rgal.brackety.report.ReportStatus;
import jakarta.validation.Valid;
import java.util.UUID;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

// Under /api/v1/admin: Cloudflare Access and the superadmin token, as the rest of the superadmin API.
@RestController
@RequestMapping("/api/v1/admin/reports")
class AdminReportController {

    private final AdminReportService reports;

    AdminReportController(AdminReportService reports) {
        this.reports = reports;
    }

    @GetMapping
    ReportPage list(
            @RequestParam(required = false) ReportStatus status,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        return reports.list(status, page, size);
    }

    @PutMapping("/{reportId}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    void review(@PathVariable UUID reportId, @Valid @RequestBody ReviewRequest request) {
        reports.review(reportId, request.status(), request.notes());
    }
}
