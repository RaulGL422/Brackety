package dev.rgal.brackety.eventpackage;

import com.fasterxml.jackson.annotation.JsonInclude;
import dev.rgal.brackety.event.EventCategory;
import dev.rgal.brackety.event.EventKind;
import dev.rgal.brackety.event.EventPermission;
import dev.rgal.brackety.event.EventRole;
import dev.rgal.brackety.event.MeasureRequirement;
import dev.rgal.brackety.event.PodiumRules;
import dev.rgal.brackety.event.ScoringRules;
import dev.rgal.brackety.event.Sex;
import dev.rgal.brackety.event.sport.SportRules;
import dev.rgal.brackety.league.Podium;
import jakarta.validation.Valid;
import jakarta.validation.constraints.DecimalMax;
import jakarta.validation.constraints.DecimalMin;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import java.math.BigDecimal;
import java.time.Instant;
import java.time.LocalDate;
import java.util.List;
import java.util.Set;
import java.util.UUID;

/**
 * The {@code .brackety} file (docs/modulos/servidor-local.md): an event ready to run on another server. Accounts are
 * named by username (their login); no passwords or other account data. Version 2 adds the league, the organizations,
 * a stable id per person and the results (groups, teams, matches and their actions), all optional so version 1 files
 * still load. Version 3 drops {@code event.maxGroupsPerMat} (no multigroup); older files still load and it is
 * ignored, while an older server refuses a version 3 file instead of misreading it.
 */
