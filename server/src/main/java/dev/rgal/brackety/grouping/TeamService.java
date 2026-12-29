package dev.rgal.brackety.grouping;

import dev.rgal.brackety.event.EventAccess;
import dev.rgal.brackety.event.EventException;
import dev.rgal.brackety.event.EventOptionsService;
import dev.rgal.brackety.event.EventPermission;
import dev.rgal.brackety.event.EventPhase;
import dev.rgal.brackety.event.EventService;
import dev.rgal.brackety.event.Mat;
import dev.rgal.brackety.event.MatRepository;
import dev.rgal.brackety.event.StaffNames;
import dev.rgal.brackety.grouping.dto.CreateTeamRequest;
import dev.rgal.brackety.grouping.dto.TeamResponse;
import dev.rgal.brackety.grouping.dto.TeamResponse.Member;
import dev.rgal.brackety.participant.Participant;
import dev.rgal.brackety.participant.ParticipantRepository;
import java.time.Clock;
import java.util.HashSet;
import java.util.List;
import java.util.Set;
import java.util.UUID;
import java.util.function.Function;
import java.util.stream.Collectors;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/** Teams of a team category ("Equipo N"), made by the grouper before grouping them. */
@Service
class TeamService {

    private final TeamRepository teams;
    private final EventPhase phase;
    private final TeamMemberRepository teamMembers;
    private final GroupMemberRepository groupMembers;
    private final FightGroupRepository groups;
    private final ParticipantRepository participants;
    private final MatRepository mats;
    private final CategoryRoster roster;
    private final EventService events;
    private final EventAccess access;
    private final Clock clock;
    private final StaffNames staffNames;
    private final EventOptionsService options;

    TeamService(
            TeamRepository teams,
            TeamMemberRepository teamMembers,
            GroupMemberRepository groupMembers,
            FightGroupRepository groups,
            ParticipantRepository participants,
            MatRepository mats,
            CategoryRoster roster,
            EventService events,
            EventAccess access,
            Clock clock,
            StaffNames staffNames,
            EventPhase phase,
            EventOptionsService options) {
        this.phase = phase;
        this.options = options;
        this.teams = teams;
        this.teamMembers = teamMembers;
        this.groupMembers = groupMembers;
        this.groups = groups;
        this.participants = participants;
        this.mats = mats;
        this.roster = roster;
        this.events = events;
        this.access = access;
        this.clock = clock;
        this.staffNames = staffNames;
    }

    /** The category's real teams by number, with their group once they have one. */
    static final int MIN_SIZE = 2;

    static final int MAX_SIZE = 3;

    @Transactional(readOnly = true)
    List<TeamResponse> list(UUID eventId, UUID categoryId, UUID accountId) {
        access.require(eventId, accountId, GroupService.READ_CATEGORIES);
        roster.category(eventId, categoryId);
        var categoryTeams = teams.findByCategoryIdAndGhostFalseOrderByNumber(categoryId);
        var people = participants.findByEventIdOrderByFirstNameAscLastNameAsc(eventId).stream()
                .collect(Collectors.toMap(Participant::getId, Function.identity()));
        var membersByTeam =
                teamMembers.findByEventId(eventId).stream().collect(Collectors.groupingBy(TeamMember::getTeamId));
        var groupByTeam = groupMembers
                .findByTeamIdIn(categoryTeams.stream().map(Team::getId).toList())
                .stream()
                .collect(Collectors.toMap(GroupMember::getTeamId, GroupMember::getGroupId));
        var groupById = groups.findByEventId(eventId).stream()
                .collect(Collectors.toMap(FightGroup::getId, Function.identity()));
        var matNumbers =
                mats.findByEventIdOrderByNumber(eventId).stream().collect(Collectors.toMap(Mat::getId, Mat::getNumber));
        var started = new HashSet<>(groups.startedIds(eventId));
        var labels = staffNames.labels(eventId);
        return categoryTeams.stream()
                .map(t -> {
                    var group = groupById.get(groupByTeam.get(t.getId()));
                    return new TeamResponse(
                            t.getId(),
                            t.getNumber(),
                            membersByTeam.getOrDefault(t.getId(), List.of()).stream()
                                    .map(m -> {
                                        var p = people.get(m.getParticipantId());
                                        return new Member(p.getId(), p.getFirstName(), p.getLastName(), m.isGhost());
                                    })
                                    .toList(),
                            group == null ? null : group.getNumber(),
                            group == null || group.getMatId() == null ? null : matNumbers.get(group.getMatId()),
                            group == null ? null : group.getId(),
                            group != null && started.contains(group.getId()),
                            group == null ? null : labels.get(group.getCreatedBy()),
                            group != null && group.isWaiting());
                })
                .toList();
    }

