package dev.rgal.brackety.setup;

import dev.rgal.brackety.auth.RequiresVerifiedEmail;
import dev.rgal.brackety.common.CurrentAccount;
import dev.rgal.brackety.setup.EventDraftService.DraftRequest;
import dev.rgal.brackety.setup.EventDraftService.DraftResponse;
import dev.rgal.brackety.setup.EventDraftService.DraftSummary;
import jakarta.validation.Valid;
import java.util.List;
import java.util.UUID;
import org.springframework.http.HttpStatus;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

/** The assistant's drafts (EventDraftService). */
@RestController
@RequestMapping("/api/v1/drafts")
@RequiresVerifiedEmail
class EventDraftController {

    private final EventDraftService drafts;

    EventDraftController(EventDraftService drafts) {
        this.drafts = drafts;
    }

    @GetMapping
    List<DraftSummary> mine(@AuthenticationPrincipal Jwt jwt) {
        return drafts.mine(CurrentAccount.id(jwt));
    }

    @GetMapping("/{id}")
    DraftResponse get(@PathVariable UUID id, @AuthenticationPrincipal Jwt jwt) {
        return drafts.get(id, CurrentAccount.id(jwt));
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    DraftResponse create(@Valid @RequestBody DraftRequest request, @AuthenticationPrincipal Jwt jwt) {
        return drafts.create(request, CurrentAccount.id(jwt));
    }

    @PutMapping("/{id}")
    DraftResponse update(
            @PathVariable UUID id, @Valid @RequestBody DraftRequest request, @AuthenticationPrincipal Jwt jwt) {
        return drafts.update(id, request, CurrentAccount.id(jwt));
    }

    @DeleteMapping("/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    void delete(@PathVariable UUID id, @AuthenticationPrincipal Jwt jwt) {
        drafts.delete(id, CurrentAccount.id(jwt));
    }
}
