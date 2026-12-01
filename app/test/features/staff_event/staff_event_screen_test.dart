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

/// The referee's event in tabs (TN-3): «Mi tapiz», «Combates», «Clasificación» and
/// «Reglamento», or «Más» when the club lets them do more.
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
  BoardMatch match(String id, Fighter red, Fighter blue, MatchStatus status) =>
      BoardMatch(
        id: id,
        groupId: 'g1',
        groupNumber: 3,
        red: red,
        blue: blue,
        status: status,
        redScore: status == MatchStatus.finished ? 4 : 0,
        blueScore: 0,
        available: true,
      );
  final board = MatBoard(
    eventId: 'e1',
    matNumber: 2,
    groups: [
      BoardGroup(
        id: 'g1',
        number: 3,
        categoryName: '7-8 años',
        members: [ana, bea, carla],
      ),
    ],
    matches: [
      match('m1', ana, bea, MatchStatus.finished),
      match('m2', bea, carla, MatchStatus.pending),
      match('m3', ana, carla, MatchStatus.pending),
    ],
    recommendedMatchId: 'm3',
  );

  MyEvent referee(Set<EventPermission> permissions, Set<EventRole> roles) =>
      MyEvent(
        id: 'e1',
        name: 'XIV Trofeo de Navidad',
        date: DateTime(2026, 12, 20),
        roles: roles,
        permissions: permissions,
        matId: 'mat2',
        matNumber: 2,
        phaseState: PhaseState.inProgress,
      );

  Future<void> open(WidgetTester tester, Size size, MyEvent event) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...quietQueueOverrides(),
          myEventsProvider.overrideWith((ref) async => [event]),
          cachedBoardProvider.overrideWith((ref, matId) async => board),
          rulebookPdfProvider.overrideWith((ref, eventId) async => [1, 2, 3]),
          groupStandingsProvider.overrideWith(
            (ref, group) async => const GroupStandings(
              groupNumber: 3,
              complete: false,
              awaitsReferee: false,
              rows: [
                StandingsRow(
                  competitorId: 'Ana',
                  name: 'Ana',
                  wins: 2,
                  points: 6,
                  warnings: 0,
                  place: 1,
                  tied: false,
                ),
              ],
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
            matId: 'mat2',
            matNumber: 2,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  for (final MapEntry(key: device, value: size) in sizes.entries) {
    testWidgets('a referee moves between the four tabs on $device', (
      tester,
    ) async {
      await open(
        tester,
        size,
        referee({EventPermission.ownMat}, {EventRole.referee}),
      );

      // Below on a phone, on the left from a tablet up.
      final bar = find.byType(
        size.width < 600 ? NavigationBar : NavigationRail,
      );
      expect(bar, findsOneWidget);
      Finder tab(String name) =>
          find.descendant(of: bar, matching: find.text(name));
      for (final tab in ['My mat', 'Matches', 'Standings', 'Rulebook']) {
        expect(find.text(tab), findsWidgets);
      }
      expect(find.text('More'), findsNothing);
      // «Mi tapiz»: the match to play, not the finished ones.
      expect(find.text('Fought'), findsNothing);

      await tester.tap(tab('Matches'));
      await tester.pumpAndSettle();
      expect(find.text('To play · 2'), findsOneWidget);
      expect(find.text('Played · 1'), findsOneWidget);

      await tester.tap(tab('Standings'));
      await tester.pumpAndSettle();
      expect(find.text('Groups on mat 2'), findsOneWidget);
      expect(find.text('Group 3 · 7-8 años'), findsOneWidget);
      expect(find.text('2 W'), findsOneWidget);
      expect(find.text('Provisional'), findsOneWidget);

      await tester.tap(tab('Rulebook'));
      await tester.pumpAndSettle();
      expect(find.text('XIV Trofeo de Navidad'), findsOneWidget);
      expect(find.text('Open rulebook'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('what else the club allows goes under «Más», rulebook too', (
    tester,
  ) async {
    await open(
      tester,
      sizes['phone']!,
      referee(
        {EventPermission.ownMat, EventPermission.groups},
        {EventRole.referee, EventRole.grouper},
      ),
    );

    expect(find.text('Rulebook'), findsNothing);
    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();

    expect(find.text('What the club lets you do besides your mat'), findsOne);
    expect(find.text('Make groups'), findsOneWidget);
    expect(find.text('Rulebook'), findsOneWidget);
  });
}
