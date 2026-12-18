import 'package:brackety/features/match/data/mat_board.dart';
import 'package:brackety/features/match/data/match_view.dart';
import 'package:brackety/features/match/data/offline_op.dart';
import 'package:brackety/features/match/data/scoreboard_repository.dart';
import 'package:brackety/features/match/data/scoring.dart';
import 'package:brackety/features/offline/data/local_match.dart';
import 'package:brackety/features/scoreboard/state/bell.dart';
import 'package:brackety/features/scoreboard/ui/clock_bar.dart';
import 'package:brackety/features/scoreboard/ui/scoreboard_screen.dart';
import 'package:brackety/features/scoreboard/ui/scoreboard_text.dart';
import 'package:brackety/features/scoreboard/ui/test_change_notice.dart';
import 'package:brackety/l10n/gen/app_localizations.dart';
import 'package:brackety/l10n/gen/app_localizations_es.dart';
import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../support/match_fakes.dart';
import '../../support/offline_fakes.dart';

/// What Raul's mobile design adds around the buttons (2026-11-30): the band, the rest before
/// the start, the strip's "…", "Corregir" on a tie and "Siguiente combate".
void main() {
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<FakeScoreboardRepository> open(
    WidgetTester tester,
    MatchView view, {
    Size size = const Size(360, 800),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final repository = FakeScoreboardRepository(view);
    final router = GoRouter(
      initialLocation: '/matches/m1',
      routes: [
        GoRoute(
          path: '/matches/:id',
          builder: (_, _) => const ScoreboardScreen(matchId: 'm1'),
        ),
        GoRoute(path: '/mats/:id', builder: (_, _) => const Text('board')),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...quietQueueOverrides(),
          scoreboardRepositoryProvider.overrideWithValue(repository),
          bellProvider.overrideWithValue(FakeBell()),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          builder: (_, child) => ToastHost(child: child!),
          theme: lightTheme(),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...coreLocalizationsDelegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await settle(tester);
    return repository;
  }

  MatchView withDetails(MatchView v) => MatchView(
    id: v.id,
    eventId: v.eventId,
    matId: v.matId,
    matNumber: v.matNumber,
    groupNumber: v.groupNumber,
    status: v.status,
    length: v.length,
    pointsLimit: v.pointsLimit,
    remaining: v.remaining,
    running: v.running,
    red: Corner(
      participantId: 'r',
      name: 'Lucía García',
      ghost: false,
      oneHandRule: false,
      points: 0,
      warnings: 0,
      oneHandWarnings: 0,
      disqualified: false,
      club: 'C.D. Ejemplo',
      lastMatchEnd: DateTime.now().subtract(const Duration(minutes: 3)),
      readyAt: DateTime.now().subtract(const Duration(minutes: 2)),
    ),
    blue: Corner(
      participantId: 'b',
      name: 'Hugo Martín',
      ghost: false,
      oneHandRule: false,
      points: 0,
      warnings: 0,
      oneHandWarnings: 0,
      disqualified: false,
      readyAt: DateTime.now().add(const Duration(hours: 1)),
    ),
    timeline: v.timeline,
    scoring: v.scoring,
    test: 'Lucha pie',
    progress: const MatchProgress(test: 3, tests: 3, match: 4, matches: 6),
  );

  testWidgets('the band says the test and the match, each corner its club and '
      'rest', (tester) async {
    await open(tester, withDetails(matchView()));

    // A phone: one short line, so it is not cut (Raul, 2026-12-08).
    expect(find.text('Mat 1 · Group 3 · Match 4/6'), findsOneWidget);
    expect(find.textContaining('test 3 of 3'), findsOneWidget);
    expect(find.text('Red · C.D. Ejemplo'), findsOneWidget);
    expect(find.text('Blue'), findsOneWidget);
    expect(find.textContaining('Ready'), findsNothing);
    expect(find.textContaining('Resting until'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await expectLater(tester, meetsGuideline(textContrastGuideline));
  });

  testWidgets(
    'the stopped clock is tapped to adjust it; "…" holds the cancel',
    (tester) async {
      // Started and stopped: the clock can be adjusted.
      final stopped = LocalMatch.project(
        matchView(status: MatchStatus.inProgress),
        [
          OfflineOp(
            opId: 'stop',
            matchId: 'm1',
            action: MatchAction.stop,
            at: DateTime(2027, 3, 10, 10, 0, 20),
            knownEvents: 1,
          ),
        ],
        DateTime(2027, 3, 10, 10, 0, 30),
      ).view;
      final repository = await open(tester, stopped);

      expect(find.text('Clock stopped · tap to adjust'), findsOneWidget);
      await tester.tap(
        find.bySemanticsLabel(RegExp(r'^Adjust the clock, now')),
      );
      await settle(tester);
      // The steps add up on the sheet: nothing is sent until Done.
      await tester.tap(find.widgetWithText(OutlinedButton, '−10 s'));
      await tester.tap(find.widgetWithText(OutlinedButton, '−1 s'));
      await settle(tester);
      expect(
        repository.sent.where((s) => s.$1 == MatchAction.clockAdjust),
        isEmpty,
      );
      await tester.tap(find.textContaining('Done · '));
      await settle(tester);

      expect(repository.sent.last.$1, MatchAction.clockAdjust);
      expect(repository.sentDeltas.last, const Duration(seconds: -11));

      // Cancelar on the sheet leaves the clock alone.
      final sent = repository.sent.length;
      await tester.tap(
        find.bySemanticsLabel(RegExp(r'^Adjust the clock, now')),
      );
      await settle(tester);
      await tester.tap(find.widgetWithText(OutlinedButton, '+1 s'));
      await tester.tap(find.text('Cancel'));
      await settle(tester);
      expect(repository.sent.length, sent);

      // Adding time stops at the match's length.
      await tester.tap(
        find.bySemanticsLabel(RegExp(r'^Adjust the clock, now')),
      );
      await settle(tester);
      for (final step in ['+10 s', '+1 s']) {
        final button = find.widgetWithText(OutlinedButton, step);
        for (var i = 0; i < 20; i++) {
          if (tester.widget<OutlinedButton>(button).onPressed == null) break;
          await tester.tap(button);
          await tester.pump();
        }
      }
      expect(
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.text(clockLabel(stopped.length)),
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('Cancel'));
      await settle(tester);

      // The cancel, away from the foot: in the band's "…".
      await tester.tap(find.byTooltip('More: cancel the match'));
      await settle(tester);
      expect(find.text('Cancel match'), findsOneWidget);
    },
  );

  testWidgets('on a tie for the mat manager, Corregir brings the points back', (
    tester,
  ) async {
    final start = DateTime(2027, 3, 10, 9, 57);
    OfflineOp op(int i, MatchAction a, {Side? side}) => OfflineOp(
      opId: 'op$i',
      matchId: 'm1',
      action: a,
      side: side,
      at: start,
      knownEvents: i,
    );
    final view = LocalMatch.project(
      matchView(
        scoring: const Scoring(
          actions: [ScoringAction(value: 1, label: 'Punto')],
          warningPoints: [0],
          warningsToDisqualify: 0,
          superiorityGap: 0,
          pointsAfterTime: true,
          disqualificationScores: false,
          oneHandWarnings: false,
          finishes: [],
          tiebreaks: [Tiebreak.matManager],
        ),
      ),
      [
        op(0, MatchAction.start),
        op(1, MatchAction.point, side: Side.red),
        op(2, MatchAction.point, side: Side.blue),
      ],
      DateTime(2027, 3, 10, 10, 0, 30),
    ).view;
    final repository = await open(tester, view);

    expect(find.text('A point missing from the end?'), findsOneWidget);
    expect(find.text('+1'), findsNothing);
    await tester.tap(find.widgetWithText(OutlinedButton, 'Correct'));
    await settle(tester);
    await tester.tap(find.text('+1').first);
    await settle(tester);

    expect(repository.sent.last, (MatchAction.point, Side.red, null));
  });

  testWidgets('finished, the next match is back on the mat', (tester) async {
    await open(
      tester,
      matchView(status: MatchStatus.finished, red: corner('Ana', points: 3)),
    );

    expect(find.text('Ana wins on points, 3 to 0'), findsOneWidget);
    expect(find.text('Correct'), findsOneWidget);
    await tester.tap(find.text('Next match'));
    await settle(tester);

    expect(find.text('board'), findsOneWidget);
  });

  for (final (device, size) in [
    ('phone', const Size(360, 800)),
    ('tablet', const Size(800, 1280)),
    ('desktop', const Size(1440, 900)),
  ]) {
    testWidgets('a new test covers the board until Start on $device', (
      tester,
    ) async {
      final repository = await open(
        tester,
        matchView(
          test: 'El duelo (kombo)',
          length: Duration.zero,
          pointsLimit: 1,
          progress: const MatchProgress(
            test: 2,
            tests: 3,
            match: 1,
            matches: 6,
          ),
        ),
        size: size,
      );

      expect(find.text('The test changes'), findsOneWidget);
      expect(find.text('Test 2 of 3 · Group 3'), findsOneWidget);
      expect(find.text('No clock'), findsOneWidget);
      expect(find.text('First to reach 1'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await expectLater(tester, meetsGuideline(textContrastGuideline));

      await tester.tap(find.text('Start El duelo (kombo)'));
      await settle(tester);
      expect(find.text('The test changes'), findsNothing);
      expect(repository.sent, isEmpty);
    });
  }

  test('one notice per group and test, whatever plays in between', () {
    MatchView next({int group = 3, int test = 2, int match = 1}) => MatchView(
      id: 'x',
      eventId: 'e',
      groupNumber: group,
      status: MatchStatus.pending,
      length: const Duration(minutes: 1),
      pointsLimit: 3,
      remaining: const Duration(minutes: 1),
      running: false,
      red: corner('r'),
      blue: corner('b'),
      timeline: const [],
      test: 'T$test',
      progress: MatchProgress(test: test, tests: 3, match: match, matches: 6),
    );
    final container = ProviderContainer();
    addTearDown(container.dispose);
    bool shows(MatchView v) {
      final key = newTestKey(v);
      return key != null &&
          !container.read(announcedTestsProvider).contains(key);
    }

    expect(newTestKey(next(test: 1)), isNull);
    expect(newTestKey(next(match: 2)), isNull);
    expect(shows(next()), isTrue);
    container.read(announcedTestsProvider.notifier).add(newTestKey(next())!);
    // Another category's group alternates on the mat: its own test change still shows once.
    expect(shows(next(group: 5, test: 3)), isTrue);
    container
        .read(announcedTestsProvider.notifier)
        .add(newTestKey(next(group: 5, test: 3))!);
    expect(shows(next()), isFalse);
    expect(shows(next(group: 5, test: 3)), isFalse);
    expect(shows(next(test: 3)), isTrue);
  });

  test('the notes read as in the design', () {
    final l10n = AppLocalizationsEs();
    expect(orList(l10n, ['a', 'b', 'c']), 'a, b o c');
    expect(orList(l10n, ['a']), 'a');
    final now = DateTime(2027, 3, 10, 11);
    final rested = corner('x');
    expect(restNote(l10n, rested, now), isNull);
    final resting = Corner(
      participantId: 'x',
      name: 'x',
      ghost: false,
      oneHandRule: false,
      points: 0,
      warnings: 0,
      oneHandWarnings: 0,
      disqualified: false,
      lastMatchEnd: now.subtract(const Duration(seconds: 20)),
      readyAt: now.add(const Duration(seconds: 10)),
    );
    expect(restNote(l10n, resting, now), startsWith('Descansando hasta las'));
  });
}
