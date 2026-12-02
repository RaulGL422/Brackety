package dev.rgal.brackety.event;

import dev.rgal.brackety.auth.RequiresVerifiedEmail;
import dev.rgal.brackety.common.CurrentAccount;
import dev.rgal.brackety.event.dto.CategoriesRequest;
import dev.rgal.brackety.event.dto.EventSettingsRequest;
import dev.rgal.brackety.event.dto.EventSettingsResponse;
import dev.rgal.brackety.event.dto.EventSettingsResponse.CategoryResponse;
import dev.rgal.brackety.event.dto.EventSettingsResponse.OrganizationResponse;
import dev.rgal.brackety.event.dto.EventSettingsResponse.TestResponse;
import dev.rgal.brackety.event.dto.MeasureRules;
import dev.rgal.brackety.event.dto.MeasureRulesRequest;
import dev.rgal.brackety.event.dto.MyEventResponse;
import dev.rgal.brackety.event.dto.OrganizationsRequest;
import dev.rgal.brackety.event.dto.PhaseView;
import dev.rgal.brackety.event.dto.ReopenPhaseRequest;
import dev.rgal.brackety.event.dto.TestsRequest;
import dev.rgal.brackety.event.dto.WarningReasons;
import dev.rgal.brackety.event.dto.WarningReasonsRequest;
import jakarta.validation.Valid;
import jakarta.validation.constraints.Size;
import java.util.List;
import java.util.UUID;
import org.springframework.http.HttpStatus;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/v1/events")
@RequiresVerifiedEmail
class EventController {

    private final EventService events;
    private final EventCategoryService categories;
    private final EventTestService tests;
    private final EventOrganizationService organizations;
    private final StaffNames staffNames;
    private final EventPhase phase;

    EventController(
            EventService events,
            EventCategoryService categories,
            EventTestService tests,
            EventOrganizationService organizations,
            StaffNames staffNames,
            EventPhase phase) {
        this.staffNames = staffNames;
        this.phase = phase;
        this.events = events;
        this.categories = categories;
        this.tests = tests;
        this.organizations = organizations;
    }

    @GetMapping
    List<MyEventResponse> myEvents(@AuthenticationPrincipal Jwt jwt) {
        return events.myEvents(CurrentAccount.id(jwt));
    }

    @GetMapping("/{eventId}/phase")
    PhaseView phase(@PathVariable UUID eventId, @AuthenticationPrincipal Jwt jwt) {
        return phase.view(eventId, CurrentAccount.id(jwt));
    }

    @PostMapping("/{eventId}/phase/start")
    PhaseView startPhase(@PathVariable UUID eventId, @AuthenticationPrincipal Jwt jwt) {
        return phase.start(eventId, CurrentAccount.id(jwt));
    }

    @PostMapping("/{eventId}/phase/finish")
    PhaseView finishPhase(@PathVariable UUID eventId, @AuthenticationPrincipal Jwt jwt) {
        return phase.finish(eventId, CurrentAccount.id(jwt));
    }

    @PostMapping("/{eventId}/phase/reopen")
    PhaseView reopenPhase(
            @PathVariable UUID eventId,
            @Valid @RequestBody ReopenPhaseRequest request,
            @AuthenticationPrincipal Jwt jwt) {
        return phase.reopen(eventId, CurrentAccount.id(jwt), request.reason());
    }

    @GetMapping("/{eventId}/settings")
    EventSettingsResponse settings(@PathVariable UUID eventId, @AuthenticationPrincipal Jwt jwt) {
        return events.settings(eventId, CurrentAccount.id(jwt));
    }

    @PutMapping("/{eventId}/settings")
    EventSettingsResponse updateSettings(
            @PathVariable UUID eventId,
            @Valid @RequestBody EventSettingsRequest request,
            @AuthenticationPrincipal Jwt jwt) {
        return events.updateSettings(eventId, CurrentAccount.id(jwt), request);
    }

    @PutMapping("/{eventId}/warning-reasons")
    WarningReasons warningReasons(
            @PathVariable UUID eventId,
            @Valid @RequestBody WarningReasonsRequest request,
            @AuthenticationPrincipal Jwt jwt) {
        return events.updateWarningReasons(eventId, CurrentAccount.id(jwt), request);
    }

    @PutMapping("/{eventId}/measures")
    MeasureRules measures(
            @PathVariable UUID eventId, @RequestBody MeasureRulesRequest request, @AuthenticationPrincipal Jwt jwt) {
        return events.updateMeasures(eventId, CurrentAccount.id(jwt), request);
    }

    @PutMapping("/{eventId}/categories")
    List<CategoryResponse> updateCategories(
            @PathVariable UUID eventId,
            @Valid @RequestBody CategoriesRequest request,
            @AuthenticationPrincipal Jwt jwt) {
        return categories.update(eventId, CurrentAccount.id(jwt), request);
    }

    /** The event's tests (Trofeo de Navidad), all of them; only the club. */
    @PutMapping("/{eventId}/tests")
    List<TestResponse> updateTests(
            @PathVariable UUID eventId, @Valid @RequestBody TestsRequest request, @AuthenticationPrincipal Jwt jwt) {
        return tests.update(eventId, CurrentAccount.id(jwt), request);
    }

    @PutMapping("/{eventId}/organizations")
    List<OrganizationResponse> updateOrganizations(
            @PathVariable UUID eventId,
            @Valid @RequestBody OrganizationsRequest request,
            @AuthenticationPrincipal Jwt jwt) {
        return organizations.update(eventId, CurrentAccount.id(jwt), request);
    }

    /** The person behind a staff account in this event; a blank name removes it. Only the club. */
    @PutMapping("/{eventId}/staff/{accountId}/name")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    void updateStaffName(
            @PathVariable UUID eventId,
            @PathVariable UUID accountId,
            @Valid @RequestBody StaffNameRequest request,
            @AuthenticationPrincipal Jwt jwt) {
        staffNames.set(eventId, CurrentAccount.id(jwt), accountId, request.name());
    }

    record StaffNameRequest(@Size(max = 80) String name) {}
}
