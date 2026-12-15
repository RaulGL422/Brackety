import 'package:brackety/features/events/data/podium_rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  PodiumRules rules(int firsts, int seconds, int thirds) => PodiumRules(
    firsts: firsts,
    seconds: seconds,
    thirds: thirds,
    tie: TieRule.share,
  );

  // Raul's 20-12 event: 1 first, 1 second and 2 thirds.
  test('the standard podium gives gold, silver and two bronzes', () {
    final podium = PodiumRules.standard;
    expect([for (var i = 0; i < 5; i++) podium.medal(i)], [1, 2, 3, 3, 0]);
  });

  test('any count of each medal follows the group order', () {
    expect(
      [for (var i = 0; i < 6; i++) rules(2, 0, 3).medal(i)],
      [1, 1, 3, 3, 3, 0],
    );
    expect(rules(0, 0, 0).medal(0), 0);
    expect(rules(1, 0, 0).medals, 1);
  });

  test(
    'criteria without any are sent with the standard ones and the club last',
    () {
      final sent = const PodiumRules(
        firsts: 1,
        seconds: 1,
        thirds: 2,
        tie: TieRule.criteria,
      ).sendable;
      expect(sent.criteria, PodiumRules.standard.criteria);
      expect(sent.fallback, TieRule.club);
      expect(sent.last, TieRule.club);
      expect(rules(1, 1, 1).sendable, rules(1, 1, 1));
      expect(rules(1, 1, 1).last, TieRule.share);
    },
  );

  test('the rules travel to the server and back unchanged', () {
    const podium = PodiumRules(
      firsts: 1,
      seconds: 2,
      thirds: 0,
      tie: TieRule.criteria,
      criteria: [TieCriterion.headToHead, TieCriterion.pointDiff],
      fallback: TieRule.match,
    );
    expect(PodiumRules.fromJson(podium.toJson()), podium);
    expect(podium.toJson()['criteria'], ['HEAD_TO_HEAD', 'POINT_DIFF']);
    expect(PodiumRules.maybeFromJson(null), isNull);
  });
}
