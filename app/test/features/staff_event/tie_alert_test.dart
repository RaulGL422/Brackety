import 'package:brackety/features/events/data/my_event.dart';
import 'package:brackety/features/events/state/events_providers.dart';
import 'package:brackety/features/group_standings/data/group_standings.dart';
import 'package:brackety/features/group_standings/state/group_standings_providers.dart';
import 'package:brackety/features/match/data/mat_board.dart';
import 'package:brackety/features/offline/state/board_providers.dart';
import 'package:brackety/features/rulebook/rulebook.dart';
import 'package:brackety/features/staff_event/ui/staff_event_screen.dart';
import 'package:brackety/l10n/gen/app_localizations.dart';
import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/offline_fakes.dart';

/// A finished group's tie in sight of the mat manager (Raul, 2026-12-09): its window opens on its
/// own once, then a notice stays on top of «Combates» and «Clasificación» counts it.
void main() {
  const sizes = {
    'phone': Size(360, 800),
    'tablet': Size(800, 1280),
    'desktop': Size(1440, 900),
  };

  Fighter fighter(String name) =>
      Fighter(participantId: name, name: name, ghost: false);
  final martina = fighter('Martina Díaz Gómez');
  final pablo = fighter('Pablo Ruiz Moreno');
  final mateo = fighter('Mateo Ruiz García');
  BoardMatch match(String id, String group, MatchStatus status) => BoardMatch(
    id: id,
    groupId: group,
    groupNumber: group == 'g2' ? 2 : 1,
    red: group == 'g2' ? martina : mateo,
    blue: pablo,
    status: status,
    redScore: 0,
    blueScore: 0,
    available: true,
  );
  final board = MatBoard(
    eventId: 'e1',
    matNumber: 1,
    groups: [
      BoardGroup(
        id: 'g1',
        number: 1,
        categoryName: '4-7 años',
        members: [mateo, pablo],
      ),
      BoardGroup(
        id: 'g2',
        number: 2,
        categoryName: '4-7 años',
        members: [martina, pablo],
      ),
    ],
    matches: [
      match('m1', 'g2', MatchStatus.finished),
      match('m2', 'g1', MatchStatus.pending),
    ],
    recommendedMatchId: 'm2',
  );

  StandingsRow row(String name, {required bool tied}) => StandingsRow(
    competitorId: name,
    name: name,
    wins: 1,
    points: 3,
    warnings: 0,
    place: 2,
    position: 2,
    tied: tied,
  );

  Future<void> open(
    WidgetTester tester,
    Size size, {
    PendingTie pending = PendingTie.decide,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...quietQueueOverrides(),
          myEventsProvider.overrideWith(
            (ref) async => [
              MyEvent(
                id: 'e1',
                name: 'Trofeo de Navidad 2026',
                date: DateTime(2026, 12, 20),
                roles: const {EventRole.matManager},
                permissions: const {EventPermission.ownMat},
                matId: 'mat1',
                matNumber: 1,
                phaseState: PhaseState.inProgress,
              ),
            ],
          ),
          cachedBoardProvider.overrideWith((ref, matId) async => board),
          rulebookPdfProvider.overrideWith((ref, eventId) async => [1]),
          groupStandingsProvider.overrideWith(
            (ref, group) async => group.groupId == 'g2'
                ? GroupStandings(
                    groupNumber: 2,
                    complete: true,
                    awaitsMatManager: true,
                    pendingTie: pending,
                    rows: [
                      row('Martina Díaz Gómez', tied: true),
                      row('Pablo Ruiz Moreno', tied: true),
                    ],
                  )
                : const GroupStandings(
                    groupNumber: 1,
                    complete: false,
                    awaitsMatManager: false,
                    rows: [],
                  ),
          ),
        ],
        child: MaterialApp(
          theme: lightTheme(),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...coreLocalizationsDelegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: const StaffEventScreen(
            eventId: 'e1',
            matId: 'mat1',
            matNumber: 1,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  for (final MapEntry(key: device, value: size) in sizes.entries) {
    testWidgets('on $device the window opens once, then the notice stays', (
      tester,
    ) async {
      await open(tester, size);

      expect(find.text('Tie in group 2'), findsOneWidget);
      await tester.tap(find.text('Decide later'));
      await tester.pumpAndSettle();

      expect(find.text('Tie in group 2'), findsNothing);
      expect(find.text('Group 2, 4-7 años: place 2 is not settled.'), findsOne);
      expect(find.bySemanticsLabel(RegExp('1 tie to settle')), findsOneWidget);
      // The mat goes on: the next match of the other group is still there.
      expect(find.text('Mateo Ruiz García'), findsWidgets);
      expect(tester.takeException(), isNull);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));

      await tester.tap(find.text('Decide now'));
      await tester.pumpAndSettle();
      expect(find.text('Tie in group 2'), findsOneWidget);
      expect(find.text('Save the order'), findsOneWidget);
    });
  }

  testWidgets('a tiebreak match to add opens no window', (tester) async {
    await open(tester, sizes['phone']!, pending: PendingTie.match);

    expect(find.text('Tie in group 2'), findsNothing);
    expect(find.text('Tiebreak match missing'), findsOneWidget);
    expect(find.text('Add tiebreak match'), findsOneWidget);
  });

  testWidgets('at 200 % text the notice fits on a phone', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await open(tester, sizes['phone']!);
    await tester.tap(find.text('Decide later'));
    await tester.pumpAndSettle();

    expect(find.text('Decide now'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
