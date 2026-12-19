package dev.rgal.brackety.ranking.dto;

import java.time.Instant;
import java.util.List;
import java.util.UUID;

/**
 * A warning or a note on a group's competitor away from any match ({@code kind} WARNING or NOTE), or a warning of one
 * of the group's matches that stands (MATCH_WARNING: {@code id} and {@code at} null, removed only from the match;
 * {@code text} null for a one-hand warning), or a match's disqualification (MATCH_DISQUALIFICATION). {@code by}: who
 * put it, as the staff list names them. For a match's: {@code match}, its number among the group's matches, its
 * {@code test}, {@code matchId}, the {@code rival}'s name and {@code clockMs}, the match clock when it was given.
 */
public record GroupRemark(
        UUID id,
        UUID competitorId,
        String kind,
        String text,
        String by,
        Instant at,
        Integer match,
        String test,
        UUID matchId,
        String rival,
        Long clockMs) {

    /** The group's, with the event's warning reasons to pick from (the global list, not a test's). */
    public record All(List<String> reasons, List<GroupRemark> remarks) {}
}
