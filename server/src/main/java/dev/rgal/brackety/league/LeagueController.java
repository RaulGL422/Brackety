package dev.rgal.brackety.league;

import dev.rgal.brackety.auth.RequiresVerifiedEmail;
import dev.rgal.brackety.common.CurrentAccount;
import dev.rgal.brackety.league.dto.LeagueDtos.Candidate;
import dev.rgal.brackety.league.dto.LeagueDtos.LeagueRequest;
import dev.rgal.brackety.league.dto.LeagueDtos.LeagueResponse;
import dev.rgal.brackety.league.dto.LeagueDtos.ReenrolRequest;
import dev.rgal.brackety.league.dto.LeagueDtos.ReenrolResponse;
import jakarta.validation.Valid;
import java.util.List;
import java.util.UUID;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/v1/events/{eventId}/league")
@RequiresVerifiedEmail
class LeagueController {

    private final LeagueService leagues;

    LeagueController(LeagueService leagues) {
        this.leagues = leagues;
    }

    @GetMapping
    LeagueResponse league(@PathVariable UUID eventId, @AuthenticationPrincipal Jwt jwt) {
        return leagues.league(eventId, CurrentAccount.id(jwt));
    }

    @PutMapping
    LeagueResponse update(
            @PathVariable UUID eventId, @Valid @RequestBody LeagueRequest request, @AuthenticationPrincipal Jwt jwt) {
        return leagues.update(eventId, CurrentAccount.id(jwt), request);
    }

    record CloseRequest(boolean closed) {}

    /** «Cerrar la liga» (or open it again): only moves it to «Finalizados». A new phase: setup.PhasePreparation. */
    @PostMapping("/close")
    LeagueResponse close(
            @PathVariable UUID eventId, @RequestBody CloseRequest request, @AuthenticationPrincipal Jwt jwt) {
        return leagues.close(eventId, CurrentAccount.id(jwt), request.closed());
    }

    @GetMapping("/candidates")
    List<Candidate> candidates(
            @PathVariable UUID eventId,
            @RequestParam(defaultValue = "false") boolean forNext,
            @AuthenticationPrincipal Jwt jwt) {
        return leagues.candidates(eventId, CurrentAccount.id(jwt), forNext);
    }

    @PostMapping("/reenrol")
    ReenrolResponse reenrol(
            @PathVariable UUID eventId, @Valid @RequestBody ReenrolRequest request, @AuthenticationPrincipal Jwt jwt) {
        return leagues.reenrol(eventId, CurrentAccount.id(jwt), request);
    }
}
