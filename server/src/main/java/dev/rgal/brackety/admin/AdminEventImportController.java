package dev.rgal.brackety.admin;

import dev.rgal.brackety.auth.admin.AdminAuditLog;
import dev.rgal.brackety.eventpackage.EventPackageService;
import java.time.LocalDate;
import java.util.UUID;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.http.MediaType;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

/** The superadmin gives a club a ready event from a package (.brackety or .zip), with nobody in it. */
@RestController
class AdminEventImportController {

    record Imported(UUID eventId) {}

    private final EventPackageService packages;
    private final AdminAuditLog audit;

    AdminEventImportController(EventPackageService packages, AdminAuditLog audit) {
        this.packages = packages;
        this.audit = audit;
    }

    @PostMapping(path = "/api/v1/admin/events/import", consumes = MediaType.APPLICATION_OCTET_STREAM_VALUE)
    Imported importEvent(
            @RequestParam UUID accountId,
            @RequestParam String name,
            @RequestParam @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate date,
            @RequestBody byte[] file) {
        var eventId = packages.importTemplate(file, accountId, name.strip(), date);
        audit.control(eventId, "event imported from a package for account " + accountId);
        return new Imported(eventId);
    }
}
