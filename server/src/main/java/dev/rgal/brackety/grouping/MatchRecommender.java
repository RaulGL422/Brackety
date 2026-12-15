package dev.rgal.brackety.grouping;

import java.time.Duration;
import java.time.Instant;
import java.util.Comparator;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Objects;
import java.util.Optional;
import java.util.Set;
import java.util.UUID;
import java.util.function.ToLongFunction;

/**
 * Picks the match a mat manager should run next on a mat (docs/modulos/prototipo-f1.md):
 *
 * <ol>
 *   <li>only each category's earliest test still pending on the mat: a category plays its tests in order, the next one
 *       once every match of the current one is played (Trofeo de Navidad), whatever the other categories on the mat
 *       are playing; without tests, all are of the same;
 *   <li>never one with a fighter who is fighting right now on any mat (a wildcard can be elsewhere), nor one with a
 *       fighter who has not had the least rest since their last match; a team is busy or resting when any of its
 *       members is;
 *   <li>if possible, nobody from the match that has just finished on this mat;
 *   <li>first the matches with most fighters who have not fought yet;
 *   <li>then the most combined rest of both fighters, where sums less than one match slot apart
 *       count as equal; a team rests as little as its least rested member;
 *   <li>among equals, the group that has gone longest without a match, so groups alternate; then group number and
 *       round-robin order.
 * </ol>
 */
final class MatchRecommender {

    /**
     * {@code red} and {@code blue}: a participant's or a team's id. {@code stage}: the place of its test in its
     * {@code category}'s (0 without tests).
     */
    record Candidate(
            UUID matchId, UUID groupId, int groupNumber, int order, UUID red, UUID blue, int stage, UUID category) {

        Candidate(UUID matchId, UUID groupId, int groupNumber, int order, UUID red, UUID blue) {
            this(matchId, groupId, groupNumber, order, red, blue, 0, null);
        }

        Candidate(UUID matchId, UUID groupId, int groupNumber, int order, UUID red, UUID blue, int stage) {
            this(matchId, groupId, groupNumber, order, red, blue, stage, null);
        }
    }

