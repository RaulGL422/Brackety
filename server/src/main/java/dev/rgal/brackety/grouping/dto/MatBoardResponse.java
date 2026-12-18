package dev.rgal.brackety.grouping.dto;

import dev.rgal.brackety.grouping.Competitor;
import dev.rgal.brackety.grouping.Match;
import java.time.Instant;
import java.util.List;
import java.util.UUID;

/**
 * What the mat manager sees on a mat; {@code recommendedMatchId} is null when nothing can start. {@code teamPool}: the
 * mat has no individual match pending, so it takes team matches from the pool shared by every such mat; those are
 * in {@code matches} too. {@code syncingMats}: the event's mats changed a moment ago and these mats' mat managers have not
 * loaded their board since (MatSync); empty otherwise. {@code offlineKey}: what the caller's device signs its file of
 * pending actions with.
 */
public record MatBoardResponse(
        UUID matId,
        int matNumber,
        List<BoardGroup> groups,
        List<BoardMatch> matches,
        UUID recommendedMatchId,
        boolean teamPool,
        UUID eventId,
        List<MatChoice> mats,
        List<Integer> syncingMats,
        String offlineKey) {

    /** The event's mats, for moving a match to another one: only those with a mat manager take it. */
    public record MatChoice(UUID id, int number, boolean disabled) {}

    /**
     * A participant ({@code participantId}) or a team ({@code teamId}, {@code teamNumber}); {@code members}
     * are the team's names, or the participant's own.
     */
    public record Fighter(
            UUID participantId, String name, boolean ghost, UUID teamId, Integer teamNumber, List<String> members) {

        public static Fighter of(Competitor c, boolean ghost) {
            return new Fighter(
                    c.isTeam() ? null : c.id(),
                    c.isTeam() ? String.join(", ", c.memberNames()) : c.name(),
                    ghost,
                    c.isTeam() ? c.id() : null,
                    c.teamNumber(),
                    c.memberNames());
        }
    }

    /** {@code createdBy}: who made the group ("Ana López (ayudante1)", or the sign-in alone). */
    public record BoardGroup(UUID id, int number, String categoryName, List<Fighter> members, String createdBy) {}

    /**
     * {@code available}: it can start now. {@code waitReason} says why not: REVIEW (an offline action clashed and
     * the club has to apply or discard it), AFTER_INDIVIDUAL (a team match of this mat's queue, after its individual
     * matches), RESERVED (someone in it is in the match proposed to mat {@code otherMatNumber}: a hint, it stays
     * available), BUSY (someone is fighting on a mat) or RESTING (someone has not had the
     * least rest; until {@code readyAt}). OTHER_MAT (proposed to mat {@code otherMatNumber}) is only a hint: it stays
     * available, so a stalled mat never holds it; LATER_TEST (of a test after the one its mat plays now) is a hint
     * too. {@code pool}: a team match waiting for a free mat. {@code test}: its test's name and place among its
     * category's tests ({@code testNumber} of {@code tests}), null on the event's own rules. {@code finishedAt}: when it
     * ended, to list the played ones last first. {@code winnerSide}: RED or BLUE once finished with a winner (a tie the
     * mat manager decided too), null on a draw.
     */
    public record BoardMatch(
            UUID id,
            UUID groupId,
            int groupNumber,
            int order,
            Fighter red,
            Fighter blue,
            Match.Status status,
            int redScore,
            int blueScore,
            boolean available,
            boolean inReview,
            String waitReason,
            Instant readyAt,
            Integer otherMatNumber,
            boolean pool,
            Corner redCorner,
            Corner blueCorner,
            Instant plannedAt,
            String test,
            Integer testNumber,
            Integer tests,
            Instant finishedAt,
            String winnerSide) {}

    /**
     * Where a pending match's fighter (all of a team's people) is now, so the mat manager knows when to call them:
     * {@code fightingOnMat} if one is fighting there, {@code freeAt} when all are free and rested (an estimate while
     * fighting; null if they are already), {@code pendingMats} the mats where they still have other matches, one
     * entry per match.
     */
    public record Corner(Integer fightingOnMat, Instant freeAt, List<Integer> pendingMats) {}
}
