package dev.rgal.brackety.grouping.dto;

import java.time.Instant;
import java.util.List;
import java.util.UUID;

/**
 * {@code disabledAt}: out of use since then, null while in use; {@code disabledMatManager}: the mat manager it had, who
 * gets it back on enabling it. {@code current} and {@code next}: the match on it now and the one expected after
 * (either null); {@code played} of {@code total} matches; {@code timeline}: its day, a stretch per group;
 * {@code recent}: its last finished matches, the latest first.
 */
public record MatOverview(
        UUID id,
        int number,
        String matManager,
        Instant disabledAt,
        String disabledMatManager,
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
        List<Stretch> timeline,
        List<Result> recent) {

    /**
     * {@code test}, {@code testNumber} of {@code tests}: only in an event with tests. {@code startedAt}: only on the
     * match under way.
     */
    public record MatMatch(
            String red,
            String blue,
            int redScore,
            int blueScore,
            int group,
            String category,
            String test,
            Integer testNumber,
            Integer tests,
            Instant startedAt) {}

    /**
     * A finished match, {@code matchId} to open it: {@code winner} RED, BLUE or null (a draw); {@code seconds} from its
     * start to its end; {@code endReason} how it ended, the scoreboard's EndReason by name (null if ended early by
     * hand); {@code disqualified} RED, BLUE or null.
     */
    public record Result(
            UUID matchId,
            MatMatch match,
            String winner,
            Instant finishedAt,
            long seconds,
            String endReason,
            String disqualified) {}

    /** {@code state}: DONE, LIVE or TODO; {@code played} of its {@code matches} on the mat. */
    public record Stretch(
            int group, String category, Instant from, Instant to, String state, int played, int matches) {}
}
