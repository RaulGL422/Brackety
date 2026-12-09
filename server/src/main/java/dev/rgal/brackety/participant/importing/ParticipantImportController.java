package dev.rgal.brackety.participant.importing;

import dev.rgal.brackety.auth.RequiresVerifiedEmail;
import dev.rgal.brackety.common.CurrentAccount;
import dev.rgal.brackety.participant.importing.dto.CheckedRow;
import dev.rgal.brackety.participant.importing.dto.ImportRequest;
import dev.rgal.brackety.participant.importing.dto.ImportResult;
import jakarta.validation.Valid;
import java.util.List;
import java.util.UUID;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/v1/events/{eventId}/participants/import")
@RequiresVerifiedEmail
class ParticipantImportController {

    private final ParticipantImportService imports;

    ParticipantImportController(ParticipantImportService imports) {
        this.imports = imports;
    }

    /** Checks the rows the app read from the CSV, and again after the club edits them. */
    @PostMapping("/check")
    List<CheckedRow> check(
            @PathVariable UUID eventId, @Valid @RequestBody ImportRequest request, @AuthenticationPrincipal Jwt jwt) {
        return imports.check(eventId, CurrentAccount.id(jwt), request.rows());
    }

    /** 201 with every participant registered, or 422 with the rows that stop it and nothing saved. */
    @PostMapping
    ResponseEntity<ImportResult> register(
            @PathVariable UUID eventId, @Valid @RequestBody ImportRequest request, @AuthenticationPrincipal Jwt jwt) {
        var result = imports.register(eventId, CurrentAccount.id(jwt), request);
        var status = result.registered() > 0 ? HttpStatus.CREATED : HttpStatus.UNPROCESSABLE_CONTENT;
        return ResponseEntity.status(status).body(result);
    }
}
