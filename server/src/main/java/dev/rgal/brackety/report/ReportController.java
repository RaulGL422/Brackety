package dev.rgal.brackety.report;

import dev.rgal.brackety.common.CurrentAccount;
import dev.rgal.brackety.report.dto.ReportRequest;
import dev.rgal.brackety.report.dto.ReportView;
import jakarta.validation.Valid;
import java.util.List;
import org.springframework.http.HttpStatus;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/v1/reports")
class ReportController {

    private final ReportService reports;

    ReportController(ReportService reports) {
        this.reports = reports;
    }

    @GetMapping
    List<ReportView> mine(@AuthenticationPrincipal Jwt jwt) {
        return reports.mine(CurrentAccount.id(jwt));
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    void create(@AuthenticationPrincipal Jwt jwt, @Valid @RequestBody ReportRequest request) {
        reports.create(CurrentAccount.id(jwt), request);
    }
}
