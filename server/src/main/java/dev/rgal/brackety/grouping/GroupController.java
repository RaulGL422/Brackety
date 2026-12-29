package dev.rgal.brackety.grouping;

import dev.rgal.brackety.auth.RequiresVerifiedEmail;
import dev.rgal.brackety.common.CurrentAccount;
import dev.rgal.brackety.grouping.dto.CategoryParticipant;
import dev.rgal.brackety.grouping.dto.CategorySummary;
import dev.rgal.brackety.grouping.dto.CreateGroupsRequest;
import dev.rgal.brackety.grouping.dto.CreateGroupsResponse;
import dev.rgal.brackety.grouping.dto.CreateTeamRequest;
import dev.rgal.brackety.grouping.dto.SendGroupsRequest;
import dev.rgal.brackety.grouping.dto.SentGroup;
import dev.rgal.brackety.grouping.dto.TeamResponse;
import dev.rgal.brackety.grouping.dto.WaitingGroup;
import jakarta.validation.Valid;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import org.springframework.http.HttpStatus;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/v1/events/{eventId}")
@RequiresVerifiedEmail
class GroupController {

    private final GroupService groups;
    private final WaitingGroupsService waiting;
    private final TeamService teams;

    GroupController(GroupService groups, WaitingGroupsService waiting, TeamService teams) {
        this.groups = groups;
        this.waiting = waiting;
        this.teams = teams;
    }

    @GetMapping("/categories")
    List<CategorySummary> categories(@PathVariable UUID eventId, @AuthenticationPrincipal Jwt jwt) {
        return groups.categories(eventId, CurrentAccount.id(jwt));
    }

    @GetMapping("/categories/{categoryId}/participants")
    List<CategoryParticipant> categoryParticipants(
            @PathVariable UUID eventId, @PathVariable UUID categoryId, @AuthenticationPrincipal Jwt jwt) {
        return groups.categoryParticipants(eventId, categoryId, CurrentAccount.id(jwt));
    }

    @GetMapping("/participants/groups")
    Map<UUID, Integer> groupNumbers(@PathVariable UUID eventId, @AuthenticationPrincipal Jwt jwt) {
        return groups.groupNumbers(eventId, CurrentAccount.id(jwt));
    }

    @PostMapping("/groups")
    @ResponseStatus(HttpStatus.CREATED)
    CreateGroupsResponse create(
            @PathVariable UUID eventId,
            @Valid @RequestBody CreateGroupsRequest request,
            @AuthenticationPrincipal Jwt jwt) {
        return groups.create(eventId, CurrentAccount.id(jwt), request);
    }

    /** The groups made that wait to be sent to a mat, in number order (TR-2). */
    @GetMapping("/waiting-groups")
    List<WaitingGroup> waitingGroups(@PathVariable UUID eventId, @AuthenticationPrincipal Jwt jwt) {
        return waiting.list(eventId, CurrentAccount.id(jwt));
    }

    @PostMapping("/waiting-groups/send")
    List<SentGroup> sendGroups(
            @PathVariable UUID eventId,
            @Valid @RequestBody SendGroupsRequest request,
            @AuthenticationPrincipal Jwt jwt) {
        return waiting.send(eventId, CurrentAccount.id(jwt), request);
    }

    @DeleteMapping("/groups/{groupId}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    void undoGroup(@PathVariable UUID eventId, @PathVariable UUID groupId, @AuthenticationPrincipal Jwt jwt) {
        groups.undo(eventId, groupId, CurrentAccount.id(jwt));
    }

    @GetMapping("/categories/{categoryId}/teams")
    List<TeamResponse> teams(
            @PathVariable UUID eventId, @PathVariable UUID categoryId, @AuthenticationPrincipal Jwt jwt) {
        return teams.list(eventId, categoryId, CurrentAccount.id(jwt));
    }

    @PostMapping("/categories/{categoryId}/teams")
    @ResponseStatus(HttpStatus.CREATED)
    TeamResponse createTeam(
            @PathVariable UUID eventId,
            @PathVariable UUID categoryId,
            @Valid @RequestBody CreateTeamRequest request,
            @AuthenticationPrincipal Jwt jwt) {
        return teams.create(eventId, categoryId, CurrentAccount.id(jwt), request);
    }

    @DeleteMapping("/teams/{teamId}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    void deleteTeam(@PathVariable UUID eventId, @PathVariable UUID teamId, @AuthenticationPrincipal Jwt jwt) {
        teams.delete(eventId, teamId, CurrentAccount.id(jwt));
    }
}
