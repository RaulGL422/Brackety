package dev.rgal.brackety.setup;

import dev.rgal.brackety.auth.RequiresVerifiedEmail;
import dev.rgal.brackety.common.CurrentAccount;
import dev.rgal.brackety.league.dto.LeagueDtos.PhaseResponse;
import dev.rgal.brackety.setup.SetupDtos.EventSetupRequest;
import dev.rgal.brackety.setup.SetupDtos.PrepareRequest;
import dev.rgal.brackety.setup.SetupDtos.SetupResponse;
import jakarta.validation.Valid;
import java.util.UUID;
import org.springframework.http.HttpStatus;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

/** The creation assistant's two ends (docs/producto/asistente-eventos.md): a new event and a league's next phase. */
@RestController
@RequestMapping("/api/v1/events")
@RequiresVerifiedEmail
class SetupController {

    private final EventSetupService setup;
    private final PhasePreparation phases;

    SetupController(EventSetupService setup, PhasePreparation phases) {
        this.setup = setup;
        this.phases = phases;
    }

    /** Any signed-in account; it becomes the event's club. */
    @PostMapping("/setup")
    @ResponseStatus(HttpStatus.CREATED)
    SetupResponse create(@Valid @RequestBody EventSetupRequest request, @AuthenticationPrincipal Jwt jwt) {
        return setup.create(CurrentAccount.id(jwt), request);
    }

    /** Only the club of a phase of the league. */
    @PostMapping("/{eventId}/league/phases")
    @ResponseStatus(HttpStatus.CREATED)
    PhaseResponse prepare(
            @PathVariable UUID eventId, @Valid @RequestBody PrepareRequest request, @AuthenticationPrincipal Jwt jwt) {
        return phases.prepare(eventId, CurrentAccount.id(jwt), request);
    }
}
