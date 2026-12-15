package dev.rgal.brackety.event;

import dev.rgal.brackety.auth.account.Account;
import dev.rgal.brackety.auth.account.AccountRepository;
import dev.rgal.brackety.event.dto.EventSettingsResponse;
import dev.rgal.brackety.event.dto.EventSettingsResponse.CategoryResponse;
import dev.rgal.brackety.event.dto.EventSettingsResponse.MatSettings;
import dev.rgal.brackety.event.dto.EventSettingsResponse.StaffMember;
import dev.rgal.brackety.event.dto.EventSettingsResponse.TestResponse;
import dev.rgal.brackety.event.dto.MeasureRules;
import dev.rgal.brackety.event.dto.WarningReasons;
import java.util.Comparator;
import java.util.EnumSet;
import java.util.List;
import java.util.stream.Collectors;
import org.springframework.stereotype.Component;

/** The event's settings as the club sees them; helpers get them without the staff. */
@Component
class EventSettingsView {

    private final EventStaffRepository staff;
    private final MatRepository mats;
    private final EventCategoryRepository categories;
    private final EventOrganizationRepository organizations;
    private final AccountRepository accounts;
    private final StaffNames staffNames;
    private final EventAccess access;
    private final EventOptionsService options;

    EventSettingsView(
            EventStaffRepository staff,
            MatRepository mats,
            EventCategoryRepository categories,
            EventOrganizationRepository organizations,
            AccountRepository accounts,
            StaffNames staffNames,
            EventAccess access,
            EventOptionsService options) {
        this.staff = staff;
        this.mats = mats;
        this.categories = categories;
        this.organizations = organizations;
        this.accounts = accounts;
        this.staffNames = staffNames;
        this.access = access;
        this.options = options;
    }

    EventSettingsResponse of(Event event) {
        var eventCategories = categories.findByEventIdOrderByMinAge(event.getId());
        var names = staffNames.names(event.getId());
        var saved = access.savedPermissions(event.getId());
        var eventStaff = staff.findByEventId(event.getId());
        var thisPhaseOnly = eventStaff.stream()
                .filter(EventStaff::isThisPhaseOnly)
                .map(EventStaff::getAccountId)
                .collect(Collectors.toSet());
        var rolesByAccount = eventStaff.stream()
                .collect(Collectors.groupingBy(
                        EventStaff::getAccountId, Collectors.mapping(EventStaff::getRole, Collectors.toList())));
        // Everyone but the club itself, by sign-in.
        var people = accounts.findAllById(rolesByAccount.keySet()).stream()
                .filter(a -> !rolesByAccount.get(a.getId()).contains(EventRole.CLUB))
                .sorted(Comparator.comparing(Account::getEmail))
                .map(a -> new StaffMember(
                        a.getId(),
                        a.getEmail(),
                        names.get(a.getId()),
                        rolesByAccount.get(a.getId()).stream().sorted().toList(),
                        EventAccess.permissions(EnumSet.copyOf(rolesByAccount.get(a.getId())), saved.get(a.getId())),
                        a.isTemporary() || thisPhaseOnly.contains(a.getId())))
                .toList();
        var matManagers = people.stream()
                .filter(p -> p.permissions().contains(EventPermission.OWN_MAT))
                .toList();
        return new EventSettingsResponse(
                event.getName(),
                event.getEventDate(),
                event.modality().individual().matchSeconds(),
                event.modality().individual().pointsLimit(),
                mats.findByEventIdOrderByNumber(event.getId()).stream()
                        .map(m -> new MatSettings(m.getId(), m.getNumber(), m.getMatManagerAccountId()))
                        .toList(),
                matManagers,
                people,
                eventCategories.stream()
                        .map(c -> event.tests().isEmpty() ? CategoryResponse.of(c, List.of()) : CategoryResponse.of(c))
                        .toList(),
                EventOrganizationService.list(organizations, event.getId()),
                event.getAttendancePoints(),
                event.getPhaseNumber(),
                event.getSport().code(),
                event.modality().team().matchSeconds(),
                event.modality().team().pointsLimit(),
                event.modality().getMinRestSeconds(),
                MeasureRules.of(event),
                WarningReasons.of(event),
                event.modality().scoring(),
                event.modalities().stream().skip(1).map(TestResponse::of).toList(),
                options.of(event, eventCategories),
                event.setup().getPlace());
    }
}
