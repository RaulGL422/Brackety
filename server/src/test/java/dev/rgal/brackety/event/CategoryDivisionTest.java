package dev.rgal.brackety.event;

import static org.assertj.core.api.Assertions.assertThat;

import dev.rgal.brackety.event.CategoryDivision.Measure;
import dev.rgal.brackety.participant.Sex;
import java.math.BigDecimal;
import java.util.List;
import org.junit.jupiter.api.Test;

class CategoryDivisionTest {

    private static final CategoryDivision UP_TO_40 = new CategoryDivision(Measure.WEIGHT, null, 40);
    private static final CategoryDivision OVER_40 = new CategoryDivision(Measure.WEIGHT, 40, null);

    @Test
    void theLimitBelongsToTheLowerClass() {
        assertThat(UP_TO_40.fits(null, new BigDecimal("40"), null)).isTrue();
        assertThat(OVER_40.fits(null, new BigDecimal("40"), null)).isFalse();
        assertThat(OVER_40.fits(null, new BigDecimal("40.1"), null)).isTrue();
        assertThat(UP_TO_40.fits(150, null, null)).isFalse();
        assertThat(new CategoryDivision(Measure.HEIGHT, 140, null).fits(141, null, null))
                .isTrue();
    }

    @Test
    void onlyClassesOfOneMeasureThatDoNotMeetAreApart() {
        assertThat(CategoryDivision.apart(UP_TO_40, OVER_40)).isTrue();
        assertThat(CategoryDivision.apart(UP_TO_40, new CategoryDivision(Measure.WEIGHT, null, 50)))
                .isFalse();
        assertThat(CategoryDivision.apart(UP_TO_40, new CategoryDivision(Measure.HEIGHT, 40, null)))
                .isFalse();
        assertThat(CategoryDivision.apart(UP_TO_40, (CategoryDivision) null)).isFalse();
    }

    @Test
    void sexAndWeightTogetherNeedBothToFit() {
        var women = new CategoryDivision(Measure.SEX, null, null, Sex.FEMALE);
        var men = new CategoryDivision(Measure.SEX, null, null, Sex.MALE);
        assertThat(women.fits(null, null, Sex.FEMALE)).isTrue();
        assertThat(women.fits(null, null, Sex.MALE)).isFalse();
        assertThat(women.fits(null, null, null)).isFalse();
        assertThat(women.known(null, null, null)).isFalse();
        assertThat(CategoryDivision.apart(women, men)).isTrue();
        assertThat(CategoryDivision.apart(List.of(women, UP_TO_40), List.of(men, UP_TO_40)))
                .isTrue();
        assertThat(CategoryDivision.apart(
                        List.of(women, UP_TO_40), List.of(women, new CategoryDivision(Measure.WEIGHT, null, 50))))
                .isFalse();
        assertThat(CategoryDivision.apart(List.of(), List.of(men))).isFalse();
    }
}
