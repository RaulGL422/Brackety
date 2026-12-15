package dev.rgal.brackety.scoreboard;

import dev.rgal.brackety.auth.account.Account;
import dev.rgal.brackety.auth.account.AccountRepository;
import dev.rgal.brackety.event.Event;
import dev.rgal.brackety.event.EventAccess;
import dev.rgal.brackety.event.EventException;
import dev.rgal.brackety.event.EventPermission;
import dev.rgal.brackety.event.EventPhase;
import dev.rgal.brackety.event.EventService;
import dev.rgal.brackety.event.Mat;
import dev.rgal.brackety.event.MatRepository;
import dev.rgal.brackety.event.Modality;
import dev.rgal.brackety.grouping.Competitor;
import dev.rgal.brackety.grouping.CompetitorDirectory;
import dev.rgal.brackety.grouping.FightGroup;
import dev.rgal.brackety.grouping.FightGroupRepository;
import dev.rgal.brackety.grouping.GroupMember;
import dev.rgal.brackety.grouping.GroupMemberRepository;
import dev.rgal.brackety.grouping.Match;
import dev.rgal.brackety.grouping.MatchRepository;
import dev.rgal.brackety.scoreboard.RejectedOp.Cause;
import dev.rgal.brackety.scoreboard.dto.MatchEventRequest;
import dev.rgal.brackety.scoreboard.dto.MatchView;
import dev.rgal.brackety.scoreboard.dto.MatchView.Corner;
import dev.rgal.brackety.scoreboard.dto.MatchView.Review;
import dev.rgal.brackety.scoreboard.dto.MatchView.ReviewOp;
import dev.rgal.brackety.scoreboard.dto.MatchView.TimelineEntry;
import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.util.ArrayList;
import java.util.EnumSet;
import java.util.List;
import java.util.Map;
import java.util.Objects;
import java.util.Optional;
import java.util.Set;
import java.util.UUID;
import java.util.stream.Collectors;
import java.util.stream.Stream;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class ScoreboardService {

    static final String MATCH_CONFLICT = "MATCH_CONFLICT";
    static final String MATCH_IN_REVIEW = "MATCH_IN_REVIEW";
    static final String MATCH_STALE = "MATCH_STALE";
    static final String MAT_HAS_INDIVIDUAL = "MAT_HAS_INDIVIDUAL";

    private static final Logger log = LoggerFactory.getLogger(ScoreboardService.class);

    private static final Set<MatchEventType> NEED_SIDE = EnumSet.of(
            MatchEventType.POINT,
            MatchEventType.POINT_REMOVED,
            MatchEventType.WARNING,
            MatchEventType.ONE_HAND_WARNING,
            MatchEventType.DISQUALIFICATION,
            MatchEventType.SUBMISSION,
            MatchEventType.EXTRA_TIME,
            MatchEventType.MAT_MANAGER_DECISION);
    private static final Set<MatchEventType> NEED_REASON = EnumSet.of(
            MatchEventType.WARNING,
            MatchEventType.ONE_HAND_WARNING,
            MatchEventType.DISQUALIFICATION,
            MatchEventType.CANCEL,
            MatchEventType.REOPEN);

    private static final Set<MatchEventType> MAY_NAME =
            EnumSet.of(MatchEventType.SUBMISSION, MatchEventType.POINT, MatchEventType.POINT_REMOVED);

    /** {@code conflictCode}: null when the action is applied (now or before), else the code of the 409. */
    public record Recorded(MatchView view, String conflictCode) {}

    private final MatchRepository matches;
    private final EventPhase phase;
    private final MatchEventRepository matchEvents;
    private final RejectedOpRepository rejectedOps;
    private final MatRepository mats;
    private final FightGroupRepository groups;
    private final GroupMemberRepository members;
    private final CompetitorDirectory directory;
    private final AccountRepository accounts;
    private final EventService events;
    private final EventAccess access;
    private final MatchWriter writer;
    private final Clock clock;
    private final MatchSurroundings surroundings;

    ScoreboardService(
            MatchRepository matches,
            MatchEventRepository matchEvents,
            RejectedOpRepository rejectedOps,
            MatRepository mats,
            FightGroupRepository groups,
            GroupMemberRepository members,
            CompetitorDirectory directory,
            AccountRepository accounts,
            EventService events,
            EventAccess access,
            MatchWriter writer,
            Clock clock,
            EventPhase phase,
            MatchSurroundings surroundings) {
        this.phase = phase;
        this.surroundings = surroundings;
        this.matches = matches;
        this.matchEvents = matchEvents;
        this.rejectedOps = rejectedOps;
        this.mats = mats;
        this.groups = groups;
        this.members = members;
        this.directory = directory;
        this.accounts = accounts;
        this.events = events;
        this.access = access;
        this.writer = writer;
        this.clock = clock;
    }

    /** The 409 of an offline action: the same on the first try and on every retry. */
    static EventException offlineConflict(String code) {
        return EventException.conflict(
                code,
                MATCH_CONFLICT.equals(code)
                        ? "The match clashed with another device: the club has to review it."
                        : "The match is waiting for the club's review.");
    }

    /** For the mat's mat manager and the club (who follows the timeline). */
    @Transactional(readOnly = true)
    MatchView view(UUID matchId, UUID accountId) {
        var match = matches.findById(matchId).orElseThrow(EventException::notFound);
        var roles = access.roles(match.getEventId(), accountId);
        if (roles.isEmpty()) {
            throw EventException.notFound();
        }
        // A team match in the pool can go to any mat: every mat manager may open it.
        var mat = matOrNull(match);
        var granted = access.permissions(match.getEventId(), accountId, roles);
        var allowed = EventPermission.watchesMats(granted)
                || (mat == null ? granted.contains(EventPermission.OWN_MAT) : isMatManager(mat, accountId, granted));
        if (!allowed) {
            throw EventException.forbidden();
        }
        return view(match, mat, events.get(match.getEventId()), clock.instant());
    }

    /**
     * Only the mat manager of the mat writes its matches. An action with {@code opId} (docs/modulos/offline.md)
     * is applied once and at its own time; if it clashes, it is kept for the club's review instead.
     */
    @Transactional
    Recorded record(UUID matchId, UUID accountId, MatchEventRequest request) {
        var match = matches.lockById(matchId).orElseThrow(EventException::notFound);
        var roles = access.roles(match.getEventId(), accountId);
        if (roles.isEmpty()) {
            throw EventException.notFound();
        }
        var mat = match.getMatId() == null ? matManagerMatOf(match, accountId).orElse(null) : mat(match);
        if (mat == null || !isMatManager(mat, accountId, access.permissions(match.getEventId(), accountId, roles))) {
            throw EventException.forbidden();
        }
        phase.requireInProgress(match.getEventId());
        return apply(match, mat, accountId, request);
    }

    /** The mat a team match from the pool goes to: the one of the mat manager who starts it. */
    Optional<Mat> matManagerMatOf(Match match, UUID accountId) {
        return mats.findByEventIdAndMatManagerAccountIdOrderByNumber(match.getEventId(), accountId).stream()
                .findFirst();
    }

    /**
     * An action rescued from a device's CSV (OfflineImportService), or played back by a test scenario: the caller
     * already checked, {@code actorId} is the mat manager who made it. Same path as the queue, so a known {@code opId} changes nothing.
     */
    @Transactional
    public Recorded recordImported(UUID matchId, UUID actorId, MatchEventRequest request) {
        var match = matches.lockById(matchId).orElseThrow(EventException::notFound);
        phase.requireInProgress(match.getEventId());
        var mat = match.getMatId() == null
                ? matManagerMatOf(match, actorId)
                        .orElseThrow(() -> EventException.conflict(
                                "MAT_MANAGER_WITHOUT_MAT", "The mat manager of this action has no mat now."))
                : mat(match);
        return apply(match, mat, actorId, request);
    }

    private Recorded apply(Match match, Mat mat, UUID accountId, MatchEventRequest request) {
        var event = events.get(mat.getEventId());
        var action = action(request, accountId);
        var serverNow = clock.instant();
        // Online, a mat with individual matches to play does not take one from the pool: they go first (Raul,
        // 2026-11-13). Without network the device already started it: accepted as it is.
        if (request.opId() == null
                && request.type() == MatchEventType.START
                && match.getMatId() == null
                && matches.findByEventId(match.getEventId()).stream()
                        .anyMatch(m -> mat.getId().equals(m.getMatId())
                                && m.getStatus() == Match.Status.PENDING
                                && !m.isInReview())) {
            throw EventException.conflict(MAT_HAS_INDIVIDUAL, "This mat has individual matches to play first.");
        }
        // A pool match is on this mat while it runs; refused or cancelled, it goes back to the pool.
        match.takeMat(mat.getId());
        var conflict = request.opId() == null
                ? recordOnline(match, event, action, request.knownEvents(), serverNow)
                : recordOffline(match, event, action, request, serverNow);
        match.backToPoolIf(groups.findById(match.getGroupId()).orElseThrow());
        return new Recorded(conflict == null ? view(match, mat, event, serverNow) : null, conflict);
    }

    private static MatchWriter.Action action(MatchEventRequest request, UUID accountId) {
        var type = request.type();
        var side = NEED_SIDE.contains(type) ? request.side() : null;
        var reason = request.reason() == null ? "" : request.reason().strip();
        if (NEED_SIDE.contains(type) && side == null) {
            throw EventException.invalid("Say which fighter.");
        }
        if (NEED_REASON.contains(type) && reason.isEmpty()) {
            throw EventException.invalid("This action needs a reason.");
        }
        var adjust = type == MatchEventType.CLOCK_ADJUST;
        if (adjust && (request.deltaMs() == null || request.deltaMs() == 0)) {
            throw EventException.invalid("A clock adjustment needs deltaMs.");
        }
        // Two tabs pressing at once would otherwise both count: every action says what it saw.
        if (request.knownEvents() == null) {
            throw EventException.invalid("Every action needs knownEvents.");
        }
        var scores = type == MatchEventType.POINT || type == MatchEventType.POINT_REMOVED;
        return new MatchWriter.Action(
                type,
                side,
                // A finish says which one (a submission, a total victory…) and a point which action, when the sport
                // has several.
                NEED_REASON.contains(type) || (MAY_NAME.contains(type) && !reason.isEmpty()) ? reason : null,
                adjust ? request.deltaMs() : null,
                request.opId(),
                accountId,
                scores && request.points() != null ? request.points() : 1);
    }

    // Online the mat manager sees the clash at once: refused, not sent to the club's review.
    private String recordOnline(Match match, Event event, MatchWriter.Action action, int knownEvents, Instant now) {
        if (match.isInReview()) {
            throw offlineConflict(MATCH_IN_REVIEW);
        }
        var history = new ArrayList<>(matchEvents.findByMatchIdOrderByPosition(match.getId()));
        if (knownEvents != MatchWriter.knownEvents(history)) {
            throw EventException.conflict(
                    MATCH_STALE, "The match changed on another device: check the scoreboard and try again.");
        }
        writer.append(match, event, history, action, now, true, true).ifPresent(refusal -> {
            if (FightGroup.DELIVERED_DETAIL.equals(refusal.detail())) {
                throw EventException.conflict(FightGroup.MEDALS_DELIVERED, refusal.detail());
            }
            throw switch (refusal.cause()) {
                case AGE -> EventException.invalid(refusal.detail());
                // MAT_BUSY, FIGHTER_BUSY, FIGHTER_RESTING…: the same names the review shows.
                default -> EventException.conflict(refusal.cause().name(), refusal.detail());
            };
        });
        return null;
    }

    private String recordOffline(
            Match match, Event event, MatchWriter.Action action, MatchEventRequest request, Instant serverNow) {
        // A retry gets the first answer, even if the club has applied the action since.
        var earlier = rejectedOps.findByOpId(action.opId());
        if (earlier.isPresent()) {
            return code(earlier.get().getCause());
        }
        if (matchEvents.existsByOpId(action.opId())) {
            return null;
        }
        var history = new ArrayList<>(matchEvents.findByMatchIdOrderByPosition(match.getId()));
        var now = MatchWriter.effectiveTime(history, request.at(), serverNow);
        if (match.isInReview()) {
            return reject(match, action, now, Cause.IN_REVIEW, serverNow);
        }
        if (request.knownEvents() != MatchWriter.knownEvents(history)) {
            return reject(match, action, now, Cause.KNOWN_EVENTS, serverNow);
        }
        return writer.append(match, event, history, action, now, true, false)
                .map(refusal -> reject(match, action, now, refusal.cause(), serverNow))
                .orElse(null);
    }

    // The first clash puts the match in review; from then on every device action waits for the club.
    private String reject(Match match, MatchWriter.Action action, Instant at, Cause cause, Instant serverNow) {
        var position = rejectedOps.countByMatchId(match.getId());
        rejectedOps.save(new RejectedOp(match.getId(), position, action, at, cause, serverNow));
        if (cause != Cause.IN_REVIEW) {
            match.putInReview(cause.name());
            log.info("Match {} put in review: {} on {}", match.getId(), cause, action.type());
        }
        return code(cause);
    }

    private static String code(Cause cause) {
        return cause == Cause.IN_REVIEW ? MATCH_IN_REVIEW : MATCH_CONFLICT;
    }

    MatchView view(Match match, Mat mat, Event event, Instant now) {
        var history = matchEvents.findByMatchIdOrderByPosition(match.getId());
        var state = writer.replay(event, match, history);
        var rules = state.rules();
        var group = groups.findById(match.getGroupId()).orElseThrow();
        var competitors = directory.of(match.getEventId());
        var ghosts = members.findByGroupIdInOrderByPosition(List.of(group.getId())).stream()
                .filter(GroupMember::isGhost)
                .map(GroupMember::getCompetitorId)
                .collect(Collectors.toSet());
        var pending = match.isInReview()
                ? rejectedOps.findByMatchIdAndResolutionIsNullOrderByPosition(match.getId())
                : List.<RejectedOp>of();
        var around = surroundings.of(match, event, group, competitors);
        var oneHand = writer.oneHandFighters(event, competitors.participants(match.getRedId(), match.getBlueId()));
        var actors = actors(Stream.concat(
                history.stream().map(MatchEvent::getActorAccountId),
                pending.stream().map(RejectedOp::getActorAccountId)));
        return new MatchView(
                match.getId(),
                match.getEventId(),
                mat == null ? null : mat.getId(),
                mat == null ? null : mat.getNumber(),
                group.getNumber(),
                match.getStatus(),
                (int) rules.length().toSeconds(),
                rules.pointsLimit(),
                state.remainingAt(now).toMillis(),
                state.isRunning(now),
                state.endReason(now).map(Enum::name).orElse(null),
                corner(state, Side.RED, competitors.get(match.getRedId()), ghosts, oneHand, around.red()),
                corner(state, Side.BLUE, competitors.get(match.getBlueId()), ghosts, oneHand, around.blue()),
                timeline(history, state, actors, rules.length()),
                now,
                match.isInReview() ? review(match, pending, actors) : null,
                match.getStatus() == Match.Status.PENDING ? around.readyAt(now) : null,
                Modality.warningReasons(event, match.getModalityId()),
                rules.scoring(),
                state.winner(now).orElse(null),
                state.needsExtraTime(now),
                state.needsMatManagerDecision(now),
                rules.test(),
                around.progress());
    }

    private Map<UUID, String> actors(Stream<UUID> ids) {
        return accounts.findAllById(ids.filter(Objects::nonNull).collect(Collectors.toSet())).stream()
                .collect(Collectors.toMap(Account::getId, Account::getEmail));
    }

    private static List<TimelineEntry> timeline(
            List<MatchEvent> history, MatchState state, Map<UUID, String> actors, Duration length) {
        var undone = history.stream()
                .map(MatchEvent::getTargetEventId)
                .filter(Objects::nonNull)
                .collect(Collectors.toSet());
        return history.stream()
                .map(e -> new TimelineEntry(
                        e.getId(),
                        e.getType(),
                        e.getSide(),
                        e.getReason(),
                        actors.get(e.getActorAccountId()),
                        e.getAt(),
                        e.getClockMs(),
                        e.isAutomatic(),
                        undone.contains(e.getId()),
                        state.gaveAutoPoint(e.getId()),
                        e.getOpId(),
                        e.getDeltaMs(),
                        e.isOvertimePoint(length),
                        e.getPoints()))
                .toList();
    }

    private static Review review(Match match, List<RejectedOp> pending, Map<UUID, String> actors) {
        return new Review(
                match.getReviewReason(),
                pending.stream()
                        .map(op -> new ReviewOp(
                                op.getOpId(),
                                op.getType(),
                                op.getSide(),
                                op.getReason(),
                                actors.get(op.getActorAccountId()),
                                op.getAt(),
                                op.getCreatedAt(),
                                op.getCause().name(),
                                op.getDeltaMs(),
                                op.getPoints()))
                        .toList());
    }

    private Corner corner(
            MatchState state,
            Side side,
            Competitor fighter,
            Set<UUID> ghosts,
            Set<UUID> oneHand,
            MatchSurroundings.Fighter around) {
        var tally = state.corner(side);
        return new Corner(
                fighter.isTeam() ? null : fighter.id(),
                fighter.isTeam() ? String.join(", ", fighter.memberNames()) : fighter.name(),
                ghosts.contains(fighter.id()),
                fighter.participantIds().stream().anyMatch(oneHand::contains),
                tally.points(),
                tally.warnings(),
                tally.oneHandWarnings(),
                state.disqualified() == side,
                fighter.isTeam() ? fighter.id() : null,
                fighter.teamNumber(),
                fighter.memberNames(),
                around.club(),
                around.lastMatchEnd(),
                around.readyAt());
    }

    private static boolean isMatManager(Mat mat, UUID accountId, Set<EventPermission> granted) {
        return granted.contains(EventPermission.OWN_MAT) && accountId.equals(mat.getMatManagerAccountId());
    }

    /** Null for a team match in the pool. */
    Mat matOrNull(Match match) {
        return match.getMatId() == null ? null : mat(match);
    }

    Mat mat(Match match) {
        return mats.findById(match.getMatId()).orElseThrow(EventException::notFound);
    }
}
