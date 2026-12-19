package dev.rgal.brackety.event;

import dev.rgal.brackety.auth.RequiresVerifiedEmail;
import dev.rgal.brackety.common.CurrentAccount;
import java.io.IOException;
import java.io.UncheckedIOException;
import java.nio.charset.StandardCharsets;
import java.util.Arrays;
import java.util.List;
import java.util.Set;
import java.util.UUID;
import org.springframework.http.ContentDisposition;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PatchMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;

@RestController
@RequestMapping("/api/v1/events/{eventId}/documents")
@RequiresVerifiedEmail
class EventDocumentController {

    private final EventDocumentService documents;

    EventDocumentController(EventDocumentService documents) {
        this.documents = documents;
    }

    /** {@code audience} empty: all the staff. */
    record DocumentInfo(
            UUID id, String name, String description, Set<EventRole> audience, String fileName, int sizeBytes) {

        static DocumentInfo of(EventDocumentRepository.Info i) {
            var roles = EventDocument.ALL.equals(i.getAudience())
                    ? Set.<EventRole>of()
                    : Arrays.stream(i.getAudience().split(","))
                            .map(EventRole::valueOf)
                            .collect(java.util.stream.Collectors.toSet());
            return new DocumentInfo(
                    i.getId(), i.getName(), i.getDescription(), roles, i.getFileName(), i.getSizeBytes());
        }
    }

    record DocumentEdit(String name, String description, Set<EventRole> audience) {}

    @GetMapping
    List<DocumentInfo> list(@PathVariable UUID eventId, @AuthenticationPrincipal Jwt jwt) {
        return documents.list(eventId, CurrentAccount.id(jwt)).stream()
                .map(DocumentInfo::of)
                .toList();
    }

    @GetMapping("/{documentId}")
    ResponseEntity<byte[]> pdf(
            @PathVariable UUID eventId, @PathVariable UUID documentId, @AuthenticationPrincipal Jwt jwt) {
        var document = documents.get(eventId, documentId, CurrentAccount.id(jwt));
        return ResponseEntity.ok()
                .contentType(MediaType.APPLICATION_PDF)
                .header(
                        HttpHeaders.CONTENT_DISPOSITION,
                        ContentDisposition.inline()
                                .filename(document.getFileName(), StandardCharsets.UTF_8)
                                .build()
                                .toString())
                .body(document.getContent());
    }

    @PostMapping(consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    @ResponseStatus(HttpStatus.CREATED)
    UUID add(
            @PathVariable UUID eventId,
            @RequestParam("file") MultipartFile file,
            @RequestParam(value = "name", defaultValue = "") String name,
            @RequestParam(value = "description", defaultValue = "") String description,
            @RequestParam(value = "audience", defaultValue = "") Set<EventRole> audience,
            @AuthenticationPrincipal Jwt jwt) {
        try {
            return documents.add(
                    eventId,
                    CurrentAccount.id(jwt),
                    name,
                    description,
                    audience,
                    file.getOriginalFilename(),
                    file.getBytes());
        } catch (IOException e) {
            throw new UncheckedIOException(e);
        }
    }

    @PatchMapping("/{documentId}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    void edit(
            @PathVariable UUID eventId,
            @PathVariable UUID documentId,
            @RequestBody DocumentEdit body,
            @AuthenticationPrincipal Jwt jwt) {
        documents.edit(
                eventId,
                documentId,
                CurrentAccount.id(jwt),
                body.name(),
                body.description(),
                body.audience() == null ? Set.of() : body.audience());
    }

    @DeleteMapping("/{documentId}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    void delete(@PathVariable UUID eventId, @PathVariable UUID documentId, @AuthenticationPrincipal Jwt jwt) {
        documents.delete(eventId, documentId, CurrentAccount.id(jwt));
    }
}
