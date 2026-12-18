package dev.rgal.brackety.ranking;

import dev.rgal.brackety.auth.RequiresVerifiedEmail;
import dev.rgal.brackety.common.CurrentAccount;
import dev.rgal.brackety.ranking.GroupRemarks.Kind;
import dev.rgal.brackety.ranking.dto.GroupRemark;
import dev.rgal.brackety.ranking.dto.GroupStandings;
import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotEmpty;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import java.util.List;
import java.util.UUID;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

/**
 * A group's places counting every test, the mat manager's choice for a tie nothing settles (Trofeo de Navidad), and the
 * warnings and notes away from any match.
 */
@RestController
@RequestMapping("/api/v1/events/{eventId}/groups/{groupId}")
@RequiresVerifiedEmail
class GroupStandingsController {

    private final GroupStandingsService standings;
    private final GroupRemarkService remarks;

    GroupStandingsController(GroupStandingsService standings, GroupRemarkService remarks) {
        this.standings = standings;
        this.remarks = remarks;
    }

    @GetMapping("/standings")
    GroupStandings standings(@PathVariable UUID eventId, @PathVariable UUID groupId, @AuthenticationPrincipal Jwt jwt) {
        return standings.standings(eventId, groupId, CurrentAccount.id(jwt));
    }

    /** {@code order}: the tied competitors, best first. */
    record TiebreakRequest(@NotEmpty @Size(max = 8) List<@NotNull UUID> order) {}

    @PutMapping("/tiebreak")
    GroupStandings tiebreak(
            @PathVariable UUID eventId,
            @PathVariable UUID groupId,
            @Valid @RequestBody TiebreakRequest request,
            @AuthenticationPrincipal Jwt jwt) {
        return standings.decide(eventId, groupId, CurrentAccount.id(jwt), request.order());
    }

    /** The tied ones fight a tiebreak match each (Ajustes, «Podios y empates»: «Combate de desempate»). */
    @PostMapping("/tiebreak-matches")
    GroupStandings tiebreakMatches(
            @PathVariable UUID eventId, @PathVariable UUID groupId, @AuthenticationPrincipal Jwt jwt) {
        return standings.addTiebreak(eventId, groupId, CurrentAccount.id(jwt));
    }

    @GetMapping("/remarks")
    List<GroupRemark> remarks(
            @PathVariable UUID eventId, @PathVariable UUID groupId, @AuthenticationPrincipal Jwt jwt) {
        return remarks.list(eventId, groupId, CurrentAccount.id(jwt));
    }

    /** {@code id}: the app's, so a retry adds nothing. {@code text}: the reason of a warning, or the note. */
    record RemarkRequest(
            @NotNull UUID id,
            @NotNull UUID competitorId,
            @NotNull Kind kind,
            @NotBlank @Size(max = 200) String text) {}

    @PostMapping("/remarks")
    List<GroupRemark> addRemark(
            @PathVariable UUID eventId,
            @PathVariable UUID groupId,
            @Valid @RequestBody RemarkRequest request,
            @AuthenticationPrincipal Jwt jwt) {
        return remarks.add(
                eventId,
                groupId,
                CurrentAccount.id(jwt),
                request.id(),
                request.competitorId(),
                request.kind(),
                request.text());
    }

    @DeleteMapping("/remarks/{remarkId}")
    List<GroupRemark> removeRemark(
            @PathVariable UUID eventId,
            @PathVariable UUID groupId,
            @PathVariable UUID remarkId,
            @AuthenticationPrincipal Jwt jwt) {
        return remarks.remove(eventId, groupId, remarkId, CurrentAccount.id(jwt));
    }
}
