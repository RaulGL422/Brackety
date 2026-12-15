package dev.rgal.brackety.league;

import dev.rgal.brackety.event.Event;
import dev.rgal.brackety.event.EventAccess;
import dev.rgal.brackety.event.EventCategory;
import dev.rgal.brackety.event.EventCategoryRepository;
import dev.rgal.brackety.event.EventOptionsService;
import dev.rgal.brackety.event.EventOrganization;
import dev.rgal.brackety.event.EventOrganizationRepository;
import dev.rgal.brackety.event.EventStaff;
import dev.rgal.brackety.event.EventStaffRepository;
import dev.rgal.brackety.event.Mat;
import dev.rgal.brackety.event.MatRepository;
import dev.rgal.brackety.league.dto.LeagueDtos.Carry;
import java.util.HashSet;
import java.util.List;
import java.util.UUID;
import org.springframework.stereotype.Component;

/**
 * What a new phase inherits from the one it comes from: the staff who last and their permissions, the mats (with
 * their mat manager if they stay), the categories, the clubs and the advanced options. The entries do not pass: each
 * person re-enrols.
 */
@Component
public class PhaseCarryOver {

    private final EventStaffRepository staff;
    private final EventAccess access;
    private final MatRepository mats;
    private final EventCategoryRepository categories;
    private final EventOrganizationRepository organizations;
    private final EventOptionsService options;

    PhaseCarryOver(
            EventStaffRepository staff,
            EventAccess access,
            MatRepository mats,
            EventCategoryRepository categories,
            EventOrganizationRepository organizations,
            EventOptionsService options) {
        this.options = options;
        this.staff = staff;
        this.access = access;
        this.mats = mats;
        this.categories = categories;
        this.organizations = organizations;
    }

    /** As before the assistant: everything but the tests. */
    void copy(Event source, UUID to) {
        copy(source, to, Carry.DEFAULT, null, null);
    }

    /**
     * What «Qué se trae» says (docs/producto/asistente-eventos.md). {@code mats}: how many the new phase has (null: as
     * many as this one). {@code matManagers}: each mat's, in order (null: each keeps its own if they come too); the
     * caller checks them once the team is in.
     */
    public void copy(Event source, UUID to, Carry carry, Integer matCount, List<UUID> matManagers) {
        var from = source.getId();
        options.set(to, options.of(source));
        var kept = new HashSet<UUID>();
        if (carry.staff()) {
            var lasting = staff.findLastingByEventId(from);
            for (var member : lasting) {
                staff.save(new EventStaff(to, member.getAccountId(), member.getRole()));
                kept.add(member.getAccountId());
            }
            staff.flush();
            access.copyPermissions(from, to);
        }
        var sourceMats = mats.findByEventIdOrderByNumber(from);
        var count = matCount == null ? sourceMats.size() : matCount;
        for (int number = 1; number <= count; number++) {
            UUID matManager;
            if (matManagers != null) {
                matManager = number <= matManagers.size() ? matManagers.get(number - 1) : null;
            } else {
                var before =
                        number <= sourceMats.size() ? sourceMats.get(number - 1).getMatManagerAccountId() : null;
                matManager = kept.contains(before) ? before : null;
            }
            mats.save(new Mat(to, number, matManager));
        }
        if (carry.categories()) {
            for (var c : categories.findByEventIdOrderByMinAge(from)) {
                categories.save(c.copyFor(to));
            }
        } else {
            categories.save(EventCategory.forAllAges(to, NewEventService.ALL_AGES));
        }
        if (carry.organizations()) {
            for (var o : organizations.findByEventIdOrderByName(from)) {
                organizations.save(new EventOrganization(to, o.getOrganization()));
            }
        }
    }
}
