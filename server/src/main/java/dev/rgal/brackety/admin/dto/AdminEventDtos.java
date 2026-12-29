package dev.rgal.brackety.admin.dto;

import dev.rgal.brackety.event.PhaseState;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import java.time.Instant;
import java.time.LocalDate;
import java.util.List;
import java.util.UUID;

/** What the superadmin sees of events (docs/modulos/superadmin-reportes.md). */
public final class AdminEventDtos {

    private AdminEventDtos() {}

    public record EventPage(List<EventRow> items, int page, int size, long total) {}

    /** {@code matchesFinished} of {@code matches}: how far the competition has gone. */
    public record EventRow(
            UUID id,
            String name,
            LocalDate date,
            String ownerEmail,
            int mats,
            int entries,
            int groups,
            int matchesFinished,
            int matches,
            PhaseState phaseState,
            boolean blocked,
            LocalDate deletesOn) {}

    /** {@code reason}: for the audit. The owner is that of its whole league. */
    public record EventChange(
            @NotBlank @Size(max = 120) String name,
            @NotNull LocalDate date,
            @NotNull UUID ownerAccountId,
            @NotBlank @Size(max = 300) String reason) {}

    /** {@code teams}: the real teams, for the control panel (who can change team). */
    public record EventDetail(
            UUID id,
            String name,
            LocalDate date,
            String ownerEmail,
            int entries,
            PhaseState phaseState,
            Hold hold,
            List<Mat> mats,
            List<Group> groups,
            List<Team> teams) {}

    /**
     * What the superadmin can do to it as a whole. {@code league}: the name of its league if it has more phases, which
     * change owner with it; {@code dateLocked}: it has groups or teams; {@code deletesOn}: null unless deleted.
     */
    public record Hold(
            UUID ownerAccountId, String league, boolean dateLocked, Instant blockedAt, LocalDate deletesOn) {}

    /** {@code groupNumber}: the group it fights in, or null; {@code groupStarted}: then its members no longer change. */
    public record Team(
            UUID id,
            int number,
            String category,
            Integer groupNumber,
            boolean groupStarted,
            List<TeamPerson> members) {}

    public record TeamPerson(UUID participantId, String name, boolean ghost) {}

    /**
     * {@code mat manager}: the mat manager ("Juan Pérez (arbitro1)", or the sign-in alone), null when the mat has none.
     * {@code plan}: its
     * pending matches in the order the mat manager would be offered them if everything goes as planned.
     */
    public record Mat(UUID id, int number, String matManager, boolean disabled, List<PlannedMatch> plan) {}

    /** {@code startsAt}: estimated, with every match at its full time plus the changeover. */
    public record PlannedMatch(UUID matchId, int groupNumber, String category, Instant startsAt, Side red, Side blue) {}

    /**
     * {@code members}: who is in the group, in order, the ghost included (marked). {@code createdBy}: who made it
     * ("Ana López (ayudante1)", or the sign-in alone), null if that account is gone.
     */
    public record Group(
            UUID id,
            int number,
            String category,
            Integer matNumber,
            String createdBy,
            List<Side> members,
            List<Match> matches) {}

    /** {@code status}: PENDING, IN_PROGRESS or FINISHED. */
    public record Match(
            UUID id, int order, String status, Side red, Side blue, int redScore, int blueScore, boolean inReview) {}

    /**
     * A participant's name, or a team's number ({@code name} null) with its {@code members}. {@code ghost}: fights in
     * this group but does not score.
     */
    public record Side(String name, Integer teamNumber, boolean ghost, List<Member> members) {}

    /** A team member; {@code ghost}: fills the team in but does not score for it. */
    public record Member(String name, boolean ghost) {}

    /** Every event operation says why; it goes to the audit. */
    public record ReasonRequest(@NotBlank @Size(max = 300) String reason) {}

    public record Cleared(int groups, int teams) {}
}
