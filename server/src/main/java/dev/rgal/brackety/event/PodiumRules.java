package dev.rgal.brackety.event;

import java.util.HashSet;
import java.util.List;

/**
 * Who gets a medal in a group and what a tie does (Ajustes, «Podios y empates»): the event's, and a category's own when
 * it has one. The group's order is by wins; {@code firsts}, {@code seconds} and {@code thirds} hand out gold, silver
 * and bronze down that order. {@code tie}: what equal wins do; with CRITERIA, {@code criteria} in order and then
 * {@code fallback} (SHARE, MATCH or CLUB) for those still level. {@code prizes}: whether medals are given at all (Ajustes,
 * «Premios»); null is BY_GROUP.
 */
public record PodiumRules(
        int firsts,
        int seconds,
        int thirds,
        Tie tie,
        List<Criterion> criteria,
        Tie fallback,
        Prizes prizes,
        Order order) {

    /** Until the club says otherwise: what the Trofeo de Navidad always did, with two bronzes. */
    public static final PodiumRules DEFAULT =
            new PodiumRules(1, 1, 2, Tie.CRITERIA, List.of(Criterion.POINTS, Criterion.FEWER_WARNINGS), Tie.CLUB);

    /** How the Podios screen lists what is left to hand out. */
    public enum Order {
        LATEST_FIRST,
        BY_CATEGORY
    }

    public enum Prizes {
        /** No medals: nothing to hand out, no medal table. */
        NONE,
        BY_GROUP
    }

    public enum Tie {
        /** They share the place; the next one takes the next medal. */
        SHARE,
        CRITERIA,
        /** A match between them, which counts for nothing else. */
        MATCH,
        /** The club or the mat's mat manager orders them by hand. */
        CLUB
    }

    public enum Criterion {
        /** Most wins in the matches between the tied ones. */
        HEAD_TO_HEAD,
        POINTS,
        /** Points scored minus points received. */
        POINT_DIFF,
        FEWER_WARNINGS
    }

    public PodiumRules {
        criteria = criteria == null ? List.of() : List.copyOf(criteria);
        prizes = prizes == null ? Prizes.BY_GROUP : prizes;
        order = order == null ? Order.LATEST_FIRST : order;
    }

    public PodiumRules(int firsts, int seconds, int thirds, Tie tie, List<Criterion> criteria, Tie fallback) {
        this(firsts, seconds, thirds, tie, criteria, fallback, Prizes.BY_GROUP);
    }

    public PodiumRules(
            int firsts, int seconds, int thirds, Tie tie, List<Criterion> criteria, Tie fallback, Prizes prizes) {
        this(firsts, seconds, thirds, tie, criteria, fallback, prizes, Order.LATEST_FIRST);
    }

    public PodiumRules withPrizes(Prizes other) {
        return new PodiumRules(firsts, seconds, thirds, tie, criteria, fallback, other, order);
    }

    public boolean givesMedals() {
        return prizes != Prizes.NONE;
    }

    /** The medal of the {@code index}-th competitor (from 0) down the order: 1, 2, 3, or 0 for none. */
    public int medal(int index) {
        if (!givesMedals()) {
            return 0;
        }
        if (index < firsts) {
            return 1;
        }
        if (index < firsts + seconds) {
            return 2;
        }
        return index < firsts + seconds + thirds ? 3 : 0;
    }

    /** Null if they make sense, else why not. */
    public String problem() {
        if (firsts < 1 || seconds < 0 || thirds < 0 || firsts + seconds + thirds > 16) {
            return "A podium has 1 to 16 medals, one first at least.";
        }
        if (tie == null) {
            return "Say what a tie does.";
        }
        if (tie == Tie.CRITERIA) {
            if (criteria.isEmpty() || new HashSet<>(criteria).size() != criteria.size()) {
                return "Criteria: one at least, each once.";
            }
            if (fallback == null || fallback == Tie.CRITERIA) {
                return "Say what a tie the criteria do not break does: SHARE, MATCH or CLUB.";
            }
        }
        return null;
    }

    /** These medals with the way of breaking ties of {@code other}. */
    public PodiumRules withTieOf(PodiumRules other) {
        return new PodiumRules(firsts, seconds, thirds, other.tie, other.criteria, other.fallback, prizes, order);
    }

    /** What still-level competitors do once the criteria are spent (or none apply). */
    public Tie last() {
        return tie == Tie.CRITERIA ? fallback : tie;
    }
}
