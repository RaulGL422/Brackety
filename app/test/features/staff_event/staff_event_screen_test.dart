import 'package:brackety/features/events/data/my_event.dart';
import 'package:brackety/features/events/state/events_providers.dart';
import 'package:brackety/features/group_standings/data/group_standings.dart';
import 'package:brackety/features/group_standings/state/group_standings_providers.dart';
import 'package:brackety/features/match/data/mat_board.dart';
import 'package:brackety/features/offline/state/board_providers.dart';
import 'package:brackety/features/rulebook/rulebook.dart';
import 'package:brackety/features/rulebook/rulebook_viewer.dart';
import 'package:brackety/features/staff_event/ui/staff_event_screen.dart';
import 'package:brackety/l10n/gen/app_localizations.dart';
import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../support/offline_fakes.dart';

/// The mat manager's event (Raul, 2026-12-07): «Combates» and «Clasificación» as tabs on a phone
/// or tablet, «Clasificación» as a side panel on a desktop; the rulebook in the header and the
/// rest of what the club allows under «Más».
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

  final boardOf3 = MatBoard(
    eventId: 'e1',
    matNumber: 3,
    groups: board.groups,
    matches: board.matches,
    recommendedMatchId: 'm3',
  );

  MyEvent matManager(Set<EventPermission> permissions, Set<EventRole> roles) =>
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

  late MyEvent current;

  Future<void> open(WidgetTester tester, Size size, MyEvent event) async {
    current = event;
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...quietQueueOverrides(),
          myEventsProvider.overrideWith((ref) async => [current]),
          cachedBoardProvider.overrideWith(
            (ref, matId) async => matId == 'mat3' ? boardOf3 : board,
          ),
          rulebookPdfProvider.overrideWith((ref, eventId) async => [1, 2, 3]),
          testRulebooksProvider.overrideWith((ref, eventId) async => []),
          pdfViewProvider.overrideWithValue(
            (pdf, controller, params) => Text('PDF of ${pdf.length} bytes'),
          ),
          groupStandingsProvider.overrideWith(
            (ref, group) async => const GroupStandings(
              groupNumber: 3,
              complete: false,
              awaitsMatManager: false,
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
        child: MaterialApp.router(
          theme: lightTheme(),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...coreLocalizationsDelegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: GoRouter(
            initialLocation: '/events/e1/mat/mat2?number=2',
            routes: [
              GoRoute(path: '/', builder: (_, _) => const Text('Home')),
              GoRoute(
                path: '/events/:eventId/mat/:matId',
                builder: (_, state) => StaffEventScreen(
                  eventId: state.pathParameters['eventId']!,
                  matId: state.pathParameters['matId']!,
                  matNumber: int.parse(state.uri.queryParameters['number']!),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  for (final device in ['phone', 'tablet']) {
    testWidgets('a mat manager moves between the two tabs on $device', (
      tester,
    ) async {
      await open(
        tester,
        sizes[device]!,
        matManager({EventPermission.ownMat}, {EventRole.matManager}),
      );

      expect(find.text('XIV Trofeo de Navidad'), findsOneWidget);
      expect(find.text('Mat 2'), findsOneWidget);
      expect(find.byType(TabBar), findsOneWidget);
      expect(find.byTooltip('More'), findsNothing);
      expect(find.text('Recommended match'), findsOneWidget);

      await tester.tap(find.text('Standings'));
      await tester.pumpAndSettle();
      expect(find.text('Group 3'), findsOneWidget);
      expect(find.text('7-8 años'), findsOneWidget);
      expect(find.text('Provisional'), findsOneWidget);
      expect(find.text('Place'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
    });
  }

  testWidgets('on a desktop the standings open beside the match to play', (
    tester,
  ) async {
    await open(
      tester,
      sizes['desktop']!,
      matManager({EventPermission.ownMat}, {EventRole.matManager}),
    );

    expect(find.byType(TabBar), findsNothing);
    expect(find.text('Documents'), findsOneWidget);
    expect(find.text('Group 3'), findsNothing);

    await tester.tap(find.text('Standings'));
    await tester.pumpAndSettle();
    expect(find.text('Group 3'), findsOneWidget);
    // The match to play stays at hand.
    expect(find.text('Start this match').hitTestable(), findsOneWidget);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));

    await tester.tap(find.byType(CloseButton));
    await tester.pumpAndSettle();
    expect(find.text('Group 3'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  // Raul, 2026-12-14: the rulebook opens inside the app, beside the match on a desktop.
  testWidgets('on a desktop the rulebook opens beside the match to play', (
    tester,
  ) async {
    await open(
      tester,
      sizes['desktop']!,
      matManager({EventPermission.ownMat}, {EventRole.matManager}),
    );

    await tester.tap(find.text('Documents'));
    await tester.pumpAndSettle();
    expect(find.text('PDF of 3 bytes'), findsOneWidget);
    expect(find.text('Start this match').hitTestable(), findsOneWidget);
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

    // One panel at a time: the standings take its place.
    await tester.tap(find.text('Standings'));
    await tester.pumpAndSettle();
    expect(find.text('PDF of 3 bytes'), findsNothing);
    expect(find.text('Group 3'), findsOneWidget);

    await tester.tap(find.text('Documents'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Close the rulebook'));
    await tester.pumpAndSettle();
    expect(find.text('PDF of 3 bytes'), findsNothing);
    expect(find.text('Group 3'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('what else the club allows goes under «Más»', (tester) async {
    await open(
      tester,
      sizes['phone']!,
      matManager(
        {EventPermission.ownMat, EventPermission.groups},
        {EventRole.matManager, EventRole.grouper},
      ),
    );

    await tester.tap(find.byTooltip('More'));
    await tester.pumpAndSettle();

    expect(find.text('Make groups'), findsOneWidget);
  });

  testWidgets('a mat manager follows a new mat without reloading', (
    tester,
  ) async {
    final event = matManager({EventPermission.ownMat}, {EventRole.matManager});
    await open(tester, sizes['phone']!, event);
    expect(find.text('Mat 2'), findsOneWidget);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(StaffEventScreen)),
    );

    current = MyEvent(
      id: event.id,
      name: event.name,
      date: event.date,
      roles: event.roles,
      permissions: event.permissions,
      matId: 'mat3',
      matNumber: 3,
    );
    container.invalidate(myEventsProvider);
    await tester.pumpAndSettle();
    expect(find.text('Mat 3'), findsOneWidget);

    current = MyEvent(
      id: event.id,
      name: event.name,
      date: event.date,
      roles: event.roles,
    );
    container.invalidate(myEventsProvider);
    await tester.pumpAndSettle();
    expect(find.text('Home'), findsOneWidget);
  });
}