    /**
     * @param slot one match plus the changeover: rest sums closer than this are equal
     * @param lastFought when each person last finished a match on any mat; absent = not fought yet
     * @param groupCreated when each group was created: the rest of a fighter who has not fought yet
     * @param groupLastPlayed when each group last finished a match; absent = never
     * @param busy people in a match in progress on any mat (or proposed to another mat)
     * @param justFought people of the last match finished on this mat
     * @param teamMembers the members of each team; every other id is a single participant
     * @param minRest the least time between the end of a person's match and the start of their next one
     * @param matchRest the matches whose least rest is another: its test's own, or none when the club waived it
     */
    record Context(
            Instant now,
            Duration slot,
            Map<UUID, Instant> lastFought,
            Map<UUID, Instant> groupCreated,
            Map<UUID, Instant> groupLastPlayed,
            Set<UUID> busy,
            Set<UUID> justFought,
            Map<UUID, Set<UUID>> teamMembers,
            Duration minRest,
            Map<UUID, Duration> matchRest) {

        /** Every match with the same least rest. */
        Context(
                Instant now,
                Duration slot,
                Map<UUID, Instant> lastFought,
                Map<UUID, Instant> groupCreated,
                Map<UUID, Instant> groupLastPlayed,
                Set<UUID> busy,
                Set<UUID> justFought,
                Map<UUID, Set<UUID>> teamMembers,
                Duration minRest) {
            this(
                    now,
                    slot,
                    lastFought,
                    groupCreated,
                    groupLastPlayed,
                    busy,
                    justFought,
                    teamMembers,
                    minRest,
                    Map.of());
        }

        Context forMat(Duration slot, Set<UUID> justFought) {
            return new Context(
                    now,
                    slot,
                    lastFought,
                    groupCreated,
                    groupLastPlayed,
                    busy,
                    justFought,
                    teamMembers,
                    minRest,
                    matchRest);
        }

        Context alsoBusy(Set<UUID> more) {
            var all = new HashSet<>(busy);
            all.addAll(more);
            return new Context(
                    now,
                    slot,
                    lastFought,
                    groupCreated,
                    groupLastPlayed,
                    all,
                    justFought,
                    teamMembers,
                    minRest,
                    matchRest);
        }

        boolean isFree(Candidate c) {
            return people(c).stream().noneMatch(busy::contains);
        }

        boolean isRested(Candidate c) {
            return people(c).stream().noneMatch(justFought::contains);
        }

        /** The least rest before {@code matchId}. */
        Duration restOf(UUID matchId) {
            return matchRest.getOrDefault(matchId, minRest);
        }

        /** When every person of the match has had the least rest: {@code Instant.MIN} if nobody has fought. */
        Instant readyAt(Candidate c) {
            var rest = restOf(c.matchId());
            if (rest.isZero()) {
                return Instant.MIN;
            }
            return people(c).stream()
                    .filter(lastFought::containsKey)
                    .map(p -> lastFought.get(p).plus(rest))
                    .max(Comparator.naturalOrder())
                    .orElse(Instant.MIN);
        }

        boolean isReady(Candidate c) {
            return !readyAt(c).isAfter(now);
        }

        int notFoughtYet(Candidate c) {
            return notFought(c.red()) + notFought(c.blue());
        }

        long restSeconds(Candidate c) {
            return rest(c.red(), c) + rest(c.blue(), c);
        }

        /** Everyone in the match: the participants, or the teams' members. */
        Set<UUID> people(Candidate c) {
            var all = new HashSet<>(people(c.red()));
            all.addAll(people(c.blue()));
            return all;
        }

        private Set<UUID> people(UUID fighter) {
            return teamMembers.getOrDefault(fighter, Set.of(fighter));
        }

        private int notFought(UUID fighter) {
            return people(fighter).stream().anyMatch(lastFought::containsKey) ? 0 : 1;
        }

        private long rest(UUID fighter, Candidate c) {
            return people(fighter).stream()
                    .mapToLong(p -> Duration.between(lastFought.getOrDefault(p, groupCreated.get(c.groupId())), now)
                            .toSeconds())
                    .min()
                    .orElseThrow();
        }
    }

    private MatchRecommender() {}

    static Optional<Candidate> recommend(List<Candidate> pending, Context ctx) {
        var options = pending.stream()
                .filter(c -> c.stage() == firstStage(pending, c.category()) && ctx.isFree(c) && ctx.isReady(c))
                .toList();
        var rested = options.stream().filter(ctx::isRested).toList();
        if (!rested.isEmpty()) {
            options = rested;
        }
        options = keepMax(options, ctx::notFoughtYet, 0);
        options = keepMax(options, ctx::restSeconds, ctx.slot().toSeconds() - 1);
        return options.stream()
                .min(Comparator.<Candidate, Instant>comparing(
                                c -> ctx.groupLastPlayed().get(c.groupId()),
                                Comparator.nullsFirst(Comparator.naturalOrder()))
                        .thenComparingInt(Candidate::groupNumber)
                        .thenComparingInt(Candidate::order));
    }

    /** The earliest test of {@code category} in {@code pending}: the one it plays now on its mat. */
    static int firstStage(List<Candidate> pending, UUID category) {
        return pending.stream()
                .filter(c -> Objects.equals(c.category(), category))
                .mapToInt(Candidate::stage)
                .min()
                .orElse(0);
    }

    private static List<Candidate> keepMax(List<Candidate> options, ToLongFunction<Candidate> value, long tolerance) {
        var max = options.stream().mapToLong(value).max().orElse(0);
        return options.stream()
                .filter(c -> value.applyAsLong(c) >= max - tolerance)
                .toList();
    }
}
