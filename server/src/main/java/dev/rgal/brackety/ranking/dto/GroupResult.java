package dev.rgal.brackety.ranking.dto;

import java.time.Instant;
import java.util.List;
import java.util.UUID;

/**
 * A group in the club's «Resultados»: its places so far and how far it is. {@code state}: TODO (no match begun), LIVE
 * or DONE; {@code played} of its {@code matches}, tiebreak ones included. {@code pendingTie}: as in
 * {@link GroupStandings}.
 */
public record GroupResult(
        UUID groupId,
        UUID categoryId,
        String categoryName,
        int groupNumber,
        Integer matNumber,
        String state,
        int played,
        int matches,
        Instant finishedAt,
        GroupStandings.PendingTie pendingTie,
        List<Row> rows) {

    /**
     * Best first. {@code position}: 1 for the best, shared by those level; {@code place}: the medal, 1 to 3, or 0.
     * {@code members}: a team's people; empty otherwise. {@code wins}, {@code points} and {@code warnings}: as in the
     * group's table.
     */
    public record Row(
            UUID competitorId,
            String name,
            Integer teamNumber,
            List<String> members,
            String club,
            int wins,
            int points,
            int warnings,
            int position,
            int place,
            boolean tied) {}
}
