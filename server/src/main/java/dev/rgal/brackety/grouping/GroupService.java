package dev.rgal.brackety.grouping;

import dev.rgal.brackety.event.Event;
import dev.rgal.brackety.event.EventAccess;
import dev.rgal.brackety.event.EventCategory;
import dev.rgal.brackety.event.EventCategoryRepository;
import dev.rgal.brackety.event.EventException;
import dev.rgal.brackety.event.EventOptionsService;
import dev.rgal.brackety.event.EventOrganization;
import dev.rgal.brackety.event.EventOrganizationRepository;
import dev.rgal.brackety.event.EventPermission;
import dev.rgal.brackety.event.EventPhase;
import dev.rgal.brackety.event.EventService;
import dev.rgal.brackety.event.Mat;
import dev.rgal.brackety.event.MatRepository;
import dev.rgal.brackety.event.StaffNames;
import dev.rgal.brackety.grouping.dto.CategoryParticipant;
import dev.rgal.brackety.grouping.dto.CategorySummary;
import dev.rgal.brackety.grouping.dto.CreateGroupsRequest;
import dev.rgal.brackety.grouping.dto.CreateGroupsRequest.GroupRequest;
import dev.rgal.brackety.grouping.dto.CreateGroupsResponse;
import dev.rgal.brackety.participant.Participant;
import java.time.Clock;
import java.util.ArrayList;
import java.util.Collections;
import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.UUID;
import java.util.stream.Collectors;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class GroupService {

    /** Whoever groups, forms teams, measures or only looks reads the categories and who is in them. */
    // Also who enters people: they choose each one's category (Raul, 2026-11-24).
    static final EventPermission[] READ_CATEGORIES = {
        EventPermission.GROUPS,
        EventPermission.TEAMS,
        EventPermission.MEASURES,
        EventPermission.VIEW,
        EventPermission.PARTICIPANTS
    };

    private final FightGroupRepository groups;
    private final EventPhase phase;
    private final GroupMemberRepository members;
    private final MatchRepository matches;
    private final TeamRepository teams;
    private final TeamMemberRepository teamMembers;
    private final TeamService teamService;
    private final EventCategoryRepository categories;
    private final MatRepository mats;
    private final CategoryRoster roster;
    private final CompetitorDirectory directory;
    private final EventService events;
    private final EventAccess access;
    private final MatSchedule schedule;
    private final CompetitionCleanup cleanup;
    private final Clock clock;
    private final StaffNames staffNames;
    private final EventOptionsService options;
    private final EventOrganizationRepository organizations;

    GroupService(
            FightGroupRepository groups,
            GroupMemberRepository members,
            MatchRepository matches,
            TeamRepository teams,
            TeamMemberRepository teamMembers,
            TeamService teamService,
            EventCategoryRepository categories,
            MatRepository mats,
            CategoryRoster roster,
            CompetitorDirectory directory,
            EventService events,
            EventAccess access,
            MatSchedule schedule,
            CompetitionCleanup cleanup,
            Clock clock,
            StaffNames staffNames,
            EventPhase phase,
            EventOptionsService options,
            EventOrganizationRepository organizations) {
        this.organizations = organizations;
        this.phase = phase;
        this.groups = groups;
        this.members = members;
        this.matches = matches;
        this.teams = teams;
        this.teamMembers = teamMembers;
        this.teamService = teamService;
        this.categories = categories;
        this.mats = mats;
        this.roster = roster;
        this.directory = directory;
        this.events = events;
        this.access = access;
        this.schedule = schedule;
        this.cleanup = cleanup;
        this.clock = clock;
        this.staffNames = staffNames;
        this.options = options;
    }

    /** Categories with participants, youngest first. */
    @Transactional(readOnly = true)
    List<CategorySummary> categories(UUID eventId, UUID accountId) {
        access.require(eventId, accountId, READ_CATEGORIES);
        var event = events.get(eventId);
        var grouped = roster.groupedIds(eventId);
        var byCategory = roster.byCategory(event);
        var teamNumbers = directory.teamNumbers(eventId);
        var realTeams = teams.findByEventId(eventId).stream()
                .filter(t -> !t.isGhost())
                .collect(Collectors.groupingBy(Team::getCategoryId, Collectors.counting()));
        return categories.findByEventIdOrderByMinAge(eventId).stream()
                .map(c -> {
                    var ids = byCategory.getOrDefault(c.getId(), List.<Participant>of()).stream()
                            .map(Participant::getId)
                            .toList();
                    return new CategorySummary(
                            c.getId(),
                            c.getName(),
                            c.getMinAge(),
                            c.getMaxAge(),
                            ids.size(),
                            (int) ids.stream().filter(grouped::containsKey).count(),
                            c.getFormat(),
                            c.getTeamSize(),
                            (int) ids.stream().filter(teamNumbers::containsKey).count(),
                            realTeams.getOrDefault(c.getId(), 0L).intValue(),
                            c.getMinGroupSize(),
                            c.getMaxGroupSize(),
                            c.isReturnLeg());
                })
                .filter(c -> c.participants() > 0)
                .toList();
    }

    /** The group number of each participant in one, for the entries list. */
    @Transactional(readOnly = true)
    Map<UUID, Integer> groupNumbers(UUID eventId, UUID accountId) {
        access.require(eventId, accountId, EventPermission.PARTICIPANTS);
        var numbers = new HashMap<UUID, Integer>();
        roster.groupedIds(eventId).forEach((participant, group) -> numbers.put(participant, group.getNumber()));
        return numbers;
    }

    /** A category's participants by name; those already in a group or team say which one and where. */
    @Transactional(readOnly = true)
    List<CategoryParticipant> categoryParticipants(UUID eventId, UUID categoryId, UUID accountId) {
        access.require(eventId, accountId, READ_CATEGORIES);
        var event = events.get(eventId);
        var category = roster.category(eventId, categoryId);
        var grouped = roster.groupedIds(eventId);
        var teamNumbers = directory.teamNumbers(eventId);
        var matNumbers =
                mats.findByEventIdOrderByNumber(eventId).stream().collect(Collectors.toMap(Mat::getId, Mat::getNumber));
        var started = new HashSet<>(groups.startedIds(eventId));
        var labels = staffNames.labels(eventId);
        var clubs = organizations.findWithOrganizationByEventId(eventId).stream()
                .collect(Collectors.toMap(EventOrganization::getId, EventOrganization::getName));
        return roster.inCategory(event, category).stream()
                .map(p -> {
                    var group = grouped.get(p.getId());
                    return new CategoryParticipant(
                            p.getId(),
                            p.getFirstName(),
                            p.getLastName(),
                            p.getHeightCm(),
                            p.getWeightKg(),
                            event.ageOf(p.getBirthDate()),
                            group == null ? null : group.getNumber(),
                            group == null || group.getMatId() == null ? null : matNumbers.get(group.getMatId()),
                            teamNumbers.get(p.getId()),
                            group == null ? null : group.getId(),
                            group != null && started.contains(group.getId()),
                            group == null ? null : labels.get(group.getCreatedBy()),
                            p.getOrganizationId() == null ? null : clubs.get(p.getOrganizationId()));
                })
                .toList();
    }

    @Transactional
    public CreateGroupsResponse create(UUID eventId, UUID accountId, CreateGroupsRequest request) {
        access.require(eventId, accountId, EventPermission.GROUPS);
        phase.requireInProgress(eventId);
        var event = events.lock(eventId);
        var category = roster.category(eventId, request.categoryId());
        checkParticipantGroups(event, category, request.groups());
        checkTeamGroups(event, category, request.groups());
        if (request.groups().stream()
                .anyMatch(g -> !g.ghosts().isEmpty() || !g.wildcardTeams().isEmpty())) {
            options.requireWildcards(event);
        }
        // A category whose matches go to the free mats (MatchPool) gives its groups no mat; any other, one each.
        var shared = options.sharesMats(event, category);
        if (shared && request.matId() != null) {
            throw EventException.invalid(
                    "MATS_SHARED", "This category's matches go to the free mats: no mat to choose.");
        }
        var mat = shared
                ? null
                : request.matId() == null
                        ? schedule.soonestFree(event, clock.instant())
                                .orElseThrow(() -> EventException.conflict(
                                        "NO_MAT_MANAGER_ON_MATS", "No mat has a mat manager yet."))
                        : chosenMat(event, request.matId());
        var number = groups.maxNumber(eventId);
        var numbers = new ArrayList<Integer>();
        var ids = new ArrayList<UUID>();
        for (var group : request.groups()) {
            number++;
            ids.add(save(event, category, mat, number, accountId, group));
            numbers.add(number);
        }
        return new CreateGroupsResponse(
                mat == null ? null : mat.getId(), mat == null ? null : mat.getNumber(), numbers, ids);
    }

    /**
     * The helper takes back a group while none of its matches has started: its members are free again.
     * After that only the superadmin can dissolve it (it wipes the points).
     */
    @Transactional
    void undo(UUID eventId, UUID groupId, UUID accountId) {
        access.require(eventId, accountId, EventPermission.GROUPS);
        phase.requireInProgress(eventId);
        // Matches first, then the event: the same order as a match's first start, which locks both.
        var groupMatches = matches.lockByGroupId(groupId);
        var group = groups.findById(groupId)
                .filter(g -> g.getEventId().equals(eventId))
                .orElseThrow(EventException::notFound);
        events.lock(eventId);
        if (groupMatches.stream().anyMatch(m -> m.getStatus() != Match.Status.PENDING)) {
            throw EventException.conflict(
                    "GROUP_STARTED", "A match of this group has started: only the superadmin can undo it now.");
        }
        cleanup.dissolveGroup(group.getId());
    }

    private Mat chosenMat(Event event, UUID matId) {
        var mat = mats.findById(matId)
                .filter(m -> m.getEventId().equals(event.getId()))
                .orElseThrow(() -> EventException.invalid("That mat is not in this event."));
        // Without a mat manager yet it still takes groups (Raul, 2026-11-22): only a disabled mat does not.
        if (mat.isDisabled()) {
            throw EventException.conflict("MAT_DISABLED", "That mat is disabled.");
        }
        return mat;
    }

    // Also in a team category: the "individual group" for those left without a team.
    private void checkParticipantGroups(Event event, EventCategory category, List<GroupRequest> requested) {
        var real = new ArrayList<UUID>();
        var involved = new HashSet<UUID>();
        for (var group : requested.stream().filter(g -> !g.isOfTeams()).toList()) {
            var ids = group.participantIds() == null ? List.<UUID>of() : group.participantIds();
            var all = new ArrayList<>(ids);
            all.addAll(group.ghosts());
            checkSize(category, ids.size(), group.ghosts().size());
            if (new HashSet<>(all).size() != all.size()) {
                throw EventException.invalid("A participant appears twice in a group.");
            }
            real.addAll(ids);
            involved.addAll(all);
        }
        if (real.isEmpty()) {
            return;
        }
        if (new HashSet<>(real).size() != real.size()) {
            throw EventException.invalid("A participant can only be in one of the new groups.");
        }
        roster.requireAllIn(event, category, involved);
        roster.requireMeasures(event, involved);
        roster.requireFree(real);
    }

    private void checkTeamGroups(Event event, EventCategory category, List<GroupRequest> requested) {
        var teamRequests = requested.stream().filter(GroupRequest::isOfTeams).toList();
        if (teamRequests.isEmpty()) {
            return;
        }
        if (!category.isTeam()) {
            throw EventException.invalid("This category is not by teams.");
        }
        var allTeams = new ArrayList<UUID>();
        var membersByTeam = teamMembers.findByEventId(event.getId()).stream()
                .collect(Collectors.groupingBy(
                        TeamMember::getTeamId, Collectors.mapping(TeamMember::getParticipantId, Collectors.toSet())));
        for (var group : teamRequests) {
            var wildcards = group.wildcardTeams();
            checkSize(category, group.teamIds().size(), wildcards.size());
            if (new HashSet<>(group.teamIds()).size() != group.teamIds().size()) {
                throw EventException.invalid("A competitor appears twice in a group.");
            }
            allTeams.addAll(group.teamIds());
            for (var wildcard : wildcards) {
                TeamService.requireTeamShape(wildcard);
                roster.requireAllIn(event, category, wildcard);
            }
        }
        for (var group : teamRequests) {
            requireDifferentFighters(group, membersByTeam);
        }
        if (new HashSet<>(allTeams).size() != allTeams.size()) {
            throw EventException.invalid("A team can only be in one of the new groups.");
        }
        var found = teams.findAllById(allTeams);
        if (found.size() != allTeams.size()
                || !found.stream().allMatch(t -> t.getCategoryId().equals(category.getId()) && !t.isGhost())) {
            throw EventException.invalid("Every team must be from this category.");
        }
        if (!members.findByTeamIdIn(allTeams).isEmpty()) {
            throw EventException.conflict("TEAM_ALREADY_GROUPED", "A team is already in a group.");
        }
    }

    // Nobody fights against themselves: a person (real or a wildcard) is in one team of the group at most.
    private static void requireDifferentFighters(GroupRequest group, Map<UUID, Set<UUID>> membersByTeam) {
        var people = new ArrayList<UUID>();
        group.teamIds().forEach(t -> people.addAll(membersByTeam.getOrDefault(t, Set.of())));
        group.wildcardTeams().forEach(people::addAll);
        if (new HashSet<>(people).size() != people.size()) {
            throw EventException.conflict("SAME_FIGHTER", "A participant is in two teams of the group.");
        }
    }

    // Within the category's range, wildcards included; at least one member is not a wildcard (Raul, 2026-11-21).
    private static void checkSize(EventCategory category, int real, int wildcards) {
        var size = real + wildcards;
        if (real == 0 || size < category.getMinGroupSize() || size > category.getMaxGroupSize()) {
            throw EventException.invalid(
                    "GROUP_SIZE",
                    "A group of this category is of " + category.getMinGroupSize() + " to " + category.getMaxGroupSize()
                            + ", wildcards included, with one non-wildcard at least.");
        }
    }

    private UUID save(Event event, EventCategory category, Mat mat, int number, UUID accountId, GroupRequest request) {
        var matId = mat == null ? null : mat.getId();
        var group =
                groups.save(new FightGroup(event.getId(), category.getId(), matId, number, accountId, clock.instant()));
        var ofTeams = request.isOfTeams();
        var order = new ArrayList<>(ofTeams ? request.teamIds() : request.participantIds());
        for (int i = 0; i < order.size(); i++) {
            members.save(new GroupMember(group.getId(), order.get(i), ofTeams, i, false));
        }
        var ghosts = ofTeams ? ghostTeam(event, category, accountId, request) : request.ghosts();
        for (var ghost : ghosts) {
            members.save(new GroupMember(group.getId(), ghost, ofTeams, order.size(), true));
            order.add(ghost);
        }
        // Every test, one after the other, with the same pairs (Trofeo de Navidad); none: the event's own rules.
        var tests = category.getTestIds().isEmpty() ? Collections.<UUID>singletonList(null) : category.getTestIds();
        var pairs = RoundRobin.pairs(order.size(), category.isReturnLeg());
        var index = 0;
        for (var test : tests) {
            for (var pair : pairs) {
                matches.save(new Match(
                        event.getId(),
                        group.getId(),
                        matId,
                        index++,
                        order.get(pair.red()),
                        order.get(pair.blue()),
                        ofTeams,
                        test));
            }
        }
        return group.getId();
    }

    private List<UUID> ghostTeam(Event event, EventCategory category, UUID accountId, GroupRequest request) {
        return request.wildcardTeams().stream()
                .map(people -> teamService
                        .save(event.getId(), category.getId(), true, accountId, people)
                        .getId())
                .toList();
    }
}
