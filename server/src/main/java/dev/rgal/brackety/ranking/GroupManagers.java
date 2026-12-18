package dev.rgal.brackety.ranking;

import dev.rgal.brackety.event.EventAccess;
import dev.rgal.brackety.event.EventException;
import dev.rgal.brackety.event.EventPermission;
import dev.rgal.brackety.event.MatRepository;
import dev.rgal.brackety.grouping.FightGroup;
import java.util.UUID;
import org.springframework.stereotype.Component;

/** Who acts on a group's places (a tie, a warning away from a match): the club, control or the mat manager of its mat. */
@Component
class GroupManagers {

    private final EventAccess access;
    private final MatRepository mats;

    GroupManagers(EventAccess access, MatRepository mats) {
        this.access = access;
        this.mats = mats;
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
