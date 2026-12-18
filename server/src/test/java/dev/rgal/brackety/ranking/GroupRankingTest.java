package dev.rgal.brackety.ranking;

import static org.assertj.core.api.Assertions.assertThat;

import dev.rgal.brackety.event.PodiumRules;
import dev.rgal.brackety.event.PodiumRules.Criterion;
import dev.rgal.brackety.event.PodiumRules.Tie;
import dev.rgal.brackety.ranking.GroupRanking.Pending;
import dev.rgal.brackety.ranking.GroupRanking.Ranked;
import dev.rgal.brackety.ranking.GroupRanking.Result;
import dev.rgal.brackety.ranking.GroupRanking.Tally;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import org.junit.jupiter.api.Test;

/** The group's medals under each podium rule (Ajustes, «Podios y empates»), with groups of 0 to 5. */
class GroupRankingTest {

    private final List<Tally> tallies = new ArrayList<>();
    private final List<Result> results = new ArrayList<>();

    private Tally fighter(int wins, int points, int against, int warnings) {
        var t = new Tally(UUID.randomUUID());
        t.wins = wins;
        t.points = points;
        t.against = against;
        t.warnings = warnings;
        tallies.add(t);
        return t;
    }

    private static PodiumRules rules(int firsts, int seconds, int thirds, Tie tie, Tie fallback, Criterion... c) {
        return new PodiumRules(firsts, seconds, thirds, tie, List.of(c), fallback);
    }

    private GroupRanking.Outcome rank(PodiumRules rules) {
        return GroupRanking.rank(tallies, results, rules, Map.of(), true);
    }

    private static List<Integer> medals(GroupRanking.Outcome outcome) {
        return outcome.rows().stream().map(Ranked::medal).toList();
    }

    @Test
    void anEmptyGroupHasNobody() {
        assertThat(rank(PodiumRules.DEFAULT).rows()).isEmpty();
    }

    @Test
    void oneFirstOneSecondTwoThirdsInGroupsOfThreeFourAndFive() {
        fighter(2, 0, 0, 0);
        fighter(1, 0, 0, 0);
        fighter(0, 0, 0, 0);
        assertThat(medals(rank(PodiumRules.DEFAULT))).containsExactly(1, 2, 3);

        fighter(-1, 0, 0, 0);
        assertThat(medals(rank(PodiumRules.DEFAULT))).containsExactly(1, 2, 3, 3);

        fighter(-2, 0, 0, 0);
        assertThat(medals(rank(PodiumRules.DEFAULT))).containsExactly(1, 2, 3, 3, 0);
    }

    @Test
    void twoFirstsAndNoThirds() {
        fighter(3, 0, 0, 0);
        fighter(2, 0, 0, 0);
        fighter(1, 0, 0, 0);
        fighter(0, 0, 0, 0);
        assertThat(medals(rank(rules(2, 1, 0, Tie.SHARE, null)))).containsExactly(1, 1, 2, 0);
    }

    @Test
    void criteriaBreakATieInOrderAndAHeadToHeadOnlyCountsTheTiedOnes() {
        var a = fighter(3, 10, 5, 0);
        var b = fighter(2, 9, 2, 1);
        var c = fighter(2, 9, 6, 0);
        fighter(0, 0, 0, 0);
        results.add(new Result(c.id, b.id, c.id, false, true));
        results.add(new Result(a.id, b.id, b.id, false, true));

        var byHead = rank(rules(1, 1, 2, Tie.CRITERIA, Tie.CLUB, Criterion.HEAD_TO_HEAD, Criterion.POINT_DIFF));
        assertThat(byHead.rows().get(1).tally()).isEqualTo(c);
        assertThat(byHead.pending()).isNull();

        var byDiff = rank(rules(1, 1, 2, Tie.CRITERIA, Tie.CLUB, Criterion.POINT_DIFF, Criterion.HEAD_TO_HEAD));
        assertThat(byDiff.rows().get(1).tally()).isEqualTo(b);
        assertThat(medals(byDiff)).containsExactly(1, 2, 3, 3);
    }

    @Test
    void aSharedPlaceGivesTheNextOneTheNextMedal() {
        fighter(3, 0, 0, 0);
        fighter(2, 0, 0, 0);
        fighter(2, 0, 0, 0);
        fighter(1, 0, 0, 0);
        fighter(0, 0, 0, 0);
        var outcome = rank(rules(1, 1, 2, Tie.SHARE, null));
        assertThat(medals(outcome)).containsExactly(1, 2, 2, 3, 3);
        assertThat(outcome.rows().stream().map(Ranked::position)).containsExactly(1, 2, 2, 4, 5);
        assertThat(outcome.pending()).isNull();
    }

