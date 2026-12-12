package dev.rgal.brackety.grouping;

import dev.rgal.brackety.event.Event;
import dev.rgal.brackety.event.EventCategory;
import dev.rgal.brackety.event.EventCategoryRepository;
import dev.rgal.brackety.event.Mat;
import dev.rgal.brackety.event.MatRepository;
import dev.rgal.brackety.event.Modality;
import dev.rgal.brackety.grouping.MatchDispatch.MatView;
import dev.rgal.brackety.grouping.MatchRecommender.Candidate;
import dev.rgal.brackety.grouping.MatchRecommender.Context;
import dev.rgal.brackety.grouping.dto.MatBoardResponse.Corner;
import java.time.Duration;
import java.time.Instant;
import java.util.ArrayList;
import java.util.Collections;
import java.util.Comparator;
import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.Set;
import java.util.UUID;
import java.util.concurrent.ConcurrentHashMap;
import java.util.function.Function;
import java.util.stream.Collectors;
import org.springframework.stereotype.Component;

/** Every mat and the team pool of an event right now, with what each idle mat should start (MatchDispatch). */
@Component
class MatFloor {

    /** Why a pending match cannot start now. */
    enum Wait {
        REVIEW,
        /** A team match of this mat's queue: it waits for the mat's individual matches (Raul, 2026-11-13). */
        AFTER_INDIVIDUAL,
        BUSY,
        RESTING,
        OTHER_MAT,
        /** Someone in it is in the match proposed to another mat: expected there first. A hint, like OTHER_MAT. */
        RESERVED,
        /**
         * Of a later test than its mat plays now (Trofeo de Navidad): not proposed until the current one is over. A
         * hint, like OTHER_MAT: a stalled match does not hold the mat.
         */
        LATER_TEST
    }

    record Floor(
            List<Mat> mats,
            List<Match> matches,
            Map<UUID, FightGroup> groups,
            Competitors competitors,
            Context context,
            Map<UUID, MatView> views,
            Map<UUID, Candidate> proposals,
            Map<UUID, List<UUID>> tests) {

        /** The mat takes team matches from the pool: no individual match is pending on it. */
        boolean takesPool(UUID matId) {
            return views.get(matId).individual().isEmpty();
        }

        boolean running(UUID matId) {
            return views.get(matId).running();
        }

        /** Null if it can start now. */
        Wait waitOf(Match m, UUID matId) {
            if (m.isInReview()) {
                return Wait.REVIEW;
            }
            if (m.getMatId() == null && !takesPool(matId)) {
                return Wait.AFTER_INDIVIDUAL;
            }
            var c = candidate(m);
            if (!context.isFree(c)) {
                return Wait.BUSY;
            }
            if (!context.isReady(c)) {
                return Wait.RESTING;
            }
            if (proposedTo(m).filter(other -> !other.equals(matId)).isPresent()) {
                return Wait.OTHER_MAT;
            }
            if (reservedBy(m, matId).isPresent()) {
                return Wait.RESERVED;
            }
            var onMat = views.get(matId).individual();
            return m.getMatId() != null && c.stage() > MatchRecommender.firstStage(onMat, c.category())
                    ? Wait.LATER_TEST
                    : null;
        }

        /** Another mat whose proposed match has someone of {@code m}. */
        Optional<UUID> reservedBy(Match m, UUID matId) {
            var people = context.people(candidate(m));
            return proposals.entrySet().stream()
                    .filter(e ->
                            !e.getKey().equals(matId) && !e.getValue().matchId().equals(m.getId()))
                    .filter(e -> context.people(e.getValue()).stream().anyMatch(people::contains))
                    .map(Map.Entry::getKey)
                    .findFirst();
        }

        Instant readyAt(Match m) {
            return context.readyAt(candidate(m));
        }

        Optional<UUID> proposedTo(Match m) {
            return proposals.entrySet().stream()
                    .filter(e -> e.getValue().matchId().equals(m.getId()))
                    .map(Map.Entry::getKey)
                    .findFirst();
        }

        Integer matNumber(UUID matId) {
            return mats.stream()
                    .filter(x -> x.getId().equals(matId))
                    .map(Mat::getNumber)
                    .findFirst()
                    .orElse(null);
        }

        Candidate candidate(Match m) {
            return MatFloor.candidate(m, groups.get(m.getGroupId()), tests);
        }

        /** For one corner of a pending match: see {@link Corner}. */
        Corner corner(Match m, UUID fighterId, Event event) {
            var people = competitors.participants(fighterId);
            Integer fightingOn = null;
            var freeAt = context.readyAt(new Candidate(m.getId(), null, 0, 0, fighterId, fighterId));
            var pendingMats = new ArrayList<Integer>();
            for (var other : matches) {
                if (other.getId().equals(m.getId())
                        || Collections.disjoint(
                                people, competitors.participants(other.getRedId(), other.getBlueId()))) {
                    continue;
                }
                if (other.getStatus() == Match.Status.IN_PROGRESS) {
                    fightingOn = matNumber(other.getMatId());
                    var end = other.getStartedAt()
                            .plusSeconds(event.modality().matchSeconds(other.isTeamMatch()))
                            .plus(context.restOf(m.getId()));
                    freeAt = later(freeAt, end);
                } else if (other.getStatus() == Match.Status.PENDING && other.getMatId() != null) {
                    pendingMats.add(matNumber(other.getMatId()));
                }
            }
            pendingMats.sort(Comparator.naturalOrder());
            return new Corner(fightingOn, freeAt.isAfter(context.now()) ? freeAt : null, pendingMats);
        }
    }

