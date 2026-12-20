package dev.rgal.brackety.event;

import static dev.rgal.brackety.event.EventPermission.CONTROL;
import static dev.rgal.brackety.event.EventPermission.GROUPS;
import static dev.rgal.brackety.event.EventPermission.MEASURES;
import static dev.rgal.brackety.event.EventPermission.MOVE_GROUPS;
import static dev.rgal.brackety.event.EventPermission.OWN_MAT;
import static dev.rgal.brackety.event.EventPermission.PARTICIPANTS;
import static dev.rgal.brackety.event.EventPermission.PHASE;
import static dev.rgal.brackety.event.EventPermission.PODIUMS;
import static dev.rgal.brackety.event.EventPermission.REVIEWS;
import static dev.rgal.brackety.event.EventPermission.TEAMS;
import static dev.rgal.brackety.event.EventPermission.VIEW;

import java.util.Arrays;
import java.util.EnumSet;
import java.util.Set;

/** The kinds of helper of «Personal», as the app names them: who a document is shared with. */
public enum StaffKind {
    ADMIN(GROUPS, TEAMS, MEASURES, PHASE, CONTROL, REVIEWS, PARTICIPANTS, MOVE_GROUPS, PODIUMS),
    CONTROL_DESK(CONTROL, REVIEWS, MOVE_GROUPS),
    MAT(OWN_MAT),
    GROUP_MAKER(GROUPS, TEAMS, MEASURES),
    ENTRIES(PARTICIPANTS, MEASURES),
    PODIUM_HELPER(PODIUMS),
    VIEWER();

    /** Without VIEW, which goes along with several of them and tells nothing apart. */
    private final Set<EventPermission> permissions;

    StaffKind(EventPermission... permissions) {
        this.permissions = EnumSet.noneOf(EventPermission.class);
        this.permissions.addAll(Arrays.asList(permissions));
    }

    /** The kind these permissions are exactly; with a mix of their own, every kind they cover. */
    public static Set<StaffKind> of(Set<EventPermission> granted) {
        var own = EnumSet.noneOf(EventPermission.class);
        own.addAll(granted);
        own.remove(VIEW);
        var exact = EnumSet.noneOf(StaffKind.class);
        var covered = EnumSet.noneOf(StaffKind.class);
        for (var kind : values()) {
            if (kind == VIEWER) {
                continue;
            }
            if (kind.permissions.equals(own)) {
                exact.add(kind);
            } else if (own.containsAll(kind.permissions)) {
                covered.add(kind);
            }
        }
        var kinds = exact.isEmpty() ? covered : exact;
        if (kinds.isEmpty() && granted.contains(VIEW)) {
            kinds.add(VIEWER);
        }
        return kinds;
    }
}
