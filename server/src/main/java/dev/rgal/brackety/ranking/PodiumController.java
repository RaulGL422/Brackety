package dev.rgal.brackety.ranking;

import dev.rgal.brackety.auth.RequiresVerifiedEmail;
import dev.rgal.brackety.common.CurrentAccount;
import dev.rgal.brackety.ranking.dto.GroupResult;
import dev.rgal.brackety.ranking.dto.Podium;
import java.util.List;
import java.util.UUID;
import org.springframework.http.HttpStatus;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequiresVerifiedEmail
class PodiumController {

    private final PodiumService podiums;

    PodiumController(PodiumService podiums) {
        this.podiums = podiums;
    }

    @GetMapping("/api/v1/events/{eventId}/podiums")
    List<Podium> podiums(@PathVariable UUID eventId, @AuthenticationPrincipal Jwt jwt) {
        return podiums.podiums(eventId, CurrentAccount.id(jwt));
    }

    /** Idempotent: the device without network sends it again when the server answers. */
    @PostMapping("/api/v1/events/{eventId}/podiums/{groupId}/delivered")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    void deliver(
            @PathVariable UUID eventId,
            @PathVariable UUID groupId,
            @RequestBody Delivered body,
            @AuthenticationPrincipal Jwt jwt) {
        podiums.deliver(eventId, groupId, CurrentAccount.id(jwt), body.delivered());
    }

    record Delivered(boolean delivered) {}

    @GetMapping("/api/v1/events/{eventId}/group-results")
    List<GroupResult> results(@PathVariable UUID eventId, @AuthenticationPrincipal Jwt jwt) {
        return podiums.results(eventId, CurrentAccount.id(jwt));
    }
}
