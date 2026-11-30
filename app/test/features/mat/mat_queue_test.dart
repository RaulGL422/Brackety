import 'package:brackety/features/mat/ui/mat_board_screen.dart';
import 'package:brackety/features/match/data/mat_board.dart';
import 'package:brackety/features/offline/state/board_providers.dart';
import 'package:brackety/l10n/gen/app_localizations.dart';
import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fakes.dart';
import '../../support/offline_fakes.dart';

/// «Combates» of the referee's event (TN-4, option B): the match to play on top, then the queue
/// in order with each match's test, or the played ones latest first.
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
  }) => BoardMatch(
    id: id,
    groupId: 'g1',
    groupNumber: 1,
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
  );

  MatBoard board(List<BoardMatch> matches, {String? recommended}) => MatBoard(
    eventId: 'e1',
    matNumber: 1,
    groups: [
      BoardGroup(
        id: 'g1',
        number: 1,
        categoryName: '4-7 años',
        members: [ana, bea, carla, dora],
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
          home: const MatBoardScreen(matId: 'mat1', part: MatBoardPart.matches),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  final withTests = board([
    match('m1', ana, bea, test: 'Suelo', testNumber: 1),
    match('m2', carla, dora, test: 'Suelo', testNumber: 1),
    match(
      'm3',
      ana,
      carla,
      test: 'Lucha pie',
      testNumber: 2,
      wait: WaitReason.laterTest,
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
  ], recommended: 'm1');

  for (final MapEntry(key: device, value: size) in sizes.entries) {
    testWidgets('the recommended match leads the queue, each with its test, '
        'on $device', (tester) async {
      await open(tester, withTests, size: size);

      expect(find.text('To play · 3'), findsOneWidget);
      expect(find.text('Played · 1'), findsOneWidget);
      expect(find.text('Recommended match'), findsOneWidget);
      expect(find.text('Suelo · test 1 of 2'), findsOneWidget);
      expect(find.text('Start this match'), findsOneWidget);
      expect(find.text('Then, in this order'), findsOneWidget);
      // The queue: in order, the test in each row and a line where it changes.
      expect(find.text('Suelo · 1/2'), findsOneWidget);
      expect(find.text('When Suelo is over'), findsOneWidget);
      expect(find.text('Lucha pie · 2/2'), findsOneWidget);
      expect(
        find.textContaining('Group 1 · Ready', findRichText: true),
        findsOneWidget,
      );
      expect(
        find.textContaining('Group 1 · Later', findRichText: true),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
    });
  }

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

  testWidgets('when none can start, every one says why', (tester) async {
    await open(
      tester,
      board([
        match('m1', ana, bea, available: false, wait: WaitReason.busy),
        match('m2', carla, dora, available: false, wait: WaitReason.review),
      ]),
    );

    expect(find.text('No match can start right now.'), findsOneWidget);
    expect(find.text('Waiting'), findsOneWidget);
    expect(
      find.textContaining("Under the club's review", findRichText: true),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.lock_outline), findsNWidgets(2));
    // No test anywhere: an event on its own rules has no tags.
    expect(find.textContaining('/2'), findsNothing);
  });

  testWidgets('the played ones show their score, the latest first', (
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
        ),
        match(
          'm2',
          carla,
          dora,
          status: MatchStatus.finished,
          finishedAt: DateTime(2026, 12, 20, 11),
          blueScore: 2,
        ),
        match('m3', ana, carla),
      ], recommended: 'm3'),
    );

    await tester.tap(find.text('Played · 2'));
    await tester.pumpAndSettle();

    expect(find.text('Played, latest first'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('0 – 2')).dy,
      lessThan(tester.getTopLeft(find.text('1 – 0')).dy),
    );
  });

  testWidgets('all played: says so and leads to the played ones', (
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
        ),
      ]),
    );

    expect(find.text('Nothing to play'), findsOneWidget);
    await tester.tap(find.text('See the 1 played'));
    await tester.pumpAndSettle();
    expect(find.text('1 – 0'), findsOneWidget);
  });
}
