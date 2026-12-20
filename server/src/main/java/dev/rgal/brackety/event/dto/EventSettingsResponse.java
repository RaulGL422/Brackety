package dev.rgal.brackety.event.dto;

import com.fasterxml.jackson.annotation.JsonUnwrapped;
import dev.rgal.brackety.event.CategoryDivision;
import dev.rgal.brackety.event.EventCategory;
import dev.rgal.brackety.event.EventCategory.Format;
import dev.rgal.brackety.event.EventCategory.MatMode;
import dev.rgal.brackety.event.EventOptions;
import dev.rgal.brackety.event.EventOrganization;
import dev.rgal.brackety.event.EventPermission;
import dev.rgal.brackety.event.EventRole;
import dev.rgal.brackety.event.Modality;
import dev.rgal.brackety.event.PodiumRules;
import dev.rgal.brackety.event.ScoringRules;
import java.time.LocalDate;
import java.util.List;
import java.util.Set;
import java.util.UUID;

public record EventSettingsResponse(
        String name,
        LocalDate date,
        int matchSeconds,
        int pointsLimit,
        List<MatSettings> mats,
        List<StaffMember> matManagers,
        List<StaffMember> staff,
        List<CategoryResponse> categories,
        List<OrganizationResponse> organizations,
        int attendancePoints,
        int phaseNumber,
        String discipline,
        int teamMatchSeconds,
        int teamPointsLimit,
        int minRestSeconds,
        MeasureRules measures,
        WarningReasons warningReasons,
        ScoringRules scoring,
        List<TestResponse> tests,
        @JsonUnwrapped EventOptions options,
        String place) {

    /** For a helper: everything but who the staff are and their sign-ins. */
    public EventSettingsResponse withoutStaff() {
        return new EventSettingsResponse(
                name,
                date,
                matchSeconds,
                pointsLimit,
                mats,
                List.of(),
                List.of(),
                categories,
                organizations,
                attendancePoints,
                phaseNumber,
                discipline,
                teamMatchSeconds,
                teamPointsLimit,
                minRestSeconds,
                measures,
                warningReasons,
                scoring,
                tests,
                options,
                place);
    }

    /**
     * A test of the event (Trofeo de Navidad): {@code matchSeconds} 0, no clock; {@code pointsLimit} 0, no limit. A
     * category's variant has {@code variantOf} (its test) and {@code categoryId}.
     */
    public record TestResponse(
            UUID id,
            String name,
            int matchSeconds,
            int pointsLimit,
            ScoringRules scoring,
            int minRestSeconds,
            List<String> warningReasons,
            UUID variantOf,
            UUID categoryId,
            String sportCode,
            PodiumRules tieRules,
            boolean includeGeneralReasons) {

        public static TestResponse of(Modality m) {
            return new TestResponse(
                    m.getId(),
                    m.getName(),
                    m.individual().matchSeconds(),
                    m.individual().pointsLimit(),
                    m.scoring(),
                    m.getMinRestSeconds(),
                    m.getOwnWarningReasons(),
                    m.getVariantOf(),
                    m.getCategoryId(),
                    m.getSportCode(),
                    m.getTieRules(),
                    m.isIncludeGeneralReasons());
        }
    }

    public record OrganizationResponse(UUID id, String name, String shortName) {

        public static OrganizationResponse of(EventOrganization o) {
            return new OrganizationResponse(o.getId(), o.getName(), o.getShortName());
        }
    }

    public record MatSettings(UUID id, int number, UUID matManagerId) {}

    /**
     * {@code personName}: who is behind the account in this event, set by the club; null until then. {@code roles}:
     * the account's roles in the event. {@code permissions}: what the club lets them do (F1-7 C). {@code thisPhaseOnly}: a
     * new phase does not bring them.
     */
    public record StaffMember(
            UUID id,
            String username,
            String personName,
            List<EventRole> roles,
            Set<EventPermission> permissions,
            boolean thisPhaseOnly) {}

    /**
     * {@code teamSize} is null in an individual category. {@code allAges}: the one the event was born with, which the
     * club's first own category replaces.
     */
    public record CategoryResponse(
            UUID id,
            String name,
            int minAge,
            int maxAge,
            Format format,
            Integer teamSize,
            int minGroupSize,
            int maxGroupSize,
            boolean returnLeg,
            Integer matchSeconds,
            List<UUID> testIds,
            boolean allAges,
            MatMode matMode,
            PodiumRules podium,
            List<CategoryDivision> divisions) {

        public static CategoryResponse of(EventCategory c) {
            return of(c, c.getTestIds());
        }

        /** {@code testIds}: empty for an event without tests, so its settings do not read them. */
        public static CategoryResponse of(EventCategory c, List<UUID> testIds) {
            return new CategoryResponse(
                    c.getId(),
                    c.getName(),
                    c.getMinAge(),
                    c.getMaxAge(),
                    c.getFormat(),
                    c.getTeamSize(),
                    c.getMinGroupSize(),
                    c.getMaxGroupSize(),
                    c.isReturnLeg(),
                    c.getMatchSeconds(),
                    testIds,
                    c.isAllAges(),
                    c.getMatMode(),
                    c.getPodium(),
                    c.getDivisions());
        }
    }
}
