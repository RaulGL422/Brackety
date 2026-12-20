package dev.rgal.brackety.league;

import dev.rgal.brackety.auth.RequiresVerifiedEmail;
import dev.rgal.brackety.common.CurrentAccount;
import dev.rgal.brackety.event.sport.SportCatalog;
import dev.rgal.brackety.league.dto.LeagueDtos.DisciplineResponse;
import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import java.util.List;
import org.springframework.http.HttpStatus;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

/** What a new event is made of; the assistant creates it (docs/producto/asistente-eventos.md). */
@RestController
@RequestMapping("/api/v1/events")
@RequiresVerifiedEmail
class NewEventController {

    private final SportCatalog sports;

    NewEventController(SportCatalog sports) {
        this.sports = sports;
    }

    /** The sports to pick from (official and the club's own), whose name contains {@code q}. */
    @GetMapping("/disciplines")
    List<DisciplineResponse> disciplines(@AuthenticationPrincipal Jwt jwt, @RequestParam(required = false) String q) {
        return sports.visibleTo(CurrentAccount.id(jwt), q).stream()
                .map(DisciplineResponse::of)
                .toList();
    }

    /** «Crear deporte»: a sport only this club sees, starting from the general rules. */
    @PostMapping("/disciplines")
    @ResponseStatus(HttpStatus.CREATED)
    DisciplineResponse createDiscipline(@AuthenticationPrincipal Jwt jwt, @Valid @RequestBody NewSportRequest request) {
        return DisciplineResponse.of(sports.create(CurrentAccount.id(jwt), request.name()));
    }

    record NewSportRequest(
            @NotBlank @Size(min = 2, max = 60) String name) {}
}
