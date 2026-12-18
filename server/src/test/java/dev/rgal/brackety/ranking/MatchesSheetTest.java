package dev.rgal.brackety.ranking;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.when;

import dev.rgal.brackety.grouping.Competitor;
import dev.rgal.brackety.grouping.Match;
import java.util.List;
import java.util.UUID;
import org.junit.jupiter.api.Test;

class MatchesSheetTest {

    private final Competitor red = competitor("Lucía García");
    private final Competitor blue = competitor("Martina López");

    @Test
    void aTieTheMatManagerDecidedNamesTheWinnerNotADraw() {
        assertThat(MatchesSheet.winner(finished(4, 4, null, "BLUE"), red, blue)).isEqualTo("Martina López");
    }

    @Test
    void theDisqualifiedSideLosesWithMorePoints() {
        assertThat(MatchesSheet.winner(finished(6, 3, "RED", "BLUE"), red, blue))
                .isEqualTo("Martina López");
        assertThat(MatchesSheet.winner(finished(6, 3, "RED", null), red, blue)).isEqualTo("Martina López");
    }

    @Test
    void aDrawWithoutWinnerSaysSo() {
        assertThat(MatchesSheet.winner(finished(2, 2, null, null), red, blue)).isEqualTo("Empate");
    }

    private static Match finished(int redScore, int blueScore, String disqualified, String winner) {
        var m = mock(Match.class);
        when(m.getStatus()).thenReturn(Match.Status.FINISHED);
        when(m.getRedScore()).thenReturn(redScore);
        when(m.getBlueScore()).thenReturn(blueScore);
        when(m.getDisqualifiedSide()).thenReturn(disqualified);
        when(m.getWinnerSide()).thenReturn(winner);
        return m;
    }

    private static Competitor competitor(String name) {
        return new Competitor(UUID.randomUUID(), name, null, List.of(), List.of(), List.of(), null);
    }
}