    @Transactional
    TeamResponse create(UUID eventId, UUID categoryId, UUID accountId, CreateTeamRequest request) {
        access.require(eventId, accountId, EventPermission.TEAMS);
        phase.requireNotFinished(eventId);
        var event = events.lock(eventId);
        var category = roster.category(eventId, categoryId);
        if (!category.isTeam()) {
            throw EventException.invalid("This category is not by teams.");
        }
        var ids = request.participantIds();
        requireTeamShape(ids);
        var ghosts = request.ghostIds() == null ? Set.<UUID>of() : Set.copyOf(request.ghostIds());
        if (!ids.containsAll(ghosts)) {
            throw EventException.invalid("Ghost members are members of the team.");
        }
        if (!ghosts.isEmpty()) {
            options.requireWildcards(event);
        }
        roster.requireAllIn(event, category, ids);
        roster.requireMeasures(event, ids);
        // Ghost members may already compete elsewhere: they fill the team in without scoring for it.
        roster.requireFree(ids.stream().filter(id -> !ghosts.contains(id)).toList());
        var team = save(eventId, categoryId, false, accountId, ids, ghosts);
        return list(eventId, categoryId, accountId).stream()
                .filter(t -> t.id().equals(team.getId()))
                .findFirst()
                .orElseThrow();
    }

    /** Teams are of 2 or 3, always (Raul, 2026-11-13): the category's team size is no longer used. */
    static void requireTeamShape(List<UUID> ids) {
        if (ids.size() < MIN_SIZE || ids.size() > MAX_SIZE || new HashSet<>(ids).size() != ids.size()) {
            throw EventException.invalid("A team is 2 or 3 different participants.");
        }
    }

    /** Undoes a team made by mistake; once in a group it stays. */
    @Transactional
    void delete(UUID eventId, UUID teamId, UUID accountId) {
        access.require(eventId, accountId, EventPermission.TEAMS);
        phase.requireNotFinished(eventId);
        events.lock(eventId);
        var team = teams.findById(teamId)
                .filter(t -> t.getEventId().equals(eventId) && !t.isGhost())
                .orElseThrow(EventException::notFound);
        if (!groupMembers.findByTeamIdIn(List.of(teamId)).isEmpty()) {
            throw EventException.conflict("TEAM_IN_GROUP", "A team in a group cannot be removed.");
        }
        teams.delete(team);
    }

    /** Also used for the ghost team of a group; the caller holds the event lock. */
    Team save(UUID eventId, UUID categoryId, boolean ghost, UUID accountId, List<UUID> participantIds) {
        return save(eventId, categoryId, ghost, accountId, participantIds, Set.of());
    }

    private Team save(
            UUID eventId,
            UUID categoryId,
            boolean ghost,
            UUID accountId,
            List<UUID> participantIds,
            Set<UUID> ghostMembers) {
        var team = teams.save(
                new Team(eventId, categoryId, teams.maxNumber(eventId) + 1, ghost, accountId, clock.instant()));
        for (int i = 0; i < participantIds.size(); i++) {
            var id = participantIds.get(i);
            teamMembers.save(new TeamMember(team, id, i, ghostMembers.contains(id)));
        }
        return team;
    }
}
