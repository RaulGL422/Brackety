package dev.rgal.brackety.event;

import static org.assertj.core.api.Assertions.assertThat;

import dev.rgal.brackety.event.CategoryDivision.Measure;
import java.math.BigDecimal;
import org.junit.jupiter.api.Test;

class CategoryDivisionTest {

    private static final CategoryDivision UP_TO_40 = new CategoryDivision(Measure.WEIGHT, null, 40);
    private static final CategoryDivision OVER_40 = new CategoryDivision(Measure.WEIGHT, 40, null);

    @Test
    void theLimitBelongsToTheLowerClass() {
        assertThat(UP_TO_40.fits(null, new BigDecimal("40"))).isTrue();
        assertThat(OVER_40.fits(null, new BigDecimal("40"))).isFalse();
        assertThat(OVER_40.fits(null, new BigDecimal("40.1"))).isTrue();
        assertThat(UP_TO_40.fits(150, null)).isFalse();
        assertThat(new CategoryDivision(Measure.HEIGHT, 140, null).fits(141, null))
                .isTrue();
    }

    @Test
    void onlyClassesOfOneMeasureThatDoNotMeetAreApart() {
        assertThat(CategoryDivision.apart(UP_TO_40, OVER_40)).isTrue();
        assertThat(CategoryDivision.apart(UP_TO_40, new CategoryDivision(Measure.WEIGHT, null, 50)))
                .isFalse();
        assertThat(CategoryDivision.apart(UP_TO_40, new CategoryDivision(Measure.HEIGHT, 40, null)))
                .isFalse();
        assertThat(CategoryDivision.apart(UP_TO_40, null)).isFalse();
    }
}
