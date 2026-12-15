package dev.rgal.brackety.admin;

import dev.rgal.brackety.auth.admin.AdminAuditLog;
import dev.rgal.brackety.eventpackage.EventPackageService;
import dev.rgal.brackety.eventpackage.EventPackageService.TemplateImport;
import java.time.LocalDate;
import java.util.UUID;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.http.MediaType;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

/**
 * The superadmin gives a club a ready event from a package (.brackety or .zip), with nobody in it. {@code dryRun}
 * first says what the file brings; there the account, name and date may be missing.
 */
@RestController
class AdminEventImportController {

    private final EventPackageService packages;
    private final AdminAuditLog audit;

    AdminEventImportController(EventPackageService packages, AdminAuditLog audit) {
        this.packages = packages;
        this.audit = audit;
    }

    @PostMapping(path = "/api/v1/admin/events/import", consumes = MediaType.APPLICATION_OCTET_STREAM_VALUE)
    TemplateImport importEvent(
            @RequestParam(required = false) UUID accountId,
            @RequestParam(required = false) String name,
            @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate date,
            @RequestParam(defaultValue = "false") boolean dryRun,
            @RequestBody byte[] file) {
        var result = packages.importTemplate(file, accountId, name, date, dryRun);
        if (!dryRun) {
            audit.control(result.eventId(), "event imported from a package for account " + accountId);
        }
        return result;
    }
}
