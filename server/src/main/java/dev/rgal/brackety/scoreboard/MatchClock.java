package dev.rgal.brackety.scoreboard;

import java.time.Duration;
import java.time.Instant;

/** A match's clock: it runs from a start to a stop and never past the match length; with a length of 0, no limit. */
final class MatchClock {

    private final Duration length;
    private Duration elapsed = Duration.ZERO;
    private Instant runningSince;

    MatchClock(Duration length) {
        this.length = length;
    }

    /** A length of 0: no clock, the time never ends the match (Trofeo de Navidad, the duel). */
    boolean timed() {
        return !length.isZero();
    }

    void start(Instant at) {
        if (runningSince == null) {
            runningSince = at;
        }
    }

    void stop(Instant at) {
        elapsed = elapsedAt(at);
        runningSince = null;
    }

    // Only on a stopped clock; one that ran out of time stays stopped after the adjustment.
    void adjust(Instant at, long deltaMs) {
        elapsed = adjusted(elapsedAt(at), deltaMs);
        runningSince = null;
    }

    void reset() {
        elapsed = Duration.ZERO;
        runningSince = null;
    }

    // Adding time to the clock takes it off the elapsed time, never below 0 nor beyond the match length.
    private Duration adjusted(Duration elapsedNow, long deltaMs) {
        var result = elapsedNow.minusMillis(deltaMs);
        if (result.isNegative()) {
            return Duration.ZERO;
        }
        return result.compareTo(length) > 0 ? length : result;
    }

    // An adjustment must change the clock and never leave it at 0: the time runs out only by running.
    boolean cannotAdjust(Instant now, long deltaMs) {
        var result = adjusted(elapsedAt(now), deltaMs);
        return result.equals(elapsedAt(now)) || result.equals(length);
    }

    Duration elapsedAt(Instant now) {
        var total = runningSince == null ? elapsed : elapsed.plus(Duration.between(runningSince, now));
        return timed() && total.compareTo(length) > 0 ? length : total;
    }

    /** Without a clock, always 0: the time never ends such a match. */
    Duration remainingAt(Instant now) {
        return timed() ? length.minus(elapsedAt(now)) : Duration.ZERO;
    }

    /** True while the clock runs; it stops by itself when the time is over. */
    boolean isRunning(Instant now) {
        return runningSince != null && (!timed() || remainingAt(now).isPositive());
    }

    /** The time is over: only a timed clock runs out. */
    boolean ranOut(Instant now) {
        return timed() && remainingAt(now).isZero();
    }
}