    private final MatRepository mats;
    private final FightGroupRepository groups;
    private final MatchRepository matches;
    private final CompetitorDirectory directory;
    private final EventCategoryRepository categories;

    // Per event, the last match proposed to each mat, so the next deal keeps it while it can (MatchDispatch). A
    // hint only: after a restart the pool is dealt afresh.
    private final Map<UUID, Map<UUID, UUID>> lastProposals = new ConcurrentHashMap<>();

    MatFloor(
            MatRepository mats,
            FightGroupRepository groups,
            MatchRepository matches,
            CompetitorDirectory directory,
            EventCategoryRepository categories) {
        this.categories = categories;
        this.mats = mats;
        this.groups = groups;
        this.matches = matches;
        this.directory = directory;
    }

    Floor load(Event event, Instant now) {
        var eventMats = mats.findByEventIdOrderByNumber(event.getId());
        var eventMatches = matches.findByEventId(event.getId());
        var groupById = groups.findByEventId(event.getId()).stream()
                .collect(Collectors.toMap(FightGroup::getId, Function.identity()));
        var competitors = directory.of(event.getId());
        // Only an event with tests reads its categories' order: the board of any other stays as cheap as before.
        Map<UUID, List<UUID>> tests = event.tests().isEmpty()
                ? Map.of()
                : categories.findByEventIdOrderByMinAge(event.getId()).stream()
                        .collect(Collectors.toMap(EventCategory::getId, EventCategory::getTestIds));

        var busy = new HashSet<UUID>();
        var lastFought = new HashMap<UUID, Instant>();
        var groupLastPlayed = new HashMap<UUID, Instant>();
        for (var m : eventMatches) {
            var people = competitors.participants(m.getRedId(), m.getBlueId());
            if (m.getStatus() == Match.Status.IN_PROGRESS) {
                busy.addAll(people);
            }
            if (m.getFinishedAt() != null) {
                people.forEach(p -> lastFought.merge(p, m.getFinishedAt(), MatFloor::later));
                groupLastPlayed.merge(m.getGroupId(), m.getFinishedAt(), MatFloor::later);
            }
        }
        var context = new Context(
                now,
                slot(event, false),
                lastFought,
                groupById.values().stream().collect(Collectors.toMap(FightGroup::getId, FightGroup::getCreatedAt)),
                groupLastPlayed,
                busy,
                Set.of(),
                competitors.teamMembers(),
                Modality.minRest(event, null),
                matchRest(event, eventMatches));

        var views = new HashMap<UUID, MatView>();
        for (var mat : eventMats) {
            var onMat = eventMatches.stream()
                    .filter(m -> mat.getId().equals(m.getMatId()))
                    .toList();
            var last = onMat.stream()
                    .filter(m -> m.getFinishedAt() != null)
                    .max(Comparator.comparing(Match::getFinishedAt));
            views.put(
                    mat.getId(),
                    new MatView(
                            mat.getId(),
                            mat.getNumber(),
                            mat.getMatManagerAccountId() != null,
                            onMat.stream().anyMatch(m -> m.getStatus() == Match.Status.IN_PROGRESS),
                            last.map(Match::getFinishedAt).orElse(null),
                            last.map(m -> competitors.participants(m.getRedId(), m.getBlueId()))
                                    .orElse(Set.of()),
                            onMat.stream()
                                    .filter(m -> m.getStatus() == Match.Status.PENDING && !m.isInReview())
                                    .map(m -> candidate(m, groupById.get(m.getGroupId()), tests))
                                    .toList()));
        }
        var pool = eventMatches.stream()
                .filter(m -> m.getMatId() == null && m.getStatus() == Match.Status.PENDING && !m.isInReview())
                .map(m -> candidate(m, groupById.get(m.getGroupId()), tests))
                .toList();
        var proposals = MatchDispatch.recommend(
                eventMats.stream().map(m -> views.get(m.getId())).toList(),
                pool,
                context,
                slot(event, false),
                slot(event, true),
                lastProposals.getOrDefault(event.getId(), Map.of()));
        lastProposals.put(
                event.getId(),
                proposals.entrySet().stream()
                        .collect(Collectors.toMap(
                                Map.Entry::getKey, e -> e.getValue().matchId())));
        return new Floor(eventMats, eventMatches, groupById, competitors, context, views, proposals, tests);
    }

    static Duration slot(Event event, boolean teams) {
        return Duration.ofSeconds(
                event.modality().matchSeconds(teams) + event.modality().getChangeoverSeconds());
    }

    // Each test its own rest (Raul, 2026-12-10); a waived match none.
    private static Map<UUID, Duration> matchRest(Event event, List<Match> eventMatches) {
        var byMatch = new HashMap<UUID, Duration>();
        for (var m : eventMatches) {
            var rest = m.isRestWaived() ? Duration.ZERO : Modality.minRest(event, m.getModalityId());
            if (!rest.equals(Modality.minRest(event, null))) {
                byMatch.put(m.getId(), rest);
            }
        }
        return byMatch;
    }

    // Its stage: where its test is in its category's tests; categories on one mat move on to their next test apart.
    static Candidate candidate(Match m, FightGroup group, Map<UUID, List<UUID>> tests) {
        var stage = m.getModalityId() == null
                ? 0
                : tests.getOrDefault(group.getCategoryId(), List.of()).indexOf(m.getModalityId());
        return new Candidate(
                m.getId(),
                m.getGroupId(),
                group.getNumber(),
                m.getOrderIndex(),
                m.getRedId(),
                m.getBlueId(),
                Math.max(stage, 0),
                group.getCategoryId());
    }

    private static Instant later(Instant a, Instant b) {
        return a.isAfter(b) ? a : b;
    }
}
