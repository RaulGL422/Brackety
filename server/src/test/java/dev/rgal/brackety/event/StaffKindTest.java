package dev.rgal.brackety.event;

import static dev.rgal.brackety.event.EventPermission.CONTROL;
import static dev.rgal.brackety.event.EventPermission.GROUPS;
import static dev.rgal.brackety.event.EventPermission.MEASURES;
import static dev.rgal.brackety.event.EventPermission.MOVE_GROUPS;
import static dev.rgal.brackety.event.EventPermission.OWN_MAT;
import static dev.rgal.brackety.event.EventPermission.PARTICIPANTS;
import static dev.rgal.brackety.event.EventPermission.PERSONAL_DATA;
import static dev.rgal.brackety.event.EventPermission.PHASE;
import static dev.rgal.brackety.event.EventPermission.PODIUMS;
import static dev.rgal.brackety.event.EventPermission.REVIEWS;
import static dev.rgal.brackety.event.EventPermission.TEAMS;
import static dev.rgal.brackety.event.EventPermission.VIEW;
import static org.assertj.core.api.Assertions.assertThat;

import java.util.Set;
import org.junit.jupiter.api.Test;

/** The same sets as the app's «Tipo de ayudante» (permission_picker.dart). */
class StaffKindTest {

    @Test
    void eachKindOfTheAppIsItself() {
        assertThat(StaffKind.of(Set.of(
                        VIEW, GROUPS, TEAMS, MEASURES, PHASE, CONTROL, REVIEWS, PARTICIPANTS, MOVE_GROUPS, PODIUMS)))
                .containsExactly(StaffKind.ADMIN);
        assertThat(StaffKind.of(Set.of(VIEW, CONTROL, REVIEWS, MOVE_GROUPS))).containsExactly(StaffKind.CONTROL_DESK);
        assertThat(StaffKind.of(Set.of(OWN_MAT))).containsExactly(StaffKind.MAT);
        assertThat(StaffKind.of(Set.of(VIEW, GROUPS, TEAMS, MEASURES))).containsExactly(StaffKind.GROUP_MAKER);
        assertThat(StaffKind.of(Set.of(PARTICIPANTS, MEASURES))).containsExactly(StaffKind.ENTRIES);
        assertThat(StaffKind.of(Set.of(VIEW, PODIUMS))).containsExactly(StaffKind.PODIUM_HELPER);
        assertThat(StaffKind.of(Set.of(VIEW))).containsExactly(StaffKind.VIEWER);
    }

    @Test
    void theDefaultsOfEachRoleHaveAKind() {
        assertThat(StaffKind.of(EventPermission.defaults(Set.of(EventRole.GROUPER))))
                .containsExactly(StaffKind.GROUP_MAKER);
        assertThat(StaffKind.of(EventPermission.defaults(Set.of(EventRole.MAT_MANAGER))))
                .containsExactly(StaffKind.MAT);
        assertThat(StaffKind.of(EventPermission.defaults(Set.of(EventRole.GROUPER, EventRole.MAT_MANAGER))))
                .containsExactlyInAnyOrder(StaffKind.GROUP_MAKER, StaffKind.MAT);
    }

    @Test
    void aMixOfTheirOwnIsEveryKindItCovers() {
        assertThat(StaffKind.of(Set.of(OWN_MAT, PERSONAL_DATA))).containsExactly(StaffKind.MAT);
        assertThat(StaffKind.of(Set.of(VIEW, MEASURES))).containsExactly(StaffKind.VIEWER);
        assertThat(StaffKind.of(Set.of(MEASURES))).isEmpty();
        assertThat(StaffKind.of(Set.of())).isEmpty();
    }
}
