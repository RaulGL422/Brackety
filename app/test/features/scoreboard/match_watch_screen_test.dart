import 'package:brackety/features/match/data/mat_board.dart';
import 'package:brackety/features/match/data/match_view.dart';
import 'package:brackety/features/offline/state/board_providers.dart';
import 'package:brackety/features/offline/state/offline_sync.dart';
import 'package:brackety/features/scoreboard/state/match_review.dart';
import 'package:brackety/features/scoreboard/ui/match_watch_screen.dart';
import 'package:brackety/l10n/gen/app_localizations.dart';
import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fakes.dart';
import '../../support/match_fakes.dart';

void main() {
  const sizes = {
    'phone': Size(360, 800),
    'tablet': Size(800, 1280),
    'desktop': Size(1440, 900),
  };

  // The device's clock, moved by hand: the club's clock counts from it.
  var now = DateTime(2027, 3, 10, 10);

  BoardMatch boardMatch(String id, MatchStatus status) => BoardMatch(
    id: id,
    groupId: 'g1',
    groupNumber: 1,
    red: const Fighter(
      participantId: 'p1',
      name: 'Mateo Ruiz García',
      ghost: false,
    ),
    blue: const Fighter(
      participantId: 'p2',
      name: 'Lucía Gómez Ruiz',
      ghost: false,
    ),
    status: status,
    redScore: 0,
    blueScore: 0,
    available: true,
  );

  // The mat as the club sees it: by default only this match on it.
  MatBoard mat(List<BoardMatch> matches) => MatBoard(
    matNumber: 1,
    groups: const [],
    matches: matches,
    recommendedMatchId: null,
  );

  Future<void> open(
    WidgetTester tester,
    Size size,
    MatchView view, {
    MatBoard? board,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          clubEventsOverride,
          watchedMatchProvider.overrideWith((ref, _) async => view),
          deviceClockProvider.overrideWithValue(() => now),
          matBoardProvider.overrideWith(
            (ref, _) async =>
                board ?? mat([boardMatch('m1', MatchStatus.inProgress)]),
          ),
        ],
        child: MaterialApp(
          builder: (_, child) => ToastHost(child: child!),
          theme: lightTheme(),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...coreLocalizationsDelegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: const MatchWatchScreen(matchId: 'm1'),
        ),
      ),
    );
    await tester.pump();
  }

  for (final MapEntry(key: device, value: size) in sizes.entries) {
    testWidgets('the club sees the time left run down on $device', (
      tester,
    ) async {
      await open(
        tester,
        size,
        matchView(
          status: MatchStatus.inProgress,
          running: true,
          remaining: const Duration(minutes: 2, seconds: 41),
        ),
      );

      expect(find.text('2:41'), findsOneWidget);
      expect(find.text('Clock running'), findsOneWidget);
      now = now.add(const Duration(seconds: 2));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('2:39'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('a stopped clock stays put and says so', (tester) async {
    await open(
      tester,
      sizes['phone']!,
      matchView(
        status: MatchStatus.inProgress,
        remaining: const Duration(seconds: 75),
      ),
    );

    now = now.add(const Duration(seconds: 3));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('1:15'), findsOneWidget);
    expect(find.text('Clock stopped'), findsOneWidget);
  });

  testWidgets('a pending match shows no clock', (tester) async {
    await open(tester, sizes['phone']!, matchView());

    expect(find.text('2:00'), findsNothing);
    expect(find.text('Clock stopped'), findsNothing);
  });

  for (final MapEntry(key: device, value: size) in sizes.entries) {
    testWidgets(
      'another match started on the mat offers to go to it on $device',
      (tester) async {
        await open(
          tester,
          size,
          matchView(status: MatchStatus.finished),
          board: mat([
            boardMatch('m1', MatchStatus.finished),
            boardMatch('m2', MatchStatus.inProgress),
          ]),
        );
        await tester.pump();

        // A band, never a jump on its own (Raul, 2026-12-10).
        expect(find.text('Another match started on Mat 1'), findsOneWidget);
        expect(
          find.text('Group 1: Mateo Ruiz García against Lucía Gómez Ruiz'),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));

        await tester.tap(find.text('Stay here'));
        await tester.pump();
        expect(find.text('Another match started on Mat 1'), findsNothing);
      },
    );
  }

  testWidgets('finished with none started yet it waits for the next one', (
    tester,
  ) async {
    await open(
      tester,
      sizes['phone']!,
      matchView(status: MatchStatus.finished),
      board: mat([boardMatch('m1', MatchStatus.finished)]),
    );
    await tester.pump();

    expect(
      find.text(
        'Waiting for the next match on Mat 1. You will be told here when it starts.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('with text at 200% on a phone nothing overflows', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await open(
      tester,
      sizes['phone']!,
      matchView(status: MatchStatus.finished),
      board: mat([
        boardMatch('m1', MatchStatus.finished),
        boardMatch('m2', MatchStatus.inProgress),
      ]),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
  });
}
