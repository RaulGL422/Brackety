package dev.rgal.brackety.ranking;

import dev.rgal.brackety.event.EventAccess;
import dev.rgal.brackety.event.EventException;
import dev.rgal.brackety.event.EventPermission;
import dev.rgal.brackety.event.MatRepository;
import dev.rgal.brackety.grouping.FightGroup;
import dev.rgal.brackety.grouping.FightGroupRepository;
import java.util.UUID;
import org.springframework.stereotype.Component;

/**
 * Who sees a group's places, and who acts on them (a tie, a warning away from a match): the club, control or the mat
 * manager of its mat.
 */
@Component
class GroupManagers {

    private final EventAccess access;
    private final MatRepository mats;
    private final FightGroupRepository groups;

    GroupManagers(EventAccess access, MatRepository mats, FightGroupRepository groups) {
        this.access = access;
        this.mats = mats;
        this.groups = groups;
    }

    void requireViewer(UUID eventId, UUID accountId) {
        access.require(
                eventId,
                accountId,
                EventPermission.VIEW,
                EventPermission.CONTROL,
                EventPermission.REVIEWS,
                EventPermission.GROUPS,
                EventPermission.OWN_MAT);
    }

    FightGroup group(UUID eventId, UUID groupId) {
        return groups.findById(groupId)
                .filter(g -> g.getEventId().equals(eventId))
                .orElseThrow(EventException::notFound);
    }

    void require(UUID eventId, FightGroup group, UUID accountId) {
        if (access.has(eventId, accountId, EventPermission.CONTROL)) {
            return;
        }
        var ownMat = group.getMatId() != null
                && access.has(eventId, accountId, EventPermission.OWN_MAT)
                && mats.findById(group.getMatId())
                        .map(m -> accountId.equals(m.getMatManagerAccountId()))
                        .orElse(false);
        if (!ownMat) {
            throw EventException.forbidden();
        }
    }
}
