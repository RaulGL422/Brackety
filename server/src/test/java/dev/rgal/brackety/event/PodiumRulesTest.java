package dev.rgal.brackety.event;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;

import org.junit.jupiter.api.Test;

class PodiumRulesTest {

    @Test
    void withoutPrizesNobodyGetsAMedal() {
        var none = new PodiumRules(
                1,
                1,
                2,
                PodiumRules.DEFAULT.tie(),
                PodiumRules.DEFAULT.criteria(),
                PodiumRules.DEFAULT.fallback(),
                PodiumRules.Prizes.NONE);
        assertFalse(none.givesMedals());
        for (var i = 0; i < 6; i++) {
            assertEquals(0, none.medal(i));
        }
        assertEquals(1, PodiumRules.DEFAULT.medal(0));
        assertEquals(0, PodiumRules.DEFAULT.withPrizes(PodiumRules.Prizes.NONE).medal(0));
    }
}
