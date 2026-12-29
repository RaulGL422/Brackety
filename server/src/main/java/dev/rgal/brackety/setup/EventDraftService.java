package dev.rgal.brackety.setup;

import dev.rgal.brackety.event.EventAccess;
import dev.rgal.brackety.event.EventException;
import dev.rgal.brackety.event.EventRole;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import java.time.Clock;
import java.time.Instant;
import java.util.List;
import java.util.UUID;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import tools.jackson.databind.JsonNode;
import tools.jackson.databind.json.JsonMapper;

/**
 * «Guardar borrador y salir» (docs/producto/asistente-eventos.md): each account's own drafts, never anyone else's. A
 * draft to prepare a phase needs the club of that league's event.
 */
@Service
class EventDraftService {

    /** Enough for every event a club sets up at once; more is a client gone wrong. */
    static final int MAX_PER_ACCOUNT = 20;

    private final EventDraftRepository drafts;
    private final EventAccess access;
    private final JsonMapper json;
    private final Clock clock;

    EventDraftService(EventDraftRepository drafts, EventAccess access, JsonMapper json, Clock clock) {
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

    @Transactional(readOnly = true)
    List<DraftSummary> mine(UUID accountId) {
        return drafts.findByAccountIdOrderByUpdatedAtDesc(accountId).stream()
                // A phase of an event deleted or handed over cannot be made any more.
                .filter(d -> d.getEventId() == null
                        || access.roles(d.getEventId(), accountId).contains(EventRole.CLUB))
                .map(DraftSummary::of)
                .toList();
    }

    @Transactional(readOnly = true)
    DraftResponse get(UUID id, UUID accountId) {
        return DraftResponse.of(own(id, accountId), json);
    }

    @Transactional
    DraftResponse create(DraftRequest request, UUID accountId) {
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

    @Transactional
    DraftResponse update(UUID id, DraftRequest request, UUID accountId) {
        requireSize(request.content());
        var draft = own(id, accountId);
        draft.update(request.title().strip(), json.writeValueAsString(request.content()), clock.instant());
        return DraftResponse.of(draft, json);
    }

    @Transactional
    void delete(UUID id, UUID accountId) {
        drafts.delete(own(id, accountId));
    }

    // The table caps it too; this says why instead of failing the save.
    private static void requireSize(JsonNode content) {
        if (content.toString().length() > 200_000) {
            throw EventException.invalid("DRAFT_TOO_BIG", "The draft is too big.");
        }
    }

    private EventDraft own(UUID id, UUID accountId) {
        return drafts.findByIdAndAccountId(id, accountId).orElseThrow(EventException::notFound);
    }
}
