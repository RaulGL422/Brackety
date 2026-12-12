package dev.rgal.brackety.league;

import dev.rgal.brackety.auth.RequiresVerifiedEmail;
import dev.rgal.brackety.event.sport.SportCatalog;
import dev.rgal.brackety.league.dto.LeagueDtos.DisciplineResponse;
import java.util.List;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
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

    /** The sports to pick from, and which have a scoreboard today. */
    @GetMapping("/disciplines")
    List<DisciplineResponse> disciplines() {
        return sports.latest().stream().map(DisciplineResponse::of).toList();
    }
}