public record EventPackage(
        int schemaVersion,
        Instant exportedAt,
        @NotNull @Valid Settings event,
        @Valid LeagueEntry league,
        @NotNull @Valid Owner owner,
        @NotNull List<@NotNull @Valid StaffMember> staff,
        @NotNull List<@NotNull @Valid Category> categories,
        @Size(max = 100) List<@NotNull @Valid OrganizationEntry> organizations,
        @NotNull @Size(max = 20) List<@NotNull @Valid MatEntry> mats,
        @NotNull List<@NotNull @Valid ParticipantEntry> participants,
        @Valid EventResults results,
        @Size(max = 100) List<@NotNull @Valid StaffName> staffNames,
        @Valid RulebookEntry rulebook,
        @Size(max = 100) List<@NotNull @Valid StaffPermissions> staffPermissions) {

    /**
     * 5: the event's tests, each category's and each match's (Trofeo de Navidad); only an event with tests is written
     * as 5, so an older server refuses it instead of fighting every test by the event's own rules. 4: the modality's
     * scoring rules and each category's own match length (grappling, 2026-11-20); 3 and before load as tambo.
     */
    public static final int SCHEMA_VERSION = 5;

    /** The version a package is written with: 5 only when it has tests, so the rest still load on older servers. */
    static int versionFor(Settings settings) {
        return settings.testsOrEmpty().isEmpty() ? 4 : SCHEMA_VERSION;
    }

    /** The phase's rulebook PDF, in base64; absent when it has none or in files from before rulebooks. */
    public record RulebookEntry(
            @NotBlank @Size(max = 200) String fileName,
            @NotBlank String pdf) {}

    /** The person behind a staff account (set by the club); absent in files from before names existed. */
    public record StaffName(
            @NotBlank @Size(max = 254) String username,
            @NotBlank @Size(max = 80) String name) {}

    /**
     * What the club chose for a helper or mat manager in «Personal»; whoever is missing keeps the defaults of their roles.
     * Absent in files from before the choice existed.
     */
    public record StaffPermissions(
            @NotBlank @Size(max = 254) String username,
            @NotNull Set<@NotNull EventPermission> permissions) {}

    public List<StaffPermissions> staffPermissionsOrEmpty() {
        return staffPermissions == null ? List.of() : staffPermissions;
    }

    public List<StaffName> staffNamesOrEmpty() {
        return staffNames == null ? List.of() : staffNames;
    }

    public List<OrganizationEntry> organizationsOrEmpty() {
        return organizations == null ? List.of() : organizations;
    }

    /**
     * {@code originId}: the event on the server it was first exported from (the club's server), so its results can
     * go back there. The team rules and the rest are null in a package from before they existed: defaults then.
     */
    public record Settings(
            @NotBlank @Size(max = 120) String name,
            @NotNull LocalDate date,
            @Min(1) int matchSeconds,
            @Min(0) int pointsLimit,
            @Min(0) int changeoverSeconds,
            @Min(0) int attendancePoints,
            UUID originId,
            @Min(1) Integer teamMatchSeconds,
            @Min(0) Integer teamPointsLimit,
            @Min(0) Integer minRestSeconds,
            MeasureRequirement weightRequirement,
            MeasureRequirement heightRequirement,
            @Size(max = 20) List<@NotBlank @Size(max = 60) String> warningReasons,
            @Valid ScoringRules scoring,

            @JsonInclude(JsonInclude.Include.NON_EMPTY) @Size(max = 20)
            List<@NotNull @Valid TestEntry> tests,

            @JsonInclude(JsonInclude.Include.NON_NULL) Boolean sharedMats,

            @JsonInclude(JsonInclude.Include.NON_NULL) PodiumRules podium,
            @JsonInclude(JsonInclude.Include.NON_NULL) Boolean severalSports,

            @JsonInclude(JsonInclude.Include.NON_EMPTY) @Size(max = 21)
            List<@NotNull @Valid SportEntry> ownSports) {

        public List<SportEntry> ownSportsOrEmpty() {
            return ownSports == null ? List.of() : ownSports;
        }

        public List<TestEntry> testsOrEmpty() {
            return tests == null ? List.of() : tests;
        }
    }

    /**
     * A test of the event (Trofeo de Navidad); its name is how categories and matches name it. {@code category}: set on a
     * category's variant of the test of that name (docs/producto/asistente-eventos.md).
     */
    public record TestEntry(
            @NotBlank @Size(max = 60) String name,
            @Min(0) @Max(1200) int matchSeconds,
            @Min(0) @Max(100) int pointsLimit,
            @NotNull @Valid ScoringRules scoring,
            @Min(0) @Max(600) Integer minRestSeconds,
            @Size(max = 20) List<@NotBlank @Size(max = 60) String> warningReasons,
            @Valid RulebookEntry rulebook,
            @Size(max = 40) String category,

            @JsonInclude(JsonInclude.Include.NON_NULL) @Size(max = 40)
            String sportCode,

            @JsonInclude(JsonInclude.Include.NON_NULL) @Valid
            PodiumRules tieRules,

            @JsonInclude(JsonInclude.Include.NON_NULL) Boolean includeGeneralReasons) {}

    /** A club's own sport the event plays («Crear deporte»): the other server does not have it. */
    public record SportEntry(
            @NotBlank @Size(max = 40) String code, @NotNull SportRules rules) {}

    public record LeagueEntry(
            @NotBlank @Size(max = 120) String name,
            @Min(1) int phaseNumber,
            @NotBlank @Size(max = 40) String discipline,
            @NotNull @Valid Podium podium,
            @NotNull List<@NotNull @Valid CategoryPodiumEntry> categoryPodiums,
            Boolean globalStandings,
            EventKind kind) {}

    public record CategoryPodiumEntry(
            @NotBlank @Size(max = 40) String categoryName,
            @NotNull @Valid Podium podium) {}

    /** The organization is null for an organizer created before it was asked for. */
    public record Owner(
            @NotBlank @Size(max = 254) String username,
            @Size(max = 200) String organizationName,
            @Size(max = 9) String taxId) {}

    public record StaffMember(
            @NotBlank @Size(max = 254) String username,
            @NotNull EventRole role) {}

    /**
     * {@code teamSize}: null for an individual category. {@code matchSeconds}: null follows the modality. Group sizes
     * and return leg: absent in files from before GR-5 (groups of 4, one leg). {@code matMode}: absent for OWN;
     * {@code podium}: absent when it follows the event's.
     */
    public record Category(
            @NotBlank @Size(max = 40) String name,
            @Min(0) @Max(120) int minAge,
            @Min(0) @Max(120) int maxAge,
            @NotNull EventCategory.Format format,
            @Min(2) @Max(5) Integer teamSize,
            @Min(30) @Max(1200) Integer matchSeconds,
            @Min(2) @Max(8) Integer minGroupSize,
            @Min(2) @Max(8) Integer maxGroupSize,
            Boolean returnLeg,

            @JsonInclude(JsonInclude.Include.NON_EMPTY) @Size(max = 10)
            List<@NotBlank @Size(max = 60) String> tests,

            @JsonInclude(JsonInclude.Include.NON_NULL) EventCategory.MatMode matMode,

            @JsonInclude(JsonInclude.Include.NON_NULL) PodiumRules podium) {

        public List<String> testsOrEmpty() {
            return tests == null ? List.of() : tests;
        }

        EventCategory toCategory(UUID eventId) {
            var category = new EventCategory(eventId, name.strip(), minAge, maxAge, teamSize);
            category.setMatchSeconds(matchSeconds);
            // A file from before the option: its team groups went to the free mats, the rest to their own mat.
            if (matMode != null || category.isTeam()) {
                category.setMatMode(matMode == null ? EventCategory.MatMode.SHARED : matMode);
            }
            category.setPodium(podium);
            category.setGroups(
                    minGroupSize == null ? EventCategory.GROUP_SIZE : minGroupSize,
                    maxGroupSize == null ? EventCategory.GROUP_SIZE : maxGroupSize,
                    Boolean.TRUE.equals(returnLeg));
            return category;
        }
    }

    public record OrganizationEntry(
            @NotBlank @Size(max = 120) String name,
            @Size(max = 20) String shortName) {}

    public record MatEntry(@Min(1) int number, String matManagerUsername) {}

    /**
     * {@code categoryName}: the category chosen for them, or null to follow their age. {@code personId}: the same
     * person in every phase and on every server; results name participants by it. {@code sex} and {@code weightKg}:
     * absent in packages made before they were asked.
     */
    public record ParticipantEntry(
            @NotBlank @Size(max = 60) String firstName,
            @NotBlank @Size(max = 80) String lastName,
            @NotNull LocalDate birthDate,
            @Min(50) @Max(250) Integer heightCm,
            boolean guardianConsent,
            String categoryName,
            UUID personId,
            String organizationName,
            Sex sex,
            @DecimalMin("10.0") @DecimalMax("250.0") BigDecimal weightKg) {}
}
