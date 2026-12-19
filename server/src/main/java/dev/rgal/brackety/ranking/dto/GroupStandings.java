package dev.rgal.brackety.ranking.dto;

import java.util.List;
import java.util.UUID;

/**
 * A group's places counting every test (Trofeo de Navidad). {@code complete}: every match is over, so the places are
 * final. {@code pendingTie}: over, and a tie for a medal still waits: for the mat manager's order (DECIDE), for a tiebreak
 * match to be added (MATCH) or for one to be fought (MATCH_RUNNING); null when nothing waits. {@code awaitsMatManager}:
 * whether one does, for older apps.
 */
public record GroupStandings(
        UUID groupId,
        int groupNumber,
        boolean complete,
        boolean awaitsMatManager,
        PendingTie pendingTie,
        List<Row> rows) {

    public enum PendingTie {
        DECIDE,
        MATCH,
        MATCH_RUNNING
    }

    /**
     * Best first. {@code competitorId}: a participant or a team ({@code teamNumber}). {@code position}: 1 for the best,
     * shared by those level. {@code place}: the medal, 1, 2 or 3, or 0 for none; tied competitors share it.
     * {@code tied}: in a tie for a medal that still waits, once the group is over. {@code decided}: its place came from
     * the mat manager's order or a tiebreak match. {@code losses}: matches lost (a draw is neither). {@code warnings} counts those away from any match too
     * ({@code offMatchWarnings}); {@code note}: one at least, of the staff.
     */
    public record Row(
            UUID competitorId,
            String name,
            Integer teamNumber,
            int wins,
            int losses,
            int points,
            int warnings,
            int offMatchWarnings,
            boolean note,
            int position,
            int place,
            boolean tied,
            boolean decided) {}
}
