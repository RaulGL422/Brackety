package dev.rgal.brackety.league.dto;

import dev.rgal.brackety.event.Event;
import dev.rgal.brackety.event.EventKind;
import dev.rgal.brackety.event.PhaseState;
import dev.rgal.brackety.event.ScoringRules;
import dev.rgal.brackety.event.sport.SportVersion;
import dev.rgal.brackety.league.Podium;
import jakarta.validation.Valid;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotEmpty;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import java.time.LocalDate;
import java.util.List;
import java.util.Map;
import java.util.UUID;

/** The league an event is a phase of (docs/modulos/liga-fases.md). */
public final class LeagueDtos {

    private LeagueDtos() {}

    /** {@code categoryPodiums}: the categories with their own podium; the rest use {@code podium}. */
    public record LeagueResponse(
            UUID id,
            String name,
            Podium podium,
            boolean globalStandings,
            List<CategoryPodiumDto> categoryPodiums,
            List<PhaseResponse> phases,
            List<String> categoryNames,
            List<DisciplineResponse> disciplines,
            Integer plannedPhases,
            boolean closed,
            List<PlannedPhase> plan,
            int attendancePoints) {}

    /**
     * A phase still to prepare (docs/producto/asistente-eventos.md): what the club knows of it; all but its number and
     * name may be unknown yet.
     */
    public record PlannedPhase(
            @Min(2) @Max(20) int number,
            @NotBlank @Size(max = 120) String name,
            LocalDate date,
            @Size(max = 120) String place,
            @Size(max = 40) String discipline,
            @Min(1) @Max(20) Integer mats) {}

    public record CategoryPodiumDto(
            @NotBlank @Size(max = 40) String categoryName,
            @NotNull @Valid Podium podium) {}

    public record PhaseResponse(
            UUID eventId,
            int number,
            String name,
            LocalDate date,
            String discipline,
            int participants,
            PhaseState state,
            String place,
            int attendancePoints) {

        public static PhaseResponse of(Event e, int participants) {
            return new PhaseResponse(
                    e.getId(),
                    e.getPhaseNumber(),
                    e.getName(),
                    e.getEventDate(),
                    e.getSport().code(),
                    participants,
                    e.phaseState(),
                    e.setup().getPlace(),
                    e.getAttendancePoints());
        }
    }

    /**
     * A new event with {@code mats} mats and no mat manager yet, as the assistant and the scenarios start it.
     * {@code kind}: a single-day competition (null) or the first phase of a league; {@code globalStandings} only counts
     * in a league.
     */
    public record NewEventRequest(
            String name,
            LocalDate date,
            String discipline,
            int mats,
            EventKind kind,
            boolean multipleTests,
            boolean globalStandings) {

        /** A competition with nothing more: the scenarios' usual event. */
        public NewEventRequest(String name, LocalDate date, String discipline, int mats) {
            this(name, date, discipline, mats, null, false, false);
        }
    }

    /**
     * A sport to pick, by its code, with its name in each language. {@code available}: has a scoreboard today; the
     * others are declared for later.
     */
    public record DisciplineResponse(
            String discipline, Map<String, String> names, boolean available, Template template) {

        public static DisciplineResponse of(SportVersion sport) {
            var r = sport.rules();
            return new DisciplineResponse(
                    sport.code(),
                    r.names(),
                    r.scoreboard(),
                    r.scoreboard()
                            ? new Template(
                                    r.individual().matchSeconds(),
                                    r.individual().pointsLimit(),
                                    r.team().matchSeconds(),
                                    r.team().pointsLimit(),
                                    r.minRestSeconds(),
                                    r.warningReasons(),
                                    r.scoring())
                            : null);
        }
    }

    /**
     * The rules a test of this sport starts from (docs/producto/asistente-eventos.md, «Añadir prueba»); a team
     * category with other rules gets its variant. Null for a sport without a scoreboard yet.
     */
    public record Template(
            int matchSeconds,
            int pointsLimit,
            int teamMatchSeconds,
            int teamPointsLimit,
            int minRestSeconds,
            List<String> warningReasons,
            ScoringRules scoring) {}

    /**
     * {@code plannedPhases} and {@code plan}: null keeps them; the plan holds the phases still to prepare.
     * {@code attendancePoints}: null keeps them; else every phase gets them but those in {@code phaseAttendance}
     * (phase number → its own points).
     */
    public record LeagueRequest(
            @NotBlank @Size(max = 120) String name,
            @NotNull @Valid Podium podium,
            @NotNull @Size(max = 30) List<@NotNull @Valid CategoryPodiumDto> categoryPodiums,
            Boolean globalStandings,
            @Min(1) @Max(20) Integer plannedPhases,
            @Size(max = 19) List<@NotNull @Valid PlannedPhase> plan,
            @Min(0) @Max(100) Integer attendancePoints,
            @Size(max = 20) Map<@NotNull Integer, @NotNull @Min(0) @Max(100) Integer> phaseAttendance) {

        public LeagueRequest(
                String name, Podium podium, List<CategoryPodiumDto> categoryPodiums, Boolean globalStandings) {
            this(name, podium, categoryPodiums, globalStandings, null, null, null, null);
        }
    }

    /**
     * What a new phase brings from the one before (docs/producto/asistente-eventos.md, «Qué se trae»): the staff and
     * their permissions, the categories, the clubs, the measures asked and the
     * tests. Each phase prepares its own tests unless the club brings them.
     */
    public record Carry(boolean staff, boolean categories, boolean organizations, boolean measures, boolean tests) {

        public static final Carry DEFAULT = new Carry(true, true, true, true, false);
    }

    /** Someone from another phase of the league not entered in this one; their latest entry. */
    public record Candidate(
            UUID personId,
            String firstName,
            String lastName,
            LocalDate birthDate,
            int age,
            String organizationName,
            String categoryName,
            int lastPhase) {}

    /** {@code guardianConsent}: the guardians of the minors among them agree (needed if any is a minor). */
    public record ReenrolRequest(@NotEmpty @Size(max = 500) List<@NotNull UUID> personIds, boolean guardianConsent) {}

    public record ReenrolResponse(int added) {}
}
