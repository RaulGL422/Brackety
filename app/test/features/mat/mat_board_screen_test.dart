import 'package:brackety/features/mat/ui/mat_board_screen.dart';
import 'package:brackety/features/match/data/mat_board.dart';
import 'package:brackety/features/offline/state/board_providers.dart';
import 'package:brackety/l10n/gen/app_localizations.dart';
import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/board_finders.dart';
import '../../support/fakes.dart';
import '../../support/offline_fakes.dart';

void main() {
  const sizes = {
    'phone': Size(360, 800),
    'tablet': Size(800, 1280),
    'desktop': Size(1440, 900),
  };

  Fighter fighter(String name, {bool ghost = false}) =>
      Fighter(participantId: name, name: name, ghost: ghost);

  BoardMatch match(
    String id,
    Fighter red,
    Fighter blue,
    MatchStatus status, {
    bool available = true,
    CornerState? redCorner,
    CornerState? blueCorner,
  }) => BoardMatch(
    id: id,
    groupId: 'g1',
    groupNumber: 3,
    red: red,
    blue: blue,
    status: status,
    redScore: status == MatchStatus.finished ? 4 : 0,
    blueScore: status == MatchStatus.finished ? 15 : 0,
    available: available,
    redCorner: redCorner,
    blueCorner: blueCorner,
  );

  final ana = fighter('Ana');
  final bea = fighter('Bea');
  final carla = fighter('Carla');
  final ghost = fighter('Diego', ghost: true);
  final board = MatBoard(
    matNumber: 2,
    groups: [
      BoardGroup(
        id: 'g1',
        number: 3,
        categoryName: '7-8',
        members: [ana, bea, carla, ghost],
        createdBy: 'Ana López (ayudante1)',
      ),
    ],
    matches: [
      match('m1', ana, bea, MatchStatus.finished),
      match('m2', carla, ghost, MatchStatus.pending, available: false),
      match('m3', ana, carla, MatchStatus.pending),
    ],
    recommendedMatchId: 'm3',
  );

  testWidgets('each group opens its standings when the event is known', (
    tester,
  ) async {
    tester.view.physicalSize = sizes['phone']!;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final online = MatBoard(
      eventId: 'e1',
      matNumber: 2,
      groups: board.groups,
      matches: board.matches,
      recommendedMatchId: 'm3',
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          clubEventsOverride,
          ...quietQueueOverrides(),
          cachedBoardProvider.overrideWith((ref, matId) async => online),
        ],
        child: MaterialApp(
          theme: lightTheme(),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...coreLocalizationsDelegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: const MatBoardScreen(matId: 'mat2'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Standings', skipOffstage: false), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the board loads again by itself when a rest ends', (
    tester,
  ) async {
    tester.view.physicalSize = sizes['phone']!;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final resting = MatBoard(
      eventId: 'e1',
      matNumber: 2,
      groups: board.groups,
      matches: [
        BoardMatch(
          id: 'm3',
          groupId: 'g1',
          groupNumber: 3,
          red: ana,
          blue: carla,
          status: MatchStatus.pending,
          redScore: 0,
          blueScore: 0,
          available: false,
          waitReason: WaitReason.resting,
          readyAt: DateTime.now().add(const Duration(seconds: 30)),
        ),
      ],
    );
    final rested = MatBoard(
      eventId: 'e1',
      matNumber: 2,
      groups: board.groups,
      matches: [match('m3', ana, carla, MatchStatus.pending)],
      recommendedMatchId: 'm3',
    );
    var loads = 0;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          clubEventsOverride,
          ...quietQueueOverrides(),
          cachedBoardProvider.overrideWith(
            (ref, matId) async => loads++ == 0 ? resting : rested,
          ),
        ],
        child: MaterialApp(
          theme: lightTheme(),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...coreLocalizationsDelegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: const MatBoardScreen(matId: 'mat2'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('No match can start right now.'), findsOneWidget);

    await tester.pump(const Duration(seconds: 20));
    expect(loads, 1);

    await tester.pump(const Duration(seconds: 12));
    await tester.pumpAndSettle();
    expect(loads, 2);
    expect(
      find.widgetWithText(FilledButton, 'Start this match'),
      findsOneWidget,
    );
    await tester.pumpWidget(const SizedBox());
  });

  for (final MapEntry(key: device, value: size) in sizes.entries) {
    testWidgets(
      'the mat shows its group, the recommended match and why one waits on $device',
      (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              clubEventsOverride,
              ...quietQueueOverrides(),
              cachedBoardProvider.overrideWith((ref, matId) async => board),
            ],
            child: MaterialApp(
              builder: (_, child) => ToastHost(child: child!),
              theme: lightTheme(),
              localizationsDelegates: const [
                AppLocalizations.delegate,
                ...coreLocalizationsDelegates,
              ],
              supportedLocales: AppLocalizations.supportedLocales,
              home: const MatBoardScreen(matId: 'mat2'),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Mat 2'), findsOneWidget);
        // The number is what the referee checks: it shrinks, never gets cut.
        expect(
          tester.renderObject<RenderParagraph>(find.text('Mat 2')),
          isA<RenderParagraph>().having(
            (p) => p.didExceedMaxLines,
            'cut',
            isFalse,
          ),
        );
        expect(
          find.text('Group 3 · 7-8', skipOffstage: false),
          findsNWidgets(2),
        );
        expect(find.text('Recommended match'), findsOneWidget);
        expect(
          find.text('by Ana López (ayudante1)', skipOffstage: false),
          findsOneWidget,
        );
        expect(find.text('2 to play'), findsOneWidget);
        expect(matchTile('Ana', 'Carla'), findsOneWidget);
        // Only the button opens the recommended match, not its names.
        expect(
          tester.widget<ListTile>(matchTile('Ana', 'Carla')).onTap,
          isNull,
        );
        expect(find.text('A fighter is in a match right now'), findsOneWidget);
        expect(find.text('4 - 15'), findsOneWidget);
        // Nothing in progress: one big action and why this one.
        expect(
          find.widgetWithText(FilledButton, 'Start this match'),
          findsOneWidget,
        );
        expect(find.textContaining('rested the longest'), findsOneWidget);
        // The one that cannot start has its own section, apart from the others.
        expect(find.text('Waiting'), findsOneWidget);
        expect(find.text('Other available matches'), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'with a match in progress nothing is recommended and a waiting match is locked on $device',
      (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final live = MatBoard(
          matNumber: 2,
          groups: board.groups,
          matches: [
            match('m0', bea, carla, MatchStatus.inProgress),
            ...board.matches,
          ],
          recommendedMatchId: 'm3',
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              clubEventsOverride,
              ...quietQueueOverrides(),
              cachedBoardProvider.overrideWith((ref, matId) async => live),
            ],
            child: MaterialApp(
              builder: (_, child) => ToastHost(child: child!),
              theme: lightTheme(),
              localizationsDelegates: const [
                AppLocalizations.delegate,
                ...coreLocalizationsDelegates,
              ],
              supportedLocales: AppLocalizations.supportedLocales,
              home: const MatBoardScreen(matId: 'mat2'),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final scheme = Theme.of(tester.element(find.byType(ListView)))
            .colorScheme;
        Finder card(Finder tile) =>
            find.ancestor(of: tile, matching: find.byType(Card)).first;
        ListTile tile(Finder tile) => tester.widget<ListTile>(tile);

        expect(tile(matchTile('Bea', 'Carla')).onTap, isNull);
        final inProgress = card(matchTile('Bea', 'Carla'));
        expect(
          find.descendant(of: inProgress, matching: find.text('In progress')),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: inProgress,
            matching: find.text('Back to the scoreboard'),
          ),
          findsOneWidget,
        );

        expect(
          find.descendant(of: inProgress, matching: find.text('Cancel match')),
          findsOneWidget,
        );
        // One match at a time: nothing is put forward while it lasts; the next one is just listed.
        expect(find.text('Recommended match'), findsNothing);
        expect(
          find.text(
            'A match is in progress: the next one can start when it ends.',
          ),
          findsOneWidget,
        );
        expect(matchTile('Ana', 'Carla'), findsOneWidget);
        expect(scheme, isNotNull);

        final waiting = matchTile('Carla', 'Diego · Wildcard');
        await tester.scrollUntilVisible(waiting, 200);
        expect(tile(waiting).onTap, isNull);
        expect(tile(waiting).enabled, isTrue);
        expect(
          find.descendant(
            of: waiting,
            matching: find.byIcon(Icons.lock_outline),
          ),
          findsOneWidget,
        );
        // The group is its number in ink: a colour could be taken for a competitor's.
        final badge = tester.widget<Container>(
          find
              .ancestor(
                of: find.descendant(of: waiting, matching: find.text('3')),
                matching: find.byType(Container),
              )
              .first,
        );
        expect(
          (badge.decoration! as BoxDecoration).color,
          scheme.inverseSurface,
        );
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('the title says the mat while the board fails to load', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          clubEventsOverride,
          ...quietQueueOverrides(),
          cachedBoardProvider.overrideWith(
            (ref, matId) async => throw Exception('down'),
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
          home: const MatBoardScreen(matId: 'mat2', matNumber: 2),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.text('Mat 2'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });

  testWidgets('the club can open a match that waits for a fighter', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          clubEventsOverride,
          matBoardProvider.overrideWith((ref, matId) async => board),
        ],
        child: MaterialApp(
          builder: (_, child) => ToastHost(child: child!),
          theme: lightTheme(),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...coreLocalizationsDelegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: const MatBoardScreen(matId: 'mat2', readOnly: true),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final waiting = tester.widget<ListTile>(
      matchTile('Carla', 'Diego · Wildcard'),
    );
    expect(waiting.onTap, isNotNull);
  });

  for (final MapEntry(key: device, value: size) in sizes.entries) {
    testWidgets(
      'after a change of mats the board says which have not got it on $device',
      (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        var loads = 0;
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              clubEventsOverride,
              matBoardProvider.overrideWith((ref, matId) async {
                loads++;
                return MatBoard(
                  matNumber: 2,
                  groups: board.groups,
                  matches: board.matches,
                  recommendedMatchId: 'm3',
                  // The second load: everyone has it.
                  syncingMats: loads == 1 ? const [1, 3] : const [],
                );
              }),
            ],
            child: MaterialApp(
              theme: lightTheme(),
              localizationsDelegates: const [
                AppLocalizations.delegate,
                ...coreLocalizationsDelegates,
              ],
              supportedLocales: AppLocalizations.supportedLocales,
              home: const MatBoardScreen(matId: 'mat2', readOnly: true),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Syncing matches'), findsOneWidget);
        expect(
          find.textContaining('mats 1, 3 have not got it yet'),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);

        // It asks again a few seconds later, and the notice goes once all have it.
        await tester.pump(const Duration(seconds: 3));
        await tester.pumpAndSettle();
        expect(loads, 2);
        expect(find.text('Syncing matches'), findsNothing);
      },
    );
  }

  test('a team fighter has no participant id and keeps its members', () {
    final f = Fighter.fromJson({
      'participantId': null,
      'name': 'Ana P, Bea P, Carla P',
      'ghost': false,
      'teamId': 't1',
      'teamNumber': 1,
      'members': ['Ana P', 'Bea P', 'Carla P'],
    });

    expect(f.participantId, isNull);
    expect(f.teamNumber, 1);
    expect(f.members, hasLength(3));
  });

  for (final MapEntry(key: device, value: size) in sizes.entries) {
    testWidgets('teams are called by number on $device', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      Fighter team(int n, {bool ghost = false}) => Fighter(
        participantId: null,
        name: 'x',
        ghost: ghost,
        teamNumber: n,
        members: ['A$n', 'B$n', 'C$n'],
      );
      final teams = [team(1), team(2), team(3), team(4, ghost: true)];
      final teamBoard = MatBoard(
        matNumber: 1,
        groups: [
          BoardGroup(
            id: 'g1',
            number: 1,
            categoryName: '15-16',
            members: teams,
          ),
        ],
        matches: [
          // Team 2 has only this mat left: it is not named again.
          match(
            'm1',
            teams[0],
            teams[1],
            MatchStatus.pending,
            blueCorner: const CornerState(pendingMats: [1, 1]),
          ),
          // Team 3 still has two matches on mat 2; team 1 is fighting on mat 3.
          match(
            'm2',
            teams[2],
            teams[0],
            MatchStatus.pending,
            available: false,
            redCorner: const CornerState(pendingMats: [2, 2]),
            blueCorner: CornerState(
              fightingOnMat: 3,
              freeAt: DateTime.now().add(const Duration(minutes: 4)),
            ),
          ),
        ],
        recommendedMatchId: 'm1',
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            clubEventsOverride,
            ...quietQueueOverrides(),
            cachedBoardProvider.overrideWith((ref, matId) async => teamBoard),
          ],
          child: MaterialApp(
            builder: (_, child) => ToastHost(child: child!),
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

      expect(matchTile('Team 1', 'Team 2'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Team 4 · Wildcard'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Team 4 · Wildcard'), findsOneWidget);
      // Each team with its people, to call them: in the group and in every match.
      expect(find.text('A1, B1, C1'), findsNWidgets(3));
      expect(find.text('2 more matches on mat 2'), findsOneWidget);
      expect(find.text('2 more matches'), findsOneWidget);
      // Whole on screen, not cut at the edge (rehearsal of the Trofeo, phone).
      expect(
        tester.getRect(find.text('2 more matches on mat 2')).right,
        lessThanOrEqualTo(tester.view.physicalSize.width),
      );
      expect(
        find.textContaining('Fighting on mat 3 · free around'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });
  }
}
