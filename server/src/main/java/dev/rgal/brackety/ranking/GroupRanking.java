package dev.rgal.brackety.ranking;

import dev.rgal.brackety.event.PodiumRules;
import dev.rgal.brackety.event.PodiumRules.Criterion;
import dev.rgal.brackety.event.PodiumRules.Tie;
import dev.rgal.brackety.grouping.Competitor;
import dev.rgal.brackety.grouping.Match;
import dev.rgal.brackety.ranking.dto.GroupStandings;
import dev.rgal.brackety.scoreboard.MatchWarnings;
import dev.rgal.brackety.scoreboard.Side;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.UUID;
import java.util.function.ToIntFunction;

/**
 * The order and medals of a group under its podium rules (Ajustes, «Podios y empates»). Most wins first; equal wins
 * go through the rules' tie handling. Only a tie that changes someone's medal waits for anything: the others share.
 */
final class GroupRanking {

    /** A competitor's numbers over the group's matches; tiebreak matches are not in them. */
    static final class Tally {
        final UUID id;
        int wins;
        int losses;
        int points;
        int against;
        int warnings;
        int offMatchWarnings;
        boolean note;

        Tally(UUID id) {
            this.id = id;
        }

        /** Adds one finished match, seen from {@code side}. */
        void add(Match m, Side side, int score, int against, MatchWarnings.Count warned) {
            wins += side.name().equals(m.getWinnerSide()) ? 1 : 0;
            losses += m.getWinnerSide() != null && !side.name().equals(m.getWinnerSide()) ? 1 : 0;
            points += score;
            this.against += against;
            warnings += warned.of(side);
        }

        /** A warning away from any match counts as one of a match; a note changes nothing. */
        void remark(boolean warning) {
            if (warning) {
                warnings++;
                offMatchWarnings++;
            } else {
                note = true;
            }
        }
    }

    /** A finished match between two of the group, for head to head and tiebreaks. {@code winner}: null on a draw. */
    record Result(UUID red, UUID blue, UUID winner, boolean tiebreak, boolean finished) {
        static Result of(Match m) {
            var winner = Side.RED.name().equals(m.getWinnerSide())
                    ? m.getRedId()
                    : Side.BLUE.name().equals(m.getWinnerSide()) ? m.getBlueId() : null;
            return new Result(
                    m.getRedId(), m.getBlueId(), winner, m.isTiebreak(), m.getStatus() == Match.Status.FINISHED);
        }
    }

    /** What a tie still waits for, once the group is over. */
    enum Pending {
        /** The club or the mat manager orders them. */
        DECIDE,
        /** A tiebreak match to add. */
        MATCH,
        /** Tiebreak matches added, some still to fight. */
        MATCH_RUNNING
    }

    /**
     * {@code position}: 1 for the best, shared by those level. {@code medal}: 1, 2, 3, or 0 for none. {@code tied}: in
     * a tie that waits for something. {@code decided}: placed by the mat manager's order or a tiebreak match.
     */
    record Ranked(Tally tally, int position, int medal, boolean tied, boolean decided) {
        /** As the club and the mat manager see it: {@code who} null for someone no longer entered. */
        GroupStandings.Row row(Competitor who) {
            return new GroupStandings.Row(
                    tally.id,
                    who == null ? null : who.name(),
                    who == null ? null : who.teamNumber(),
                    tally.wins,
                    tally.losses,
                    tally.points,
                    tally.warnings,
                    tally.offMatchWarnings,
                    tally.note,
                    position,
                    medal,
                    tied,
                    decided);
        }
    }

    record Outcome(List<Ranked> rows, Pending pending) {}

    private enum Kind {
        ONE,
        SHARED,
        WAITING
    }

    private record Slot(List<Tally> tallies, Kind kind, Pending waits) {}

    private final PodiumRules rules;
    private final List<Result> results;
    private final Map<UUID, Integer> decision;

    /** Those a tie left level until the mat manager's order or a tiebreak match placed them. */
    private final Set<UUID> settled = new HashSet<>();

    private GroupRanking(PodiumRules rules, List<Result> results, Map<UUID, Integer> decision) {
        this.rules = rules;
        this.results = results;
        this.decision = decision;
    }

    /**
     * {@code decision}: the club's order for a tie (competitor → rank), if any. {@code complete}: every match of the
     * group is over; until then nothing waits.
     */
    static Outcome rank(
            List<Tally> tallies,
            List<Result> results,
            PodiumRules rules,
            Map<UUID, Integer> decision,
            boolean complete) {
        var ranking = new GroupRanking(rules, results, decision);
        var sorted = new ArrayList<>(tallies);
        sorted.sort(Comparator.<Tally>comparingInt(t -> t.wins).reversed());
        var slots = new ArrayList<Slot>();
        for (var block : split(sorted, t -> t.wins)) {
            ranking.resolve(block, rules.tie(), 0, slots);
        }
        return ranking.place(slots, complete);
    }

