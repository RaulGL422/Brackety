package dev.rgal.brackety.grouping;

import dev.rgal.brackety.event.Event;
import dev.rgal.brackety.event.EventCategory;
import dev.rgal.brackety.event.EventException;
import dev.rgal.brackety.event.EventOptionsService;
import dev.rgal.brackety.event.Mat;
import dev.rgal.brackety.event.MatRepository;
import java.time.Clock;
import java.util.Collections;
import java.util.UUID;
import org.springframework.stereotype.Component;

/** Sends a group to its mat: from then on it has matches to play. The event is locked by the caller. */
@Component
class GroupDispatch {

    private final GroupMemberRepository members;
    private final MatchRepository matches;
    private final MatRepository mats;
    private final MatSchedule schedule;
    private final EventOptionsService options;
    private final Clock clock;

    GroupDispatch(
            GroupMemberRepository members,
            MatchRepository matches,
            MatRepository mats,
            MatSchedule schedule,
            EventOptionsService options,
            Clock clock) {
        this.members = members;
        this.matches = matches;
        this.mats = mats;
        this.schedule = schedule;
        this.options = options;
        this.clock = clock;
    }

    /** To {@code matId}, or to the mat that will be free first if null. */
    Mat matFor(Event event, UUID matId) {
        if (matId == null) {
            return schedule.soonestFree(event, clock.instant())
                    .orElseThrow(
                            () -> EventException.conflict("NO_MAT_MANAGER_ON_MATS", "No mat has a mat manager yet."));
        }
        var mat = mats.findById(matId)
                .filter(m -> m.getEventId().equals(event.getId()))
                .orElseThrow(() -> EventException.invalid("That mat is not in this event."));
        // Without a mat manager yet it still takes groups (Raul, 2026-11-22): only a disabled mat does not.
        if (mat.isDisabled()) {
            throw EventException.conflict("MAT_DISABLED", "That mat is disabled.");
        }
        return mat;
    }

    /** A category whose matches go to the free mats (MatchPool) gives its groups no mat; any other, one each. */
    boolean sharesMats(Event event, EventCategory category) {
        return options.sharesMats(event, category);
    }

    /** {@code mat}: null if its matches go to the free mats. */
    void send(FightGroup group, EventCategory category, Mat mat) {
        var matId = mat == null ? null : mat.getId();
        group.sendTo(matId);
        var order = members.findByGroupIdInOrderByPosition(Collections.singleton(group.getId()));
        // Every test, one after the other, with the same pairs (Trofeo de Navidad); none: the event's own rules.
        var tests = category.getTestIds().isEmpty() ? Collections.<UUID>singletonList(null) : category.getTestIds();
        var pairs = RoundRobin.pairs(order.size(), category.isReturnLeg());
        var index = 0;
        for (var test : tests) {
            for (var pair : pairs) {
                var red = order.get(pair.red());
                matches.save(new Match(
                        group.getEventId(),
                        group.getId(),
                        matId,
                        index++,
                        red.getCompetitorId(),
                        order.get(pair.blue()).getCompetitorId(),
                        red.getTeamId() != null,
                        test));
            }
        }
    }
}
