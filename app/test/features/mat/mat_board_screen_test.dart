import 'package:brackety/features/events/state/events_providers.dart';
import 'package:brackety/features/mat/ui/mat_board_screen.dart';
import 'package:brackety/features/match/data/mat_board.dart';
import 'package:brackety/features/match/data/match_view.dart';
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
    winner: status == MatchStatus.finished ? Side.blue : null,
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

  testWidgets('on the club board each group opens its standings', (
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
          matBoardProvider.overrideWith((ref, matId) async => online),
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
      'the mat manager sees the match to play and what holds another on $device',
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
        // The number is what the mat manager checks: it shrinks, never gets cut.
        expect(
          tester.renderObject<RenderParagraph>(find.text('Mat 2')),
          isA<RenderParagraph>().having(
            (p) => p.didExceedMaxLines,
            'cut',
            isFalse,
          ),
        );
        // The count of what is left is the club's: the mat manager sees the queue itself.
        expect(find.text('2 to play'), findsNothing);
        expect(find.text('Recommended match'), findsOneWidget);
        expect(
          find.widgetWithText(FilledButton, 'Start this match'),
          findsOneWidget,
        );
        expect(find.textContaining('rested the longest'), findsOneWidget);
        expect(find.text('To be fought'), findsOneWidget);
        // The facts of the match in labelled columns, not in a sentence.
        expect(find.text('Category'), findsOneWidget);

        // What holds a match is a tag; the reason only when it is tapped.
        final waiting = queueRow('Carla', 'Diego · Wildcard');
        await tester.scrollUntilVisible(
          waiting,
          200,
          scrollable: find.byType(Scrollable).last,
        );
        expect(tester.widget<InkWell>(waiting).onTap, isNull);
        expect(find.text('A fighter is in a match right now'), findsNothing);
        await tester.tap(find.text('Waiting'));
        await tester.pump(const Duration(milliseconds: 300));
        expect(find.text('A fighter is in a match right now'), findsOneWidget);
        await tester.pump(const Duration(seconds: 10));
        await tester.pumpAndSettle();

        // The played ones, folded at the end.
        await tester.scrollUntilVisible(
          find.text('Fought'),
          200,
          scrollable: find.byType(Scrollable).last,
        );
        expect(find.text('15'), findsNothing);
        await tester.tap(find.text('Fought'));
        await tester.pumpAndSettle();
        // Each side's points on its own line, «Wins» on the winner's.
        expect(find.text('15'), findsOneWidget);
        expect(
          tester.getCenter(find.text('Wins')).dy,
          moreOrLessEquals(tester.getCenter(find.text('15')).dy, epsilon: 2),
        );
        expect(tester.takeException(), isNull);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
      },
    );

    testWidgets('with a match in progress nothing is recommended on $device', (
      tester,
    ) async {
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

      final inProgress = find
          .ancestor(of: find.text('In progress'), matching: find.byType(Card))
          .first;
      for (final text in ['Back to the scoreboard', 'Cancel match', 'Bea']) {
        expect(
          find.descendant(of: inProgress, matching: find.text(text)),
          findsOneWidget,
        );
      }
      // One match at a time: nothing is put forward while it lasts; the next one is just listed.
      expect(find.text('Recommended match'), findsNothing);
      expect(
        find.text(
          'A match is in progress: the next one can start when it ends.',
        ),
        findsOneWidget,
      );
      final next = queueRow('Ana', 'Carla');
      await tester.scrollUntilVisible(
        next,
        200,
        scrollable: find.byType(Scrollable).last,
      );
      expect(tester.widget<InkWell>(next).onTap, isNotNull);
      expect(tester.takeException(), isNull);
    });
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
    await tester.tap(find.text('To be fought'));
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

      expect(find.text('Recommended match'), findsOneWidget);
      expect(find.text('Team 1'), findsWidgets);
      // Each team with its people, to call them.
      expect(find.text('A1, B1, C1'), findsWidgets);
      // How many matches a team has left is the club's business, not the mat manager's.
      expect(find.textContaining('more matches'), findsNothing);
      // Where a team is, in the tag of the match it holds.
      await tester.scrollUntilVisible(
        find.text('Waiting'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(find.text('Waiting'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.textContaining('Fighting on mat 3'), findsOneWidget);
      await tester.pump(const Duration(seconds: 10));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }

  for (final MapEntry(key: device, value: size) in sizes.entries) {
    testWidgets('in a blocked event no match can be started on $device', (
      tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      Future<void> show({required bool blocked}) async {
        await tester.pumpWidget(
          ProviderScope(
            key: ValueKey(blocked),
            overrides: [
              ...quietQueueOverrides(),
              myEventsProvider.overrideWith(
                (ref) async => [
                  blocked ? blockedEvent(clubEvent()) : clubEvent(),
                ],
              ),
              cachedBoardProvider.overrideWith(
                (ref, matId) async => MatBoard(
                  eventId: 'e1',
                  matNumber: 2,
                  groups: board.groups,
                  matches: board.matches,
                  recommendedMatchId: 'm3',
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
              home: const MatBoardScreen(matId: 'mat2'),
            ),
          ),
        );
        await tester.pumpAndSettle();
      }

      await show(blocked: false);
      final buttons = find.byType(FilledButton);
      expect(buttons, findsWidgets);
      expect(find.textContaining('Event blocked.'), findsNothing);

      await show(blocked: true);
      expect(buttons, findsNothing);
      expect(find.textContaining('Event blocked.'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  }
}
