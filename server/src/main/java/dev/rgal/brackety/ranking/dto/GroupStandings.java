package dev.rgal.brackety.ranking.dto;

import java.util.List;
import java.util.UUID;

/**
 * A group's places counting every test (Trofeo de Navidad). {@code complete}: every match is over, so the places are
 * final. {@code awaitsReferee}: over, and a tie for first or second waits for the referee.
 */
public record GroupStandings(UUID groupId, int groupNumber, boolean complete, boolean awaitsReferee, List<Row> rows) {

    /**
     * Best first. {@code competitorId}: a participant or a team ({@code teamNumber}). {@code place}: 1, 2 or 3 (every
     * place below is third); tied competitors share it. {@code tied}: in a tie for first or second the referee must
     * break, once the group is over.
     */
    public record Row(
            UUID competitorId,
            String name,
            Integer teamNumber,
            int wins,
            int points,
            int warnings,
            int place,
            boolean tied) {}
}
