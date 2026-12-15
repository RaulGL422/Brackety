package dev.rgal.brackety.scoreboard.dto;

import dev.rgal.brackety.event.ScoringRules;
import dev.rgal.brackety.grouping.Match;
import dev.rgal.brackety.scoreboard.MatchEventType;
import dev.rgal.brackety.scoreboard.Side;
import java.time.Instant;
import java.util.List;
import java.util.UUID;

/**
 * A match as the scoreboard shows it, in event {@code eventId}. The client counts {@code remainingMs} down while
 * {@code running} and resyncs on every poll. {@code endReason}: POINTS, TIME, DISQUALIFICATION or null.
 * {@code serverTime}: the instant the view is computed at, so the device can correct its clock.
 * {@code review}: null unless an offline action clashed and the club has to review it. {@code matId} and
 * {@code matNumber}: null for a team match in the pool, until a mat starts it. {@code readyAt}: a pending match whose
 * fighters have not had the least rest yet, until when; the device refuses to start it before. {@code scoring}: how
 * the match's sport scores (the mat manager's buttons and rules), so the device needs no copy of them. {@code winner}:
 * RED or BLUE once the match is decided, by the sport's rules and tiebreaks; null while it goes on or on a draw.
 * {@code needsExtraTime}: the time ended on a tie no tiebreak settles, and the mat manager must say who won the extra time.
 * {@code needsMatManagerDecision}: the same tie, in a sport where the mat manager names the winner. {@code test}: the name of
 * the match's test (Trofeo de Navidad); null when it has none. {@code progress}: which test and which match of the
 * group it is.
 */
public record MatchView(
        UUID id,
        UUID eventId,
        UUID matId,
        Integer matNumber,
        int groupNumber,
        Match.Status status,
        int lengthSeconds,
        int pointsLimit,
        long remainingMs,
        boolean running,
        String endReason,
        Corner red,
        Corner blue,
        List<TimelineEntry> timeline,
        Instant serverTime,
        Review review,
        Instant readyAt,
        List<String> warningReasons,
        ScoringRules scoring,
        Side winner,
        boolean needsExtraTime,
        boolean needsMatManagerDecision,
        String test,
        Progress progress) {

    /**
     * "Prueba {@code test} de {@code tests}" (both null for a match on the event's own rules) and "Combate
     * {@code match} de {@code matches}" among the group's matches of that test, in the order they are played.
     */
    public record Progress(Integer test, Integer tests, int match, int matches) {}

    /**
     * A participant ({@code participantId}) or a team ({@code teamId}, {@code teamNumber}); {@code members}
     * are the team's names, or the participant's own. {@code oneHandRule}: the fighter (or someone in
     * the team) is 4 to 7, so the one-hand warning applies. {@code club}: their club, or null (none, or a team of
     * several). {@code lastMatchEnd}: when their last other match ended; {@code readyAt}: when their rest after it ends.
     */
    public record Corner(
            UUID participantId,
            String name,
            boolean ghost,
            boolean oneHandRule,
            int points,
            int warnings,
            int oneHandWarnings,
            boolean disqualified,
            UUID teamId,
            Integer teamNumber,
            List<String> members,
            String club,
            Instant lastMatchEnd,
            Instant readyAt) {}

    /**
     * {@code gaveRivalPoint}: a second one-hand warning that gave the rival a point. {@code opId}: the device
     * action it came from, or null. {@code deltaMs}: for a CLOCK_ADJUST, the time added (negative: taken).
     * {@code points}: what a POINT or POINT_REMOVED was worth (grappling: 1 to 4), else 1.
     */
    public record TimelineEntry(
            UUID id,
            MatchEventType type,
            Side side,
            String reason,
            String actor,
            Instant at,
            long clockMs,
            boolean automatic,
            boolean undone,
            boolean gaveRivalPoint,
            UUID opId,
            Long deltaMs,
            boolean overtime,
            int points) {}

    /**
     * {@code reason}: why the first action clashed (KNOWN_EVENTS, RULES, AGE, MAT_BUSY, FIGHTER_BUSY).
     * {@code ops}: the actions the device sent since, in arrival order.
     */
    public record Review(String reason, List<ReviewOp> ops) {}

    /** {@code reason}: the warning's or disqualification's; {@code cause}: why it was not applied. */
    public record ReviewOp(
            UUID opId,
            MatchEventType type,
            Side side,
            String reason,
            String actor,
            Instant at,
            Instant receivedAt,
            String cause,
            Long deltaMs,
            int points) {}
}
