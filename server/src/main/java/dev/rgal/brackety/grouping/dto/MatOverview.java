package dev.rgal.brackety.grouping.dto;

import java.time.Instant;
import java.util.List;
import java.util.UUID;

/**
 * {@code disabledAt}: out of use since then, null while in use; {@code disabledReferee}: the referee it had, who
 * gets it back on enabling it. {@code current} and {@code next}: the match on it now and the one expected after
 * (either null); {@code played} of {@code total} matches; {@code timeline}: its day, a stretch per group.
 */
public record MatOverview(
        UUID id,
        int number,
        String referee,
        Instant disabledAt,
        String disabledReferee,
        int groups,
        int pendingMatches,
        boolean matchInProgress,
        int matchesInReview,
        long remainingSeconds,
        Instant estimatedEnd,
        MatMatch current,
        MatMatch next,
        int played,
        int total,
        List<Stretch> timeline) {

    /** {@code test}, {@code testNumber} of {@code tests}: only in an event with tests. */
    public record MatMatch(
            String red,
            String blue,
            int redScore,
            int blueScore,
            int group,
            String category,
            String test,
            Integer testNumber,
            Integer tests) {}

    /** {@code state}: DONE, LIVE or TODO. */
    public record Stretch(int group, String category, Instant from, Instant to, String state) {}
}
