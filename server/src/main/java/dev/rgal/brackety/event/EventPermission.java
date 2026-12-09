package dev.rgal.brackety.event;

import java.util.EnumSet;
import java.util.Set;

/** What a helper or mat manager may do in an event (F1-7 C); the club may do everything. */
public enum EventPermission {
    /** Sees categories, groups, mats and matches without changing anything. */
    VIEW,
    GROUPS,
    TEAMS,
    MEASURES,
    OWN_MAT,
    PHASE,
    CONTROL,
    REVIEWS,
    DEVICE_IMPORT,
    PARTICIPANTS,
    /**
     * Sees the groups of every mat and moves a whole group to another, without the rest of the control panel (GR-4:
     * a mat manager the club trusts with it).
     */
    MOVE_GROUPS,
    /**
     * Exports the personal columns (birth date, age, measures) and the minors' ones (docs/producto/exportaciones.md);
     * without it they are not offered.
     */
    PERSONAL_DATA,
    /** Sees the finished groups and who gets each medal, nothing else: the helper at the medal table. */
    PODIUMS;

    /** Sees every mat and match: the control panel, the reviews or plain viewing. */
    public static boolean watchesMats(Set<EventPermission> granted) {
        return granted.contains(CONTROL) || granted.contains(REVIEWS) || granted.contains(VIEW);
    }

    /** Until the club chooses: a helper builds groups, teams and measures; a mat manager runs their mat. */
    public static Set<EventPermission> defaults(Set<EventRole> roles) {
        var permissions = EnumSet.noneOf(EventPermission.class);
        if (roles.contains(EventRole.CLUB)) {
            return EnumSet.allOf(EventPermission.class);
        }
        if (roles.contains(EventRole.GROUPER)) {
            permissions.addAll(EnumSet.of(GROUPS, TEAMS, MEASURES));
        }
        if (roles.contains(EventRole.MAT_MANAGER)) {
            permissions.add(OWN_MAT);
        }
        return permissions;
    }
}