    @Test
    void aTieTheCriteriaLeaveWaitsForTheClubOnlyWhenItChangesAMedal() {
        fighter(3, 0, 0, 0);
        var b = fighter(2, 5, 0, 0);
        var c = fighter(2, 5, 0, 0);
        fighter(1, 0, 0, 0);
        var outcome = rank(PodiumRules.DEFAULT);
        assertThat(outcome.pending()).isEqualTo(Pending.DECIDE);
        assertThat(outcome.rows().stream().map(Ranked::tied)).containsExactly(false, true, true, false);

        var decided = GroupRanking.rank(tallies, results, PodiumRules.DEFAULT, Map.of(c.id, 0, b.id, 1), true);
        assertThat(decided.pending()).isNull();
        assertThat(decided.rows().get(1).tally()).isEqualTo(c);
        assertThat(medals(decided)).containsExactly(1, 2, 3, 3);
        assertThat(decided.rows().stream().map(Ranked::decided)).containsExactly(false, true, true, false);
        assertThat(outcome.rows().stream().anyMatch(Ranked::decided)).isFalse();
    }

    @Test
    void aTieForTheTwoBronzesWaitsForNothing() {
        fighter(3, 0, 0, 0);
        fighter(2, 0, 0, 0);
        fighter(1, 0, 0, 0);
        fighter(1, 0, 0, 0);
        var outcome = rank(PodiumRules.DEFAULT);
        assertThat(outcome.pending()).isNull();
        assertThat(medals(outcome)).containsExactly(1, 2, 3, 3);
    }

    @Test
    void untilTheGroupIsOverNothingWaits() {
        fighter(1, 0, 0, 0);
        fighter(1, 0, 0, 0);
        fighter(0, 0, 0, 0);
        var outcome = GroupRanking.rank(tallies, results, PodiumRules.DEFAULT, Map.of(), false);
        assertThat(outcome.pending()).isNull();
        assertThat(outcome.rows().stream().anyMatch(Ranked::tied)).isFalse();
    }

    @Test
    void aTiebreakMatchIsAddedThenFoughtThenOrdersThem() {
        fighter(3, 0, 0, 0);
        var b = fighter(2, 0, 0, 0);
        var c = fighter(2, 0, 0, 0);
        var matchRule = rules(1, 1, 2, Tie.MATCH, null);
        assertThat(rank(matchRule).pending()).isEqualTo(Pending.MATCH);

        results.add(new Result(b.id, c.id, null, true, false));
        assertThat(rank(matchRule).pending()).isEqualTo(Pending.MATCH_RUNNING);

        results.set(0, new Result(b.id, c.id, c.id, true, true));
        var fought = rank(matchRule);
        assertThat(fought.pending()).isNull();
        assertThat(fought.rows().get(1).tally()).isEqualTo(c);
        assertThat(medals(fought)).containsExactly(1, 2, 3);
        assertThat(fought.rows().stream().map(Ranked::decided)).containsExactly(false, true, true);
    }

    @Test
    void aDrawnTiebreakFallsToTheClub() {
        fighter(2, 0, 0, 0);
        var b = fighter(2, 0, 0, 0);
        fighter(0, 0, 0, 0);
        results.add(new Result(tallies.getFirst().id, b.id, null, true, true));
        assertThat(rank(rules(1, 1, 2, Tie.MATCH, null)).pending()).isEqualTo(Pending.DECIDE);
    }

    @Test
    void criteriaThenATiebreakMatch() {
        fighter(2, 4, 0, 0);
        fighter(2, 4, 0, 0);
        fighter(0, 0, 0, 0);
        var outcome = rank(rules(1, 1, 2, Tie.CRITERIA, Tie.MATCH, Criterion.POINTS));
        assertThat(outcome.pending()).isEqualTo(Pending.MATCH);
        assertThat(medals(outcome)).containsExactly(1, 1, 3);
    }

    @Test
    void rulesThatMakeNoSenseAreRefused() {
        assertThat(rules(0, 1, 1, Tie.SHARE, null).problem()).isNotNull();
        assertThat(rules(1, 1, 2, Tie.CRITERIA, Tie.CLUB).problem()).isNotNull();
        assertThat(rules(1, 1, 2, Tie.CRITERIA, Tie.CRITERIA, Criterion.POINTS).problem())
                .isNotNull();
        assertThat(rules(1, 1, 2, Tie.CRITERIA, Tie.CLUB, Criterion.POINTS, Criterion.POINTS)
                        .problem())
                .isNotNull();
        assertThat(PodiumRules.DEFAULT.problem()).isNull();
    }
}
