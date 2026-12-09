import 'package:brackety/features/match/data/mat_board.dart';
import 'package:brackety/features/match/data/match_view.dart';
import 'package:brackety/features/match/data/offline_op.dart';
import 'package:brackety/features/match/data/scoreboard_repository.dart';
import 'package:brackety/features/match/data/scoring.dart';
import 'package:brackety/features/offline/data/local_match.dart';
import 'package:brackety/features/scoreboard/state/bell.dart';
import 'package:brackety/features/scoreboard/ui/scoreboard_screen.dart';
import 'package:brackety/l10n/gen/app_localizations.dart';
import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/match_fakes.dart';
import '../../support/offline_fakes.dart';

/// The Trofeo de Navidad's tests on the scoreboard: which action scored, locks, the position
/// reset, the mat manager's decision and a test with no clock (docs/competicion-2026-12-20.md).
void main() {
  const sizes = {
    'phone': Size(360, 800),
    'tablet': Size(800, 1280),
    'desktop': Size(1440, 900),
  };

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  void setSize(WidgetTester tester, Size size, {double scale = 1}) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  }

  Future<FakeScoreboardRepository> open(
    WidgetTester tester,
    MatchView view, {
    ThemeMode mode = ThemeMode.light,
  }) async {
    final repository = FakeScoreboardRepository(view);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...quietQueueOverrides(),
          scoreboardRepositoryProvider.overrideWithValue(repository),
          bellProvider.overrideWithValue(FakeBell()),
        ],
        child: MaterialApp(
          builder: (_, child) => ToastHost(child: child!),
          theme: lightTheme(),
          darkTheme: darkTheme(),
          themeMode: mode,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...coreLocalizationsDelegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: const ScoreboardScreen(matchId: 'm1'),
        ),
      ),
    );
    await settle(tester);
    return repository;
  }

  Scoring scoring(List<ScoringAction> actions, {List<Tiebreak>? tiebreaks}) =>
      Scoring(
        actions: actions,
        warningPoints: [0],
        warningsToDisqualify: 0,
        superiorityGap: 0,
        pointsAfterTime: true,
        disqualificationScores: false,
        oneHandWarnings: false,
        finishes: const [],
        tiebreaks: tiebreaks ?? const [],
      );

  // Lucha pie: three actions worth +1.
  final standing = scoring(const [
    ScoringAction(value: 1, label: 'Sacar del cuadrado'),
    ScoringAction(value: 1, label: 'Llegar a la espalda'),
    ScoringAction(value: 1, label: 'Derribar'),
  ]);

  // Grappling's lock, and a finish that needs another action first.
  final locking = scoring(const [
    ScoringAction(value: 2, label: 'Derribo'),
    ScoringAction(
      value: 3,
      label: 'Montada lateral',
      repeat: Repeat.until,
      unlockedBy: ['Montada o espalda'],
    ),
    ScoringAction(value: 4, label: 'Montada o espalda'),
    ScoringAction(value: 5, label: 'Juji gatame', requires: ['Derribo']),
  ]);

  OfflineOp op(
    int i,
    MatchAction action, {
    Side? side,
    int points = 1,
    String? reason,
    DateTime? at,
  }) => OfflineOp(
    opId: 'op$i',
    matchId: 'm1',
    action: action,
    side: side,
    points: points,
    reason: reason,
    at: at ?? DateTime(2027, 3, 10, 10, 0, i),
    knownEvents: i,
  );

  for (final MapEntry(key: device, value: size) in sizes.entries) {
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      testWidgets(
        'the mat manager says which +1 it was on $device, ${mode.name}',
        (tester) async {
          setSize(tester, size);
          final repository = await open(
            tester,
            matchView(
              status: MatchStatus.inProgress,
              scoring: standing,
              test: 'Defensa y contraataque de pie',
            ),
            mode: mode,
          );

          // The whole name, shrunk on a phone rather than cut.
          expect(find.text('Defensa y contraataque de pie'), findsOneWidget);
          expect(
            tester
                .renderObject<RenderParagraph>(
                  find.text('Defensa y contraataque de pie'),
                )
                .didExceedMaxLines,
            isFalse,
          );
          // What +1 can be, in its tooltip; the chooser asks which (Raul, 2026-12-08).
          expect(
            find.byTooltip(
              'Sacar del cuadrado, Llegar a la espalda or Derribar',
            ),
            findsNWidgets(2),
          );
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

          await tester.tap(find.text('+1').first);
          await settle(tester);
          expect(
            find.text('+1 for Ana Prueba: what did they do?'),
            findsOneWidget,
          );
          await expectLater(tester, meetsGuideline(textContrastGuideline));
          await tester.tap(find.text('Derribar'));
          await settle(tester);

          expect(repository.sent.last, (
            MatchAction.point,
            Side.red,
            'Derribar',
          ));
          // Undo, now on, reads in both themes (the action colour once hid its text).
          await expectLater(tester, meetsGuideline(textContrastGuideline));
          expect(tester.takeException(), isNull);
          await tester.pumpWidget(const SizedBox());
        },
      );
    }

    testWidgets(
      'a locked action shows why, and the reset frees it on $device',
      (tester) async {
        setSize(tester, size, scale: 2);
        final view = LocalMatch.project(
          matchView(status: MatchStatus.pending, scoring: locking),
          [
            op(0, MatchAction.start),
            op(
              1,
              MatchAction.point,
              side: Side.red,
              points: 3,
              reason: 'Montada lateral',
            ),
          ],
          DateTime(2027, 3, 10, 10, 0, 5),
        ).view;
        final repository = await open(tester, view);

        const locked =
            '+3 Montada lateral locked: Until Montada o espalda or a reset';
        expect(find.bySemanticsLabel(locked), findsOneWidget);
        // Juji gatame waits for a Derribo, in both corners.
        expect(
          find.bySemanticsLabel('+5 Juji gatame locked: Missing: Derribo'),
          findsNWidgets(2),
        );
        // The reason is in sight too, under the buttons.
        expect(
          find.textContaining('+5 Juji gatame: Missing: Derribo'),
          findsNWidgets(2),
        );
        expect(tester.takeException(), isNull);

        await tester.tap(find.bySemanticsLabel('Reset position'));
        await settle(tester);

        expect(repository.sent.last, (MatchAction.positionReset, null, null));
        expect(find.bySemanticsLabel(locked), findsNothing);
        await tester.pumpWidget(const SizedBox());
      },
    );

    testWidgets('a tie the mat manager settles on $device', (tester) async {
      setSize(tester, size);
      final start = DateTime(2027, 3, 10, 9, 57);
      final view = LocalMatch.project(
        matchView(
          status: MatchStatus.pending,
          scoring: scoring(
            const [ScoringAction(value: 1, label: 'Punto')],
            tiebreaks: const [Tiebreak.matManager],
          ),
        ),
        [
          op(0, MatchAction.start, at: start),
          op(1, MatchAction.point, side: Side.red, at: start),
          op(2, MatchAction.point, side: Side.blue, at: start),
        ],
        DateTime(2027, 3, 10, 10, 0, 30),
      ).view;
      final repository = await open(tester, view);

      expect(find.text("by the mat manager's decision"), findsNWidgets(2));
      expect(find.text('Tie: the mat manager decides'), findsOneWidget);
      expect(find.text('+1'), findsNothing);
      await tester.tap(
        find.bySemanticsLabel("Blue wins by the mat manager's decision"),
      );
      await settle(tester);
      await tester.tap(find.text('Give the win'));
      await settle(tester);

      expect(repository.sent.last, (
        MatchAction.matManagerDecision,
        Side.blue,
        null,
      ));
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('a test with no clock ends by points on $device', (
      tester,
    ) async {
      setSize(tester, size);
      final repository = await open(
        tester,
        matchView(
          scoring: scoring(const [ScoringAction(value: 1, label: 'Captura')]),
          length: Duration.zero,
          remaining: Duration.zero,
          pointsLimit: 1,
          test: 'El duelo',
        ),
      );

      expect(find.bySemanticsLabel('No clock'), findsOneWidget);
      expect(find.text('First to 1 wins'), findsOneWidget);
      await tester.tap(find.text('Start'));
      await settle(tester);
      // Running with nothing on the clock is not over: the mat manager still scores.
      expect(find.text('Stop'), findsOneWidget);
      expect(find.bySemanticsLabel('No clock'), findsOneWidget);
      expect(find.textContaining('+1s'), findsNothing);

      await tester.tap(find.text('+1').first);
      await settle(tester);
      expect(repository.sent.last, (MatchAction.point, Side.red, null));
      expect(find.text('Finish'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  }
}
