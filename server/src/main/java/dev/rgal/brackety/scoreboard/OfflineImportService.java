package dev.rgal.brackety.scoreboard;

import dev.rgal.brackety.common.OfflineOpsKeys;
import dev.rgal.brackety.event.EventAccess;
import dev.rgal.brackety.event.EventException;
import dev.rgal.brackety.event.EventPermission;
import dev.rgal.brackety.event.EventPhase;
import dev.rgal.brackety.event.EventService;
import dev.rgal.brackety.event.MatRepository;
import dev.rgal.brackety.grouping.MatchRepository;
import dev.rgal.brackety.scoreboard.dto.MatchEventRequest;
import dev.rgal.brackety.scoreboard.dto.OfflineImportResponse;
import java.time.Clock;
import java.time.Duration;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Set;
import java.util.UUID;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;

/**
 * The club imports the actions a mat manager's device could not send (docs/modulos/offline.md, "Rescate"). Each goes
 * through the queue's own path, in its own transaction and in file order: a known {@code opId} changes nothing
 * and a clash puts the match in review, as if the device had sent it. The file is signed by the device of the account
 * that made the actions (docs/producto/panel-club-rediseno.md, 5): only that account is their author, only on its mat
 * (or any, with control of the event) and only between the start and now.
 */
@Service
class OfflineImportService {

    private static final Logger log = LoggerFactory.getLogger(OfflineImportService.class);
    // A device's clock may be off: without network it is not set for hours (review of #250).
    private static final Duration CLOCK_MARGIN = Duration.ofMinutes(10);

    record Outcome(OfflineImportResponse response, Set<UUID> changedMatches) {}

    private final ScoreboardService scoreboard;
    private final EventPhase phase;
    private final MatchRepository matches;
    private final MatchEventRepository matchEvents;
    private final RejectedOpRepository rejectedOps;
    private final EventAccess access;
    private final OfflineOpsKeys keys;
    private final MatRepository mats;
    private final EventService events;
    private final Clock clock;

    OfflineImportService(
            ScoreboardService scoreboard,
            MatchRepository matches,
            MatchEventRepository matchEvents,
            RejectedOpRepository rejectedOps,
            EventAccess access,
            EventPhase phase,
            OfflineOpsKeys keys,
            MatRepository mats,
            EventService events,
            Clock clock) {
        this.phase = phase;
        this.keys = keys;
        this.mats = mats;
        this.events = events;
        this.clock = clock;
        this.scoreboard = scoreboard;
        this.matches = matches;
        this.matchEvents = matchEvents;
        this.rejectedOps = rejectedOps;
        this.access = access;
    }

    Outcome importCsv(UUID eventId, UUID accountId, String csv) {
        access.require(eventId, accountId, EventPermission.DEVICE_IMPORT);
        phase.requireInProgress(eventId);
        var file = OfflineOpsCsv.parse(csv);
        if (!keys.verify(file.account(), file.signed(), file.signature())) {
            throw EventException.invalid(
                    "OPS_BAD_SIGNATURE", "The file was changed after export or is not a device's.");
        }
        var author = file.account();
        if (!access.has(eventId, author, EventPermission.OWN_MAT)
                && !access.has(eventId, author, EventPermission.CONTROL)) {
            throw EventException.invalid("OPS_NOT_STAFF", "Whoever signed the file cannot score in this event.");
        }
        var rows = file.rows();
        checkRows(eventId, author, rows);
        int applied = 0;
        int duplicates = 0;
        int inReview = 0;
        int skipped = 0;
        var changed = new LinkedHashSet<UUID>();
        for (var row : rows) {
            if (matchEvents.existsByOpId(row.opId())
                    || rejectedOps.findByOpId(row.opId()).isPresent()) {
                duplicates++;
                continue;
            }
            var request = new MatchEventRequest(
                    row.type(),
                    row.side(),
                    row.reason(),
                    row.opId(),
                    row.at(),
                    row.knownEvents(),
                    row.deltaMs(),
                    row.points());
            try {
                var recorded = scoreboard.recordImported(row.matchId(), author, request);
                if (recorded.conflictCode() == null) {
                    applied++;
                } else {
                    inReview++;
                }
                changed.add(row.matchId());
            } catch (EventException e) {
                skipped++;
            }
        }
        log.info(
                "Offline import into event {}: {} applied, {} duplicates, {} in review, {} skipped",
                eventId,
                applied,
                duplicates,
                inReview,
                skipped);
        return new Outcome(new OfflineImportResponse(applied, duplicates, inReview, skipped), changed);
    }

    // Every row checked before any is applied: a wrong file changes nothing.
    private void checkRows(UUID eventId, UUID author, List<OfflineOpsCsv.Row> rows) {
        var controls = access.has(eventId, author, EventPermission.CONTROL);
        var earliest = events.get(eventId).getStartedAt().minus(CLOCK_MARGIN);
        var latest = clock.instant().plus(CLOCK_MARGIN);
        for (var row : rows) {
            var match = matches.findById(row.matchId()).orElse(null);
            if (match == null || !match.getEventId().equals(eventId)) {
                throw EventException.invalid("Line " + row.line() + ": the match is not in this event.");
            }
            if (!controls && match.getMatId() != null && !matManagerOf(match.getMatId(), author)) {
                throw EventException.invalid(
                        "OPS_OTHER_MAT", "Line " + row.line() + ": the match is on a mat of another mat manager.");
            }
            if (row.at().isBefore(earliest) || row.at().isAfter(latest)) {
                throw EventException.invalid(
                        "OPS_OUT_OF_TIME", "Line " + row.line() + ": the action is outside the event's time.");
            }
        }
    }

    private boolean matManagerOf(UUID matId, UUID account) {
        return mats.findById(matId)
                .map(m -> account.equals(m.getMatManagerAccountId())
                        || account.equals(m.getDisabledMatManagerAccountId()))
                .orElse(false);
    }
}
