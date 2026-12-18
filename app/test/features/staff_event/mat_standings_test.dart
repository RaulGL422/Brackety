import 'package:brackety/features/events/state/events_providers.dart';
import 'package:brackety/features/group_standings/data/group_standings.dart';
import 'package:brackety/features/group_standings/state/group_standings_providers.dart';
import 'package:brackety/features/match/data/mat_board.dart';
import 'package:brackety/features/offline/state/board_providers.dart';
import 'package:brackety/features/staff_event/ui/mat_standings.dart';
import 'package:brackety/l10n/gen/app_localizations.dart';
import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/offline_fakes.dart';

/// «Clasificación» of the mat manager (Raul, 2026-12-10): the tie to decide first, then the groups
/// in play, and the finished ones at the end, always folded.
void main() {
  const sizes = {
    'phone': Size(360, 800),
    'tablet': Size(800, 1280),
    'desktop': Size(1440, 900),
  };

  StandingsRow row(
    String name,
    int place, {
    bool tied = false,
    bool decided = false,
  }) => StandingsRow(
    competitorId: name,
    name: name,
    wins: 3 - place,
    points: 9 - place,
    warnings: 0,
    place: place,
    tied: tied,
    decided: decided,
  );

  BoardGroup group(String id, int number) => BoardGroup(
    id: id,
    number: number,
    categoryName: '4-7 años',
    members: const [],
  );

  const tie = GroupStandings(
    groupNumber: 2,
    complete: true,
    awaitsMatManager: true,
    pendingTie: PendingTie.decide,
    rows: [],
  );
  final inPlay = GroupStandings(
    groupNumber: 1,
    complete: false,
    awaitsMatManager: false,
    rows: [row('Mateo Ruiz García', 1), row('Lucía Gómez Ruiz', 2)],
  );
  final done = GroupStandings(
    groupNumber: 3,
    complete: true,
    awaitsMatManager: false,
    rows: [
      row('Alba Martín Romero', 1, decided: true),
      row('Sofía López Pérez', 2, decided: true),
      row('Leo García Díaz', 3),
      row('Daniel Moreno Ruiz', 3),
    ],
  );

  Future<void> open(
    WidgetTester tester,
    Map<String, GroupStandings> standings, {
    Size size = const Size(360, 800),
    bool dark = false,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final board = MatBoard(
      eventId: 'e1',
      matNumber: 1,
      groups: [for (final (i, id) in standings.keys.indexed) group(id, i + 1)],
      matches: const [],
      recommendedMatchId: null,
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...quietQueueOverrides(),
          cachedBoardProvider.overrideWith((ref, matId) async => board),
          myPermissionsProvider.overrideWith((ref, eventId) => const {}),
          groupStandingsProvider.overrideWith(
            (ref, g) async => standings[g.groupId]!,
          ),
        ],
        child: MaterialApp(
          theme: dark ? darkTheme() : lightTheme(),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...coreLocalizationsDelegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(
            body: MatStandings(eventId: 'e1', matId: 'mat1'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  for (final MapEntry(key: device, value: size) in sizes.entries) {
    testWidgets('the tie goes first and the finished groups fold on $device', (
      tester,
    ) async {
      // On the board in the opposite order to the one wanted.
      await open(
        tester,
        {'g3': done, 'g1': inPlay, 'g2': tie},
        size: size,
        dark: device == 'tablet',
      );

      final tieTop = tester.getTopLeft(find.text('Tie to decide (1)')).dy;
      final playTop = tester.getTopLeft(find.text('In play (1)')).dy;
      expect(tieTop, lessThan(playTop));
      // Folded: the finished podium shows only once it is opened.
      expect(find.textContaining('Alba Martín Romero'), findsNothing);
      expect(tester.takeException(), isNull);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));

      // The finished ones at the very end.
      await tester.scrollUntilVisible(
        find.text('Finished (1)'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(
        tester.getTopLeft(find.text('Finished (1)')).dy,
        greaterThan(tester.getTopLeft(find.text('In play (1)')).dy),
      );
      await tester.ensureVisible(find.text('Finished (1)'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Finished (1)'));
      await tester.pumpAndSettle();
      expect(
        find.text(
          '#1 Alba Martín Romero · #2 Sofía López Pérez · '
          '#3 Leo García Díaz and Daniel Moreno Ruiz',
        ),
        findsOneWidget,
      );

      // Opened, the group shows its whole table, the tie it settled marked.
      expect(find.text('Daniel Moreno Ruiz'), findsNothing);
      await tester.ensureVisible(find.text('Group 1, 4-7 años'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Group 1, 4-7 años'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Daniel Moreno Ruiz'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Alba Martín Romero'), findsOneWidget);
      expect(find.text('tiebreak decided'), findsNWidgets(2));
      expect(tester.takeException(), isNull);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
    });
  }

  testWidgets('with every group finished it says so above the folded list', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await open(tester, {'g3': done});

    expect(find.text('Every group on Mat 1 has finished'), findsOneWidget);
    expect(find.text('In play (0)'), findsNothing);
    await tester.scrollUntilVisible(
      find.text('Finished (1)'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.text('Finished (1)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Finished (1)'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Group 1, 4-7 años'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Group 1, 4-7 años'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Daniel Moreno Ruiz'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(tester.takeException(), isNull);
  });
}
