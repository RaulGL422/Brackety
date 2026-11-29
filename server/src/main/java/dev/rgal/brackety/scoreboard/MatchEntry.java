package dev.rgal.brackety.scoreboard;

import java.time.Instant;
import java.util.UUID;

/**
 * One action of a match, as {@link MatchState} replays it. {@code target}: for an UNDO, the event it undoes.
 * {@code deltaMs}: for a CLOCK_ADJUST, the time added. {@code value}: for a POINT or POINT_REMOVED, how many points
 * (1 to the sport's most). {@code reason}: for a POINT or POINT_REMOVED, which action (its label); null when its value
 * has only one.
 */
record MatchEntry(
        UUID id, MatchEventType type, Side side, Instant at, UUID target, long deltaMs, int value, String reason) {

    MatchEntry(UUID id, MatchEventType type, Side side, Instant at, UUID target, long deltaMs, int value) {
        this(id, type, side, at, target, deltaMs, value, null);
    }

    MatchEntry(UUID id, MatchEventType type, Side side, Instant at, UUID target, long deltaMs) {
        this(id, type, side, at, target, deltaMs, 1);
    }

    MatchEntry(UUID id, MatchEventType type, Side side, Instant at, UUID target) {
        this(id, type, side, at, target, 0);
    }
}
