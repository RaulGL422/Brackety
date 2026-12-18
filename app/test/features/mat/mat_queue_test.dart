import 'package:brackety/features/mat/state/mat_tests.dart';
import 'package:brackety/features/mat/ui/mat_board_screen.dart';
import 'package:brackety/features/match/data/mat_board.dart';
import 'package:brackety/features/match/data/match_view.dart';
import 'package:brackety/features/match/ui/winner_tag.dart';
import 'package:brackety/features/offline/state/board_providers.dart';
import 'package:brackety/l10n/gen/app_localizations.dart';
import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fakes.dart';
import '../../support/offline_fakes.dart';

/// «Combates» of the mat manager's event (Raul, 2026-12-07): the match to play on top, then the queue
/// under a heading per test, a tag on what holds a match, and the played ones folded at the end.
void main() {
  const sizes = {
    'phone': Size(360, 800),
    'tablet': Size(800, 1280),
    'desktop': Size(1440, 900),
  };

  Fighter fighter(String name) =>
      Fighter(participantId: name, name: name, ghost: false);
  final ana = fighter('Ana');
  final bea = fighter('Bea');
  final carla = fighter('Carla');
  final dora = fighter('Dora');

  BoardMatch match(
    String id,
    Fighter red,
    Fighter blue, {
    MatchStatus status = MatchStatus.pending,
    String? test,
    int? testNumber,
    bool available = true,
    WaitReason? wait,
    DateTime? finishedAt,
    int redScore = 0,
    int blueScore = 0,
    int group = 1,
    DateTime? plannedAt,
    bool inReview = false,
    Side? winner,
  }) => BoardMatch(
    id: id,
    groupId: 'g$group',
    groupNumber: group,
    red: red,
    blue: blue,
    status: status,
    redScore: redScore,
    blueScore: blueScore,
    available: available,
    waitReason: wait,
    test: test,
    testNumber: testNumber,
    tests: test == null ? null : 2,
    finishedAt: finishedAt,
    plannedAt: plannedAt,
    inReview: inReview,
    winner: winner,
  );

  MatBoard board(
    List<BoardMatch> matches, {
    String? recommended,
    bool twoGroups = false,
  }) => MatBoard(
    eventId: 'e1',
    matNumber: 1,
    groups: [
      BoardGroup(
        id: 'g1',
        number: 1,
        categoryName: '4-7 años',
        members: [ana, bea, carla, dora],
      ),
      if (twoGroups)
        BoardGroup(
          id: 'g2',
          number: 2,
          categoryName: '4-7 años',
          members: [ana, bea],
        ),
    ],
    matches: matches,
    recommendedMatchId: recommended,
  );

  Future<void> open(WidgetTester tester, MatBoard b, {Size? size}) async {
    tester.view.physicalSize = size ?? sizes['phone']!;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          clubEventsOverride,
          ...quietQueueOverrides(),
          cachedBoardProvider.overrideWith((ref, matId) async => b),
        ],
        child: MaterialApp(
          theme: lightTheme(),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...coreLocalizationsDelegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: const MatBoardScreen(matId: 'mat1'),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  final withTests = board(
    [
      match('m1', ana, bea, test: 'Suelo', testNumber: 1),
      match('m2', carla, dora, test: 'Suelo', testNumber: 1, group: 2),
      match(
        'm3',
        ana,
        carla,
        test: 'Lucha pie',
        testNumber: 2,
        wait: WaitReason.laterTest,
        available: false,
        plannedAt: DateTime(2026, 12, 20, 11, 40),
      ),
      match(
        'm0',
        bea,
        dora,
        status: MatchStatus.finished,
        test: 'Suelo',
        testNumber: 1,
        finishedAt: DateTime(2026, 12, 20, 10),
        redScore: 1,
      ),
    ],
    recommended: 'm1',
    twoGroups: true,
  );

  for (final MapEntry(key: device, value: size) in sizes.entries) {
    testWidgets('the recommended match leads, then the queue under a heading '
        'per test, on $device', (tester) async {
      await open(tester, withTests, size: size);

      expect(find.text('Recommended match'), findsOneWidget);
      expect(find.text('Start this match'), findsOneWidget);
      expect(find.text('To be fought'), findsOneWidget);
      expect(find.text('Suelo'), findsWidgets);
      expect(find.text('Test 1 of 2'), findsWidgets);
      // A later test says what it waits for and when it should start; its rows have no tag.
      expect(find.text('Lucha pie'), findsOneWidget);
      expect(find.text('When Suelo is over'), findsOneWidget);
      expect(find.text('Around 11:40'), findsOneWidget);
      expect(find.text('Waiting'), findsNothing);
      // The group in words, never «Le quedan…».
      expect(find.text('Group 2'), findsWidgets);
      expect(tester.takeException(), isNull);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
    });
  }

  // Two categories on one mat, each at its own test (Raul, 2026-12-18): group 1 of 4-7 años has
  // played Suelo and opens Lucha pie; group 3 of 8-10 años still plays Pie.
  MatBoard mixed() => MatBoard(
    eventId: 'e1',
    matNumber: 1,
    groups: [
      BoardGroup(
        id: 'g1',
        number: 1,
        categoryName: '4-7 años',
        members: [ana, bea],
      ),
      BoardGroup(
        id: 'g3',
        number: 3,
        categoryName: '8-10 años',
        members: [carla, dora],
      ),
    ],
    matches: [
      match(
        'p1',
        ana,
        bea,
        status: MatchStatus.finished,
        test: 'Suelo',
        testNumber: 1,
        finishedAt: DateTime(2026, 12, 20, 10),
        redScore: 1,
      ),
      match('q1', carla, dora, test: 'Pie', testNumber: 1, group: 3),
      match('q2', ana, bea, test: 'Lucha pie', testNumber: 2),
      match('q3', dora, carla, test: 'Pie', testNumber: 1, group: 3),
      match('q4', bea, ana, test: 'Lucha pie', testNumber: 2),
    ],
    recommendedMatchId: 'q1',
  );

  test('each category keeps its own test; a group opening a test is told', () {
    final tests = matTests(mixed());
    expect(tests.map((t) => (t.category, t.current)), [
      ('4-7 años', 2),
      ('8-10 años', 1),
    ]);
    expect(tests.first.names, {1: 'Suelo', 2: 'Lucha pie'});
    // Only the first match of group 1 in Lucha pie: not its second, not a first test.
    expect(newTestMatchIds(mixed()), {'q2'});
  });

  for (final MapEntry(key: device, value: size) in sizes.entries) {
    testWidgets('with two categories the queue keeps the playing order and '
        'each row says its test, on $device', (tester) async {
      await open(tester, mixed(), size: size);

      expect(find.text('Played now'), findsOneWidget);
      expect(find.text('4-7 años · Test 2 of 2'), findsOneWidget);
      expect(find.text('8-10 años · Test 1 of 2'), findsOneWidget);
      expect(find.text('4-7 años · Lucha pie · Test 2 of 2'), findsNWidgets(2));
      expect(find.text('New test for group 1'), findsOneWidget);
      // No heading per test: with two categories they would alternate.
      expect(find.text('When Pie is over'), findsNothing);
      expect(tester.takeException(), isNull);
      await expectLater(tester, meetsGuideline(textContrastGuideline));
    });
  }

  testWidgets('when the mat moves on to the next test it says so until '
      'Got it', (tester) async {
    var current = board([
      match('m1', ana, bea, test: 'Suelo', testNumber: 1),
      match('m2', ana, bea, test: 'Lucha pie', testNumber: 2),
    ], recommended: 'm1');
    tester.view.physicalSize = sizes['phone']!;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final container = ProviderContainer(
      overrides: [
        clubEventsOverride,
        ...quietQueueOverrides(),
        cachedBoardProvider.overrideWith((ref, matId) async => current),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: lightTheme(),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...coreLocalizationsDelegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: const MatBoardScreen(matId: 'mat1'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Now: Suelo'), findsOneWidget);
    expect(find.textContaining('The test has changed.'), findsNothing);

    current = board([
      match(
        'm1',
        ana,
        bea,
        status: MatchStatus.finished,
        test: 'Suelo',
        testNumber: 1,
        finishedAt: DateTime(2026, 12, 20, 10),
      ),
      match('m2', ana, bea, test: 'Lucha pie', testNumber: 2),
    ], recommended: 'm2');
    container.invalidate(cachedBoardProvider('mat1'));
    await tester.pumpAndSettle();

    expect(find.text('Now: Lucha pie'), findsOneWidget);
    expect(find.textContaining('The test has changed.'), findsOneWidget);
    await tester.tap(find.text('Got it'));
    await tester.pumpAndSettle();
    expect(find.textContaining('The test has changed.'), findsNothing);
  });

  testWidgets('a long press on a row shows when it is planned', (tester) async {
    await open(
      tester,
      board([
        match('m1', ana, bea),
        match('m2', carla, dora, plannedAt: DateTime(2026, 12, 20, 10, 30)),
      ], recommended: 'm1'),
    );

    expect(find.text('Expected around 10:30'), findsNothing);
    await tester.longPress(find.text('Carla'));
    await tester.pumpAndSettle();
    expect(find.text('Expected around 10:30'), findsOneWidget);
  });

  testWidgets('with one in progress, it leads and nothing is put forward', (
    tester,
  ) async {
    await open(
      tester,
      board([
        match('m1', ana, bea, status: MatchStatus.inProgress),
        match('m2', carla, dora),
      ], recommended: 'm2'),
    );

    expect(find.text('Back to the scoreboard'), findsOneWidget);
    expect(find.text('Recommended match'), findsNothing);
    expect(
      find.text('A match is in progress: the next one can start when it ends.'),
      findsOneWidget,
    );
  });

  testWidgets('what holds a match is a tag that says why when tapped', (
    tester,
  ) async {
    await open(
      tester,
      board([
        match('m1', ana, bea, available: false, wait: WaitReason.busy),
        match(
          'm2',
          carla,
          dora,
          available: false,
          wait: WaitReason.review,
          inReview: true,
        ),
      ]),
    );

    expect(find.text('No match can start right now.'), findsOneWidget);
    expect(find.text('Waiting'), findsOneWidget);
    expect(find.text('In review'), findsOneWidget);
    expect(find.text('A fighter is in a match right now'), findsNothing);

    await tester.tap(find.text('Waiting'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('A fighter is in a match right now'), findsOneWidget);
  });

  testWidgets('the played ones are folded at the end, the latest first', (
    tester,
  ) async {
    await open(
      tester,
      board([
        match(
          'm1',
          ana,
          bea,
          status: MatchStatus.finished,
          finishedAt: DateTime(2026, 12, 20, 10),
          redScore: 1,
          winner: Side.red,
        ),
        match(
          'm2',
          carla,
          dora,
          status: MatchStatus.finished,
          finishedAt: DateTime(2026, 12, 20, 11),
          blueScore: 2,
          winner: Side.blue,
        ),
        match('m3', ana, carla),
      ], recommended: 'm3'),
    );

    expect(find.text('Wins'), findsNothing);
    await tester.tap(find.text('Fought'));
    await tester.pumpAndSettle();

    expect(find.text('Wins'), findsNWidgets(2));
    expect(
      tester.getTopLeft(find.text('Dora')).dy,
      lessThan(tester.getTopLeft(find.text('Bea')).dy),
    );
  });

  testWidgets(
    '«Wins» goes to the winner the server names, not to the most points',
    (tester) async {
      // Ana scored more but was disqualified; a 1-1 tie the mat manager gave to Dora.
      await open(
        tester,
        board([
          match(
            'm1',
            ana,
            bea,
            status: MatchStatus.finished,
            finishedAt: DateTime(2026, 12, 20, 10),
            redScore: 6,
            blueScore: 3,
            winner: Side.blue,
          ),
          match(
            'm2',
            carla,
            dora,
            status: MatchStatus.finished,
            finishedAt: DateTime(2026, 12, 20, 11),
            redScore: 1,
            blueScore: 1,
            winner: Side.blue,
          ),
        ]),
      );

      final wins = find.text('Wins');
      expect(wins, findsNWidgets(2));
      double y(Finder f) => tester.getCenter(f).dy;
      for (final (i, name) in ['Dora', 'Bea'].indexed) {
        expect(y(wins.at(i)), moreOrLessEquals(y(find.text(name)), epsilon: 2));
      }
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('all played: says so and shows the played ones', (tester) async {
    await open(
      tester,
      board([
        match(
          'm1',
          ana,
          bea,
          status: MatchStatus.finished,
          finishedAt: DateTime(2026, 12, 20, 10),
          redScore: 1,
        ),
      ]),
    );

    expect(find.text('Nothing to play'), findsOneWidget);
    expect(
      find.descendant(of: find.byType(ResultLine), matching: find.text('1')),
      findsOneWidget,
    );
    expect(find.text('Wins'), findsNothing);
  });
}
