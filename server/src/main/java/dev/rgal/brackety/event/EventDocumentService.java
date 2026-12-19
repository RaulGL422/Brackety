package dev.rgal.brackety.event;

import java.time.Clock;
import java.util.Arrays;
import java.util.List;
import java.util.Set;
import java.util.UUID;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/** Documents of interest of an event: the club manages them, the staff reads those meant for them. */
@Service
public class EventDocumentService {

    private final EventDocumentRepository documents;
    private final EventAccess access;
    private final Clock clock;

    EventDocumentService(EventDocumentRepository documents, EventAccess access, Clock clock) {
        this.documents = documents;
        this.access = access;
        this.clock = clock;
    }

    @Transactional(readOnly = true)
    public List<EventDocumentRepository.Info> list(UUID eventId, UUID accountId) {
        var roles = visibleTo(eventId, accountId);
        return documents.findInfo(eventId).stream()
                .filter(i -> roles.contains(EventRole.CLUB) || sees(i.getAudience(), roles))
                .toList();
    }

    @Transactional(readOnly = true)
    public EventDocument get(UUID eventId, UUID documentId, UUID accountId) {
        var roles = visibleTo(eventId, accountId);
        return documents
                .findById(documentId)
                .filter(d -> d.getEventId().equals(eventId) && d.seenBy(roles))
                .orElseThrow(EventException::notFound);
    }

    @Transactional
    public UUID add(
            UUID eventId,
            UUID accountId,
            String name,
            String description,
            Set<EventRole> audience,
            String fileName,
            byte[] content) {
        access.require(eventId, accountId, EventRole.CLUB);
        RulebookService.check(content);
        var document = new EventDocument(
                eventId,
                name(name),
                text(description),
                staffOnly(audience),
                fileName(fileName),
                content,
                clock.instant());
        return documents.save(document).getId();
    }

    @Transactional
    public void edit(
            UUID eventId, UUID documentId, UUID accountId, String name, String description, Set<EventRole> audience) {
        access.require(eventId, accountId, EventRole.CLUB);
        ownedBy(eventId, documentId).edit(name(name), text(description), staffOnly(audience));
    }

    @Transactional
    public void delete(UUID eventId, UUID documentId, UUID accountId) {
        access.require(eventId, accountId, EventRole.CLUB);
        documents.delete(ownedBy(eventId, documentId));
    }

    private EventDocument ownedBy(UUID eventId, UUID documentId) {
        return documents
                .findById(documentId)
                .filter(d -> d.getEventId().equals(eventId))
                .orElseThrow(EventException::notFound);
    }

    private Set<EventRole> visibleTo(UUID eventId, UUID accountId) {
        var roles = access.roles(eventId, accountId);
        if (roles.isEmpty()) {
            throw EventException.notFound();
        }
        return roles;
    }

    private static boolean sees(String audience, Set<EventRole> roles) {
        return EventDocument.ALL.equals(audience)
                || Arrays.stream(audience.split(",")).anyMatch(r -> roles.contains(EventRole.valueOf(r)));
    }

    /** The club always sees them, so only the helpers' kinds are chosen. */
    private static Set<EventRole> staffOnly(Set<EventRole> audience) {
        var roles = java.util.EnumSet.noneOf(EventRole.class);
        audience.stream().filter(r -> r != EventRole.CLUB).forEach(roles::add);
        return roles;
    }

    private static String name(String name) {
        var clean = name == null ? "" : name.strip();
        if (clean.isEmpty() || clean.length() > 120) {
            throw EventException.invalid("DOCUMENT_NAME", "The document needs a name of up to 120 characters.");
        }
        return clean;
    }

    private static String text(String description) {
        var clean = description == null ? "" : description.strip();
        if (clean.length() > 300) {
            throw EventException.invalid("DOCUMENT_DESCRIPTION", "The description can be up to 300 characters.");
        }
        return clean;
    }

    private static String fileName(String fileName) {
        var clean = fileName == null
                ? ""
                : fileName.replaceAll("[\\\\/\\p{Cntrl}]", "").strip();
        if (clean.isEmpty()) {
            return "documento.pdf";
        }
        return clean.length() > 200 ? clean.substring(clean.length() - 200) : clean;
    }
}
