package dev.rgal.brackety.setup;

import dev.rgal.brackety.auth.RequiresVerifiedEmail;
import dev.rgal.brackety.common.CurrentAccount;
import dev.rgal.brackety.event.EventAccess;
import dev.rgal.brackety.event.EventException;
import dev.rgal.brackety.event.EventRole;
import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import java.time.Clock;
import java.time.Instant;
import java.util.List;
import java.util.UUID;
import org.springframework.http.HttpStatus;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;
import tools.jackson.databind.JsonNode;
import tools.jackson.databind.json.JsonMapper;

/**
 * «Guardar borrador y salir» (docs/producto/asistente-eventos.md): each account's own drafts, never anyone else's. A
 * draft to prepare a phase needs the club of that league's event.
 */
@RestController
@RequestMapping("/api/v1/drafts")
@RequiresVerifiedEmail
class EventDraftController {

    /** Enough for every event a club sets up at once; more is a client gone wrong. */
    static final int MAX_PER_ACCOUNT = 20;

    private final EventDraftRepository drafts;
    private final EventAccess access;
    private final JsonMapper json;
    private final Clock clock;

    EventDraftController(EventDraftRepository drafts, EventAccess access, JsonMapper json, Clock clock) {
        this.drafts = drafts;
        this.access = access;
        this.json = json;
        this.clock = clock;
    }

    /** {@code content}: the assistant's state as the app keeps it; {@code eventId}: preparing a phase of its league. */
    record DraftRequest(
            UUID eventId,
            @NotBlank @Size(max = 120) String title,
            @NotNull JsonNode content) {}

    record DraftSummary(UUID id, UUID eventId, String title, Instant updatedAt) {

        static DraftSummary of(EventDraft d) {
            return new DraftSummary(d.getId(), d.getEventId(), d.getTitle(), d.getUpdatedAt());
        }
    }

    record DraftResponse(UUID id, UUID eventId, String title, Instant updatedAt, JsonNode content) {

        static DraftResponse of(EventDraft d, JsonMapper json) {
            return new DraftResponse(
                    d.getId(), d.getEventId(), d.getTitle(), d.getUpdatedAt(), json.readTree(d.getContent()));
        }
    }

    @GetMapping
    @Transactional(readOnly = true)
    List<DraftSummary> mine(@AuthenticationPrincipal Jwt jwt) {
        return drafts.findByAccountIdOrderByUpdatedAtDesc(CurrentAccount.id(jwt)).stream()
                .map(DraftSummary::of)
                .toList();
    }

    @GetMapping("/{id}")
    @Transactional(readOnly = true)
    DraftResponse get(@PathVariable UUID id, @AuthenticationPrincipal Jwt jwt) {
        return DraftResponse.of(own(id, jwt), json);
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    @Transactional
    DraftResponse create(@Valid @RequestBody DraftRequest request, @AuthenticationPrincipal Jwt jwt) {
        var accountId = CurrentAccount.id(jwt);
        if (request.eventId() != null) {
            access.require(request.eventId(), accountId, EventRole.CLUB);
        }
        if (drafts.countByAccountId(accountId) >= MAX_PER_ACCOUNT) {
            throw EventException.conflict("TOO_MANY_DRAFTS", "Too many drafts: finish or delete some first.");
        }
        requireSize(request.content());
        var draft = new EventDraft(accountId, request.eventId());
        draft.update(request.title().strip(), json.writeValueAsString(request.content()), clock.instant());
        return DraftResponse.of(drafts.save(draft), json);
    }

    @PutMapping("/{id}")
    @Transactional
    DraftResponse update(
            @PathVariable UUID id, @Valid @RequestBody DraftRequest request, @AuthenticationPrincipal Jwt jwt) {
        requireSize(request.content());
        var draft = own(id, jwt);
        draft.update(request.title().strip(), json.writeValueAsString(request.content()), clock.instant());
        return DraftResponse.of(draft, json);
    }

    @DeleteMapping("/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    @Transactional
    void delete(@PathVariable UUID id, @AuthenticationPrincipal Jwt jwt) {
        drafts.delete(own(id, jwt));
    }

    // The table caps it too; this says why instead of failing the save.
    private static void requireSize(JsonNode content) {
        if (content.toString().length() > 200_000) {
            throw EventException.invalid("DRAFT_TOO_BIG", "The draft is too big.");
        }
    }

    private EventDraft own(UUID id, Jwt jwt) {
        return drafts.findByIdAndAccountId(id, CurrentAccount.id(jwt)).orElseThrow(EventException::notFound);
    }
}
