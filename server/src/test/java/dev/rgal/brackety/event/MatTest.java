package dev.rgal.brackety.event;

import static org.assertj.core.api.Assertions.assertThat;

import java.time.Instant;
import java.util.UUID;
import org.junit.jupiter.api.Test;

/** A mat out of use (F1-1): it keeps when and with whom, and a mat manager from the settings puts it back in use. */
class MatTest {

    private final UUID matManager = UUID.randomUUID();
    private final Instant at = Instant.parse("2027-01-24T10:00:00Z");

    @Test
    void disablingKeepsItsMatManagerForLaterAndEnablingGivesItBack() {
        var mat = new Mat(UUID.randomUUID(), 1, matManager);

        mat.disable(at);
        assertThat(mat.isDisabled()).isTrue();
        assertThat(mat.getMatManagerAccountId()).isNull();
        assertThat(mat.getDisabledAt()).isEqualTo(at);
        assertThat(mat.getDisabledMatManagerAccountId()).isEqualTo(matManager);

        mat.enable();
        assertThat(mat.isDisabled()).isFalse();
        assertThat(mat.getMatManagerAccountId()).isEqualTo(matManager);
        assertThat(mat.getDisabledMatManagerAccountId()).isNull();
    }

    @Test
    void aMatManagerFromTheSettingsPutsItBackInUseButNoMatManagerLeavesItOut() {
        var mat = new Mat(UUID.randomUUID(), 1, matManager);
        mat.disable(at);

        mat.assignMatManager(null);
        assertThat(mat.isDisabled()).isTrue();

        var other = UUID.randomUUID();
        mat.assignMatManager(other);
        assertThat(mat.isDisabled()).isFalse();
        assertThat(mat.getMatManagerAccountId()).isEqualTo(other);
        assertThat(mat.getDisabledMatManagerAccountId()).isNull();
    }
}
