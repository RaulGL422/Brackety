package dev.rgal.brackety.ranking;

import dev.rgal.brackety.auth.RequiresVerifiedEmail;
import dev.rgal.brackety.common.CurrentAccount;
import dev.rgal.brackety.ranking.dto.LeaguePrize;
import java.util.List;
import java.util.UUID;
import org.springframework.http.HttpStatus;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/v1/events/{eventId}/league/prizes")
@RequiresVerifiedEmail
class LeaguePrizeController {

    private final LeaguePrizeService prizes;

    LeaguePrizeController(LeaguePrizeService prizes) {
        this.prizes = prizes;
    }

    @GetMapping
    List<LeaguePrize> prizes(@PathVariable UUID eventId, @AuthenticationPrincipal Jwt jwt) {
        return prizes.prizes(eventId, CurrentAccount.id(jwt));
    }

    record Delivered(boolean delivered) {}

    /** Idempotent: the device without network sends it again when the server answers. */
    @PutMapping("/{categoryName}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    void deliver(
            @PathVariable UUID eventId,
            @PathVariable String categoryName,
            @RequestBody Delivered body,
            @AuthenticationPrincipal Jwt jwt) {
        prizes.deliver(eventId, categoryName, CurrentAccount.id(jwt), body.delivered());
    }
}
