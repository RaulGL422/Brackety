package dev.rgal.brackety.event;

import jakarta.validation.Valid;
import jakarta.validation.constraints.NotNull;

/**
 * The rules a match was started by. It keeps its own copy, so the club can edit a test or the event's rules in the middle
 * of a competition: matches already started stay as they were, the rest take the new ones.
 */
public record StartedRules(
        int matchSeconds, int pointsLimit, @NotNull @Valid ScoringRules scoring) {}
