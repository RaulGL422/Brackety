package dev.rgal.brackety.scoreboard;

import dev.rgal.brackety.event.ScoringRules;
import dev.rgal.brackety.event.StartedRules;
import java.time.Duration;

/**
 * What a match is scored by: its length and limit, and how its sport scores ({@link ScoringRules}, kept by the
 * event's modality). {@code pointsLimit}: 0 = no limit (team matches, grappling). {@code test}: the name of its test
 * (Trofeo de Navidad); null for the event's own rules.
 */
record MatchRules(Duration length, int pointsLimit, ScoringRules scoring, String test) {

    MatchRules(Duration length, int pointsLimit, ScoringRules scoring) {
        this(length, pointsLimit, scoring, null);
    }

    StartedRules started() {
        return new StartedRules(Math.toIntExact(length.toSeconds()), pointsLimit, scoring);
    }

    boolean hasLimit() {
        return pointsLimit > 0;
    }

    /** A length of 0: no clock, the time never ends the match (Trofeo de Navidad, the duel). */
    boolean timed() {
        return !length.isZero();
    }
}
