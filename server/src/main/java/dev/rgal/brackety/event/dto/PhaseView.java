package dev.rgal.brackety.event.dto;

import dev.rgal.brackety.event.Event;
import dev.rgal.brackety.event.PhaseState;
import java.time.Instant;

/**
 * The phase as the staff sees it (F1-7); {@code pendingMatches}: what finishing now leaves unplayed;
 * {@code waitingGroups}: the groups made and never sent to a mat.
 * {@code blocked}: by the superadmin, the staff only looks at it;
 * {@code privacyContact}: whether the server has one; without it the phase cannot start (the legal gate), so the start
 * bar says so before anyone presses (docs/producto/montar-evento.md).
 */
public record PhaseView(
        PhaseState state,
        Instant startedAt,
        Instant finishedAt,
        int pendingMatches,
        int waitingGroups,
        boolean privacyContact,
        boolean blocked) {

    public static PhaseView of(Event event, int pendingMatches, int waitingGroups, boolean privacyContact) {
        return new PhaseView(
                event.phaseState(),
                event.getStartedAt(),
                event.getFinishedAt(),
                pendingMatches,
                waitingGroups,
                privacyContact,
                event.isBlocked());
    }
}