    private void resolve(List<Tally> block, Tie how, int criterion, List<Slot> out) {
        if (block.size() == 1) {
            out.add(new Slot(block, Kind.ONE, null));
            return;
        }
        switch (how) {
            case CRITERIA -> {
                if (criterion == rules.criteria().size()) {
                    resolve(block, rules.last(), 0, out);
                    return;
                }
                var key = key(rules.criteria().get(criterion), block);
                var sorted = new ArrayList<>(block);
                sorted.sort(Comparator.comparingInt(key).reversed());
                for (var part : split(sorted, key)) {
                    resolve(part, Tie.CRITERIA, criterion + 1, out);
                }
            }
            case SHARE -> out.add(new Slot(block, Kind.SHARED, null));
            case CLUB -> {
                if (decision.keySet().equals(ids(block))) {
                    var ordered = new ArrayList<>(block);
                    ordered.sort(Comparator.comparingInt(t -> decision.get(t.id)));
                    settled.addAll(ids(block));
                    ordered.forEach(t -> out.add(new Slot(List.of(t), Kind.ONE, null)));
                } else {
                    out.add(new Slot(block, Kind.WAITING, Pending.DECIDE));
                }
            }
            case MATCH -> {
                var ids = ids(block);
                var between = results.stream()
                        .filter(r -> r.tiebreak() && ids.contains(r.red()) && ids.contains(r.blue()))
                        .toList();
                if (between.isEmpty()) {
                    out.add(new Slot(block, Kind.WAITING, Pending.MATCH));
                } else if (between.stream().anyMatch(r -> !r.finished())) {
                    out.add(new Slot(block, Kind.WAITING, Pending.MATCH_RUNNING));
                } else {
                    ToIntFunction<Tally> won = t -> (int) between.stream()
                            .filter(r -> t.id.equals(r.winner()))
                            .count();
                    var sorted = new ArrayList<>(block);
                    sorted.sort(Comparator.comparingInt(won).reversed());
                    settled.addAll(ids);
                    // Still level after their tiebreak (a draw, a circle of three): the club orders them.
                    for (var part : split(sorted, won)) {
                        resolve(part, Tie.CLUB, 0, out);
                    }
                }
            }
        }
    }

    private ToIntFunction<Tally> key(Criterion criterion, List<Tally> block) {
        return switch (criterion) {
            case POINTS -> t -> t.points;
            case POINT_DIFF -> t -> t.points - t.against;
            case FEWER_WARNINGS -> t -> -t.warnings;
            case HEAD_TO_HEAD -> {
                var ids = ids(block);
                var wins = new HashMap<UUID, Integer>();
                results.stream()
                        .filter(r -> r.finished() && !r.tiebreak() && r.winner() != null)
                        .filter(r -> ids.contains(r.red()) && ids.contains(r.blue()))
                        .forEach(r -> wins.merge(r.winner(), 1, Integer::sum));
                yield t -> wins.getOrDefault(t.id, 0);
            }
        };
    }

    private Outcome place(List<Slot> slots, boolean complete) {
        var rows = new ArrayList<Ranked>();
        Pending pending = null;
        var index = 0;
        for (var slot : slots) {
            var position = rows.size() + 1;
            var n = slot.tallies().size();
            switch (slot.kind()) {
                case ONE -> {
                    var t = slot.tallies().getFirst();
                    rows.add(new Ranked(t, position, rules.medal(index++), false, settled.contains(t.id)));
                }
                // They share one place: the next one takes the next medal.
                case SHARED -> {
                    var medal = rules.medal(index++);
                    slot.tallies().forEach(t -> rows.add(new Ranked(t, position, medal, false, false)));
                }
                case WAITING -> {
                    var first = rules.medal(index);
                    var matters = rules.medal(index + n - 1) != first;
                    var tied = matters && complete;
                    if (tied && pending == null) {
                        pending = slot.waits();
                    }
                    slot.tallies().forEach(t -> rows.add(new Ranked(t, position, first, tied, false)));
                    index += n;
                }
            }
        }
        return new Outcome(rows, pending);
    }

    /** Runs of equal key, in order. */
    private static List<List<Tally>> split(List<Tally> sorted, ToIntFunction<Tally> key) {
        var parts = new ArrayList<List<Tally>>();
        for (int i = 0; i < sorted.size(); ) {
            var value = key.applyAsInt(sorted.get(i));
            var part = new ArrayList<Tally>();
            while (i < sorted.size() && key.applyAsInt(sorted.get(i)) == value) {
                part.add(sorted.get(i++));
            }
            parts.add(part);
        }
        return parts;
    }

    private static Set<UUID> ids(List<Tally> block) {
        var ids = new HashSet<UUID>();
        block.forEach(t -> ids.add(t.id));
        return ids;
    }
}
