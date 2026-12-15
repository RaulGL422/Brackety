package dev.rgal.brackety.participant.importing;

import dev.rgal.brackety.event.EventAccess;
import dev.rgal.brackety.event.EventCategoryRepository;
import dev.rgal.brackety.event.EventException;
import dev.rgal.brackety.event.EventPermission;
import dev.rgal.brackety.event.EventService;
import dev.rgal.brackety.participant.Participant;
import dev.rgal.brackety.participant.ParticipantRepository;
import dev.rgal.brackety.participant.importing.dto.CheckedRow;
import dev.rgal.brackety.participant.importing.dto.ImportRequest;
import dev.rgal.brackety.participant.importing.dto.ImportResult;
import dev.rgal.brackety.participant.importing.dto.ImportRow;
import java.time.Clock;
import java.time.LocalDate;
import java.util.List;
import java.util.UUID;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/** Bulk participant import (docs/modulos/importacion-alumnos.md): the app reads the CSV; check, register all or none. */
@Service
class ParticipantImportService {

    /** The consent text the app shows; a new wording gets a new version. */
    static final String CONSENT_VERSION = "v2";

    static final int MAX_ROWS = 200;

    private final ParticipantRepository participants;
    private final EventCategoryRepository categories;
    private final ParticipantImportRepository imports;
    private final EventService events;
    private final EventAccess access;
    private final Clock clock;

    ParticipantImportService(
            ParticipantRepository participants,
            EventCategoryRepository categories,
            ParticipantImportRepository imports,
            EventService events,
            EventAccess access,
            Clock clock) {
        this.participants = participants;
        this.categories = categories;
        this.imports = imports;
        this.events = events;
        this.access = access;
        this.clock = clock;
    }

    @Transactional(readOnly = true)
    public List<CheckedRow> check(UUID eventId, UUID accountId, List<ImportRow> rows) {
        access.require(eventId, accountId, EventPermission.PARTICIPANTS);
        if (rows.size() > MAX_ROWS) {
            throw EventException.invalid("IMPORT_TOO_MANY_ROWS", "At most " + MAX_ROWS + " participants per import.");
        }
        return ImportValidator.check(
                events.get(eventId),
                categories.findByEventIdOrderByMinAge(eventId),
                participants.findByEventIdOrderByFirstNameAscLastNameAsc(eventId),
                rows,
                LocalDate.now(clock));
    }

    /** All or none: one row with an error and nothing is registered. */
    @Transactional
    public ImportResult register(UUID eventId, UUID accountId, ImportRequest request) {
        access.require(eventId, accountId, EventPermission.PARTICIPANTS);
        requireConsent(request.consentVersion());
        // Same lock as group creation, so nobody registers the same participant meanwhile.
        events.lock(eventId);
        var checked = check(eventId, accountId, request.rows());
        if (!checked.stream().allMatch(CheckedRow::isValid)) {
            return new ImportResult(0, checked);
        }
        var now = clock.instant();
        for (var row : request.rows()) {
            var participant = new Participant(eventId, now);
            // The club declared that every guardian agreed: that is the import's consent.
            participant.update(
                    row.firstName().strip(),
                    row.lastName().strip(),
                    row.birthDate(),
                    row.heightCm(),
                    true,
                    row.categoryId());
            participant.setSex(row.sex());
            participant.measure(row.heightCm(), row.weightKg());
            participants.save(participant);
        }
        imports.save(new ParticipantImport(eventId, accountId, request.rows().size(), CONSENT_VERSION, now));
        return new ImportResult(request.rows().size(), checked);
    }

    private static void requireConsent(String version) {
        if (!CONSENT_VERSION.equals(version)) {
            throw EventException.invalid("CONSENT_REQUIRED", "The current consent must be accepted.");
        }
    }
}
