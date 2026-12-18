import 'package:brackety/features/mat/ui/mat_board_screen.dart';
import 'package:brackety/features/match/data/mat_board.dart';
import 'package:brackety/features/offline/state/board_providers.dart';
import 'package:brackety/l10n/gen/app_localizations.dart';
import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fakes.dart';

void main() {
  const sizes = {
    'phone': Size(360, 800),
    'tablet': Size(800, 1280),
    'desktop': Size(1440, 900),
  };
  const mateo = Fighter(
    participantId: 'p1',
    name: 'Mateo Ruiz García',
    ghost: false,
  );
  const lucia = Fighter(
    participantId: 'p2',
    name: 'Lucía Gómez Ruiz',
    ghost: false,
  );

  BoardMatch match(String id, MatchStatus status, {int red = 0}) => BoardMatch(
    id: id,
    groupId: 'g1',
    groupNumber: 1,
    red: mateo,
    blue: lucia,
    status: status,
    redScore: red,
    blueScore: 1,
    available: true,
    finishedAt: status == MatchStatus.finished
        ? DateTime(2026, 12, 20, 11, 42)
        : null,
  );

  MatBoard board(List<BoardMatch> matches, {bool teamPool = false}) => MatBoard(
    matNumber: 1,
    teamPool: teamPool,
    groups: [
      const BoardGroup(
        id: 'g1',
        number: 1,
        categoryName: '4-7 años',
        members: [mateo, lucia],
      ),
    ],
    matches: matches,
    recommendedMatchId: 'm2',
  );

  Future<void> open(
    WidgetTester tester,
    MatBoard shown, {
    Size size = const Size(360, 800),
    bool dark = false,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          clubEventsOverride,
          matBoardProvider.overrideWith((ref, matId) async => shown),
        ],
        child: MaterialApp(
          theme: dark ? darkTheme() : lightTheme(),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...coreLocalizationsDelegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: const MatBoardScreen(matId: 'mat1', readOnly: true),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  for (final MapEntry(key: device, value: size) in sizes.entries) {
    testWidgets('with no match on, the club waits for one on $device', (
      tester,
    ) async {
      await open(
        tester,
        board([
          match('m1', MatchStatus.finished),
          match('m2', MatchStatus.pending),
        ]),
        size: size,
        dark: device == 'desktop',
      );

      // Nothing put forward: the club starts no match (Raul, 2026-12-10).
      expect(find.text('Waiting for a match'), findsOneWidget);
      expect(find.text('Last one finished at 11:42'), findsOneWidget);
      expect(find.text('Recommended match'), findsNothing);
      expect(find.text('1 of 2 fought'), findsOneWidget);
      // Both lists folded.
      expect(find.text('To be fought'), findsOneWidget);
      expect(find.text('Fought'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
    });
  }

  testWidgets('once the match starts the block shows it live', (tester) async {
    await open(tester, board([match('m2', MatchStatus.inProgress, red: 2)]));

    expect(find.text('Live'), findsOneWidget);
    // Each side's points go with its name, also for a screen reader.
    expect(
      find.bySemanticsLabel(RegExp(r'Red: Mateo Ruiz García\. 2\b')),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel(RegExp(r'Blue: Lucía Gómez Ruiz\. 1\b')),
      findsOneWidget,
    );
    expect(find.text('Watch full screen'), findsOneWidget);
    expect(find.text('Waiting for a match'), findsNothing);
  });

  testWidgets('with everything fought the mat says it is finished', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await open(tester, board([match('m1', MatchStatus.finished)]));

    expect(find.text('Mat 1 finished'), findsOneWidget);
    expect(find.text('The last one finished at 11:42.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a mat on the team pool is never finished: it waits', (
    tester,
  ) async {
    await open(
      tester,
      board([match('m1', MatchStatus.finished)], teamPool: true),
    );

    expect(find.text('Waiting for a match'), findsOneWidget);
    expect(find.text('Mat 1 finished'), findsNothing);
  });
}
