package dev.rgal.brackety.league;

import dev.rgal.brackety.event.Event;
import dev.rgal.brackety.event.EventAccess;
import dev.rgal.brackety.event.EventCategoryRepository;
import dev.rgal.brackety.event.EventOptionsService;
import dev.rgal.brackety.event.EventOrganization;
import dev.rgal.brackety.event.EventOrganizationRepository;
import dev.rgal.brackety.event.EventStaff;
import dev.rgal.brackety.event.EventStaffRepository;
import dev.rgal.brackety.event.Mat;
import dev.rgal.brackety.event.MatRepository;
import java.util.UUID;
import java.util.stream.Collectors;
import org.springframework.stereotype.Component;

/**
 * What a new phase inherits from the one it comes from: the staff who last and their permissions, the mats (with
 * their mat manager if they stay), the categories, the clubs and the advanced options. The entries do not pass: each
 * person re-enrols.
 */
@Component
class PhaseCarryOver {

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

    void copy(Event source, UUID to) {
        var from = source.getId();
        options.set(to, options.of(source));
        var lasting = staff.findLastingByEventId(from);
        for (var member : lasting) {
            staff.save(new EventStaff(to, member.getAccountId(), member.getRole()));
        }
        staff.flush();
        access.copyPermissions(from, to);
        var kept = lasting.stream().map(EventStaff::getAccountId).collect(Collectors.toSet());
        for (var mat : mats.findByEventIdOrderByNumber(from)) {
            var matManager = kept.contains(mat.getMatManagerAccountId()) ? mat.getMatManagerAccountId() : null;
            mats.save(new Mat(to, mat.getNumber(), matManager));
        }
        for (var c : categories.findByEventIdOrderByMinAge(from)) {
            categories.save(c.copyFor(to));
        }
        for (var o : organizations.findByEventIdOrderByName(from)) {
            organizations.save(new EventOrganization(to, o.getOrganization()));
        }
    }
}
