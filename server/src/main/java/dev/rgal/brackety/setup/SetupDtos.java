package dev.rgal.brackety.setup;

import dev.rgal.brackety.event.CategoryDivision;
import dev.rgal.brackety.event.EventKind;
import dev.rgal.brackety.event.EventPermission;
import dev.rgal.brackety.event.MeasureRequirement;
import dev.rgal.brackety.event.PodiumRules;
import dev.rgal.brackety.event.ScoringRules;
import dev.rgal.brackety.event.dto.TestsRequest;
import dev.rgal.brackety.event.sport.SportCatalog;
import dev.rgal.brackety.league.dto.LeagueDtos.Carry;
import dev.rgal.brackety.league.dto.LeagueDtos.PlannedPhase;
import dev.rgal.brackety.staff.dto.TemporaryAccessResponse;
import jakarta.validation.Valid;
import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotEmpty;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import java.time.LocalDate;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.UUID;

/**
 * What the creation assistant sends when the club finishes it (docs/producto/asistente-eventos.md). Categories do not
 * exist yet, so tests name them; everything is created at once or nothing is.
 */
public final class SetupDtos {

    private SetupDtos() {}

    /** A category: its name and ages; its own medals, null as the event's. */
    public record SetupCategory(
            @NotBlank @Size(max = 40) String name,
            @Min(0) @Max(120) int minAge,
            @Min(0) @Max(120) int maxAge,
            @Valid PodiumRules podium,
            @Valid CategoryDivision division) {}

    /** A test with the categories that play it, by name. {@code format} null: the categories keep theirs. */
    public record SetupTest(
            @NotBlank @Size(max = 60) String name,
            @Min(0) @Max(1200) int matchSeconds,
            @Min(0) @Max(100) int pointsLimit,
            @NotNull @Valid ScoringRules scoring,
            @Min(0) @Max(600) Integer minRestSeconds,
            @Size(max = 20) List<@NotBlank @Size(max = 60) String> warningReasons,
            @Valid TestsRequest.Format format,
            @NotNull @Size(max = 30) List<@NotNull @Valid SetupPlay> plays,
            Boolean includeGeneralReasons) {}

    /** A category that plays a test, by name, with its variant (TestsRequest.Play). */
    public record SetupPlay(
            @NotBlank @Size(max = 40) String category,
            @Min(1) @Max(5) Integer teamSize,
            @Min(0) @Max(1200) Integer matchSeconds,
            @Min(0) @Max(100) Integer pointsLimit,
            @Valid ScoringRules scoring) {}

    /**
     * Someone of the team: invited by {@code email}, or let in by QR with {@code name} ({@code qr}). No role: what they
     * may do is their permissions. {@code thisPhaseOnly}: a new phase does not bring them (always so by QR).
     */
    public record SetupStaff(
            @Email @Size(max = 254) String email,
            @Size(max = 80) String name,
            Boolean qr,
            @NotNull Set<@NotNull EventPermission> permissions,
            Boolean thisPhaseOnly) {

        boolean byQr() {
            return Boolean.TRUE.equals(qr);
        }
    }

    /**
     * A new competition or league. {@code discipline} null: a sport not listed ({@link SportCatalog#OTHER}). {@code mats}: of the event, or of the league's first phase; {@code plannedPhases}
     * and {@code phases} (those after the first) only in a league. {@code order}: each category's tests by name, in
     * the order it plays them (a category left out plays them as listed). {@code draftId}: deleted once created.
     */
    public record EventSetupRequest(
            @NotNull EventKind kind,
            @NotBlank @Size(max = 120) String name,
            @NotNull LocalDate date,
            @Size(max = 120) String place,
            @Size(max = 40) String discipline,
            @Min(0) @Max(20) int mats,
            Boolean globalStandings,
            @Min(1) @Max(20) Integer plannedPhases,
            @Size(max = 19) List<@NotNull @Valid PlannedPhase> phases,
            MeasureRequirement weight,
            MeasureRequirement height,
            @Valid PodiumRules podium,
            @NotEmpty @Size(max = 30) List<@NotNull @Valid SetupCategory> categories,
            @NotEmpty @Size(max = 20) List<@NotNull @Valid SetupTest> tests,
            @Size(max = 30) Map<@NotBlank String, @NotNull @Size(max = 20) List<@NotBlank String>> order,
            Boolean wildcards,
            @Size(max = 30) List<@NotNull @Valid SetupStaff> staff,
            UUID draftId) {}

    /** {@code accesses}: the QR sign-ins made, to show them once. */
    public record SetupResponse(UUID eventId, List<TemporaryAccessResponse> accesses) {}

    /**
     * The next phase of the league (docs/producto/asistente-eventos.md, «Preparar la fase»). {@code discipline} null:
     * a sport not listed. {@code attendancePoints}
     * and {@code mats} null: as the phase before; {@code matManagers}: each mat's, in order (null: each keeps its own if they come); {@code carry} null: everything but the tests. {@code tests} null: the
     * tests come with {@code carry.tests()}, or it has none yet. {@code reenrol}: people of other phases to enter.
     */
    public record PrepareRequest(
            @NotBlank @Size(max = 120) String name,
            @NotNull LocalDate date,
            @Size(max = 120) String place,
            @Size(max = 40) String discipline,
            @Min(0) @Max(100) Integer attendancePoints,
            @Min(0) @Max(20) Integer mats,
            @Size(max = 20) List<UUID> matManagers,
            Carry carry,
            @Size(max = 20) List<@NotNull @Valid SetupTest> tests,
            @Size(max = 30) Map<@NotBlank String, @NotNull @Size(max = 20) List<@NotBlank String>> order,
            @Size(max = 500) List<@NotNull UUID> reenrol,
            Boolean guardianConsent,
            UUID draftId) {}
}
