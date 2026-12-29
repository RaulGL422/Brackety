import 'package:brackety/core/keep_screen_on.dart';
import 'package:brackety/features/events/state/events_providers.dart';
import 'package:brackety/features/match/data/mat_board.dart';
import 'package:brackety/features/match/data/match_view.dart';
import 'package:brackety/features/match/data/offline_op.dart';
import 'package:brackety/features/match/data/scoreboard_repository.dart';
import 'package:brackety/features/match/data/scoring.dart';
import 'package:brackety/features/offline/data/local_match.dart';
import 'package:brackety/features/scoreboard/state/bell.dart';
import 'package:brackety/features/scoreboard/ui/dashed_border.dart';
import 'package:brackety/features/scoreboard/ui/scoreboard_screen.dart';
import 'package:brackety/l10n/gen/app_localizations.dart';
import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../support/fakes.dart';
import '../../support/match_fakes.dart';
import '../../support/offline_fakes.dart';

void main() {
  const sizes = {
    'phone': Size(360, 800),
    'tablet': Size(800, 1280),
    'desktop': Size(1440, 900),
  };

  // The clock repaints every 200 ms, so these tests pump time instead of waiting to settle.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  // A started match after [actions], as the server would send it: its timeline matches its score.
  MatchView played(List<(MatchAction, Side?)> actions) =>
      LocalMatch.project(matchView(status: MatchStatus.inProgress), [
        for (final (i, (action, side)) in actions.indexed)
          OfflineOp(
            opId: 'op$i',
            matchId: 'm1',
            action: action,
            side: side,
            at: DateTime(2027, 3, 10, 10, 0, 5),
            knownEvents: i + 1,
          ),
      ], DateTime(2027, 3, 10, 10, 0, 30)).view;

  Future<(FakeScoreboardRepository, FakeBell)> open(
    WidgetTester tester,
    MatchView view, {
    bool blocked = false,
  }) async {
    final repository = FakeScoreboardRepository(view);
    final bell = FakeBell();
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
          if (blocked)
            myEventsProvider.overrideWith(
              (ref) async => [blockedEvent(clubEvent())],
            ),
          scoreboardRepositoryProvider.overrideWithValue(repository),
          bellProvider.overrideWithValue(bell),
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
    return (repository, bell);
  }

  // Each corner's flag: it opens the warnings sheet.
  Finder flag(int corner) => find
      .byWidgetPredicate(
        (w) => w is Tooltip && (w.message ?? '').startsWith('Warnings of '),
      )
      .at(corner);

  for (final MapEntry(key: device, value: size) in sizes.entries) {
    testWidgets('the mat manager starts the clock and scores on $device', (
      tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final (repository, bell) = await open(tester, matchView());

      expect(find.text('2:00'), findsOneWidget);
      expect(find.text('Ana Prueba'), findsOneWidget);

      repository.next = matchView(
        status: MatchStatus.inProgress,
        running: true,
      );
      await tester.tap(find.text('Start'));
      await settle(tester);
      expect(bell.rings, 1);
      expect(find.text('Stop'), findsOneWidget);

      repository.next = matchView(
        status: MatchStatus.inProgress,
        running: true,
        redPoints: 1,
        canUndo: true,
      );
      await tester.tap(find.text('+1').first);
      await settle(tester);

      expect(repository.sent.last, (MatchAction.point, Side.red, null));
      expect(find.text('1'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const SizedBox());
    });
  }

  for (final MapEntry(key: device, value: size) in sizes.entries) {
    testWidgets('a team match shows the team numbers and members on $device', (
      tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await open(
        tester,
        matchView(
          red: teamCorner(1, ['Ana P', 'Bea P', 'Carla P']),
          blue: teamCorner(4, ['Diego P', 'Eva P', 'Fran P'], ghost: true),
        ),
      );

      expect(find.text('Team 1'), findsOneWidget);
      expect(find.text('Ana P, Bea P, Carla P'), findsOneWidget);
      expect(find.text('Team 4 · Wildcard'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const SizedBox());
    });
  }

  for (final MapEntry(key: device, value: size) in sizes.entries) {
    testWidgets(
      'a warning reason is one tap; another one is typed on $device',
      (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final (repository, _) = await open(
          tester,
          matchView(
            status: MatchStatus.inProgress,
            warningReasons: const ['Ataque de pique', 'Exceso de potencia'],
          ),
        );

        Future<void> warn(int corner) async {
          await tester.tap(flag(corner));
          await settle(tester);
        }

        // In the sheet, a reason is the warning itself: one tap.
        await warn(0);
        expect(
          find.text('Warning: pick the reason. It gives the rival no points.'),
          findsOneWidget,
        );
        await tester.tap(
          find.widgetWithText(OutlinedButton, 'Exceso de potencia'),
        );
        await settle(tester);
        expect(repository.sent.last, (
          MatchAction.warning,
          Side.red,
          'Exceso de potencia',
        ));

        await warn(1);
        await tester.tap(find.text('Other reason…'));
        await settle(tester);
        await tester.enterText(
          find.widgetWithText(TextField, 'Other reason'),
          'Salida de zona',
        );
        await settle(tester);
        final confirm = find.widgetWithText(FilledButton, 'Give warning');
        await tester.ensureVisible(confirm);
        await tester.tap(confirm);
        await settle(tester);
        expect(repository.sent.last, (
          MatchAction.warning,
          Side.blue,
          'Salida de zona',
        ));
        expect(tester.takeException(), isNull);

        await tester.pumpWidget(const SizedBox());
      },
    );
  }

  testWidgets('a disqualification reason is picked and then confirmed', (
    tester,
  ) async {
    tester.view.physicalSize = sizes['phone']!;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final (repository, _) = await open(
      tester,
      matchView(
        status: MatchStatus.inProgress,
        warningReasons: const ['Conducta antideportiva'],
      ),
    );

    await tester.tap(flag(0));
    await settle(tester);
    await tester.tap(find.text('Disqualify Ana Prueba…'));
    await settle(tester);
    await tester.tap(
      find.widgetWithText(OutlinedButton, 'Conducta antideportiva').last,
    );
    await settle(tester);
    expect(repository.sent, isEmpty);

    final confirm = find.widgetWithText(FilledButton, 'Disqualify');
    await tester.ensureVisible(confirm);
    await tester.tap(confirm);
    await settle(tester);
    expect(repository.sent.single, (
      MatchAction.disqualification,
      Side.red,
      'Conducta antideportiva',
    ));

    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a warning needs a confirmed reason', (tester) async {
    tester.view.physicalSize = sizes['tablet']!;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final (repository, _) = await open(
      tester,
      matchView(status: MatchStatus.inProgress),
    );

    await tester.tap(flag(0));
    await settle(tester);
    // Aged 4 to 7: the one-hand warning is offered too.
    expect(find.text('One-hand warning'), findsOneWidget);
    await tester.tap(find.text('Other reason…'));
    await settle(tester);

    final confirm = find.widgetWithText(FilledButton, 'Give warning');
    expect(tester.widget<FilledButton>(confirm).onPressed, isNull);
    await tester.enterText(find.byType(TextField), 'Ataque de pique');
    await settle(tester);
    await tester.tap(confirm);
    await settle(tester);

    expect(repository.sent.single, (
      MatchAction.warning,
      Side.red,
      'Ataque de pique',
    ));

    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('when the match is over only finishing is left', (tester) async {
    tester.view.physicalSize = sizes['tablet']!;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final (repository, _) = await open(
      tester,
      played([for (var i = 0; i < 15; i++) (MatchAction.point, Side.red)]),
    );

    // Under the clock how it ended; at the foot who wins if the mat manager finishes.
    expect(find.text('Ended on points'), findsOneWidget);
    expect(find.text('Ana wins on points if you finish'), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, '+1').first)
          .onPressed,
      isNull,
    );

    // Finalizar asks first, saying who wins; going back sends nothing.
    await tester.tap(find.text('Finish'));
    await settle(tester);
    expect(find.text('Finish the match?'), findsOneWidget);
    expect(find.text('Ana wins on points, 15 to 0'), findsOneWidget);
    await tester.tap(find.text('Back to the scoreboard'));
    await settle(tester);
    expect(repository.sent, isEmpty);

    repository.next = matchView(status: MatchStatus.finished, redPoints: 15);
    await tester.tap(find.text('Finish'));
    await settle(tester);
    await tester.tap(find.text('Finish: Ana wins'));
    await settle(tester);

    expect(repository.sent.single.$1, MatchAction.finish);
    // Confirmed: straight back to the mat, no «Siguiente combate» to tap.
    expect(find.text('board'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
  });

  for (final MapEntry(key: device, value: size) in sizes.entries) {
    testWidgets('at 0:00 the last point and a warning still count on $device', (
      tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final (repository, _) = await open(
        tester,
        matchView(
          status: MatchStatus.inProgress,
          remaining: Duration.zero,
          endReason: EndReason.time,
        ),
      );

      final warnings = tester.widget<OutlinedButton>(
        find.descendant(of: flag(0), matching: find.byType(OutlinedButton)),
      );
      expect(warnings.onPressed, isNotNull);
      await tester.tap(find.widgetWithText(FilledButton, '+1').last);
      await settle(tester);

      expect(repository.sent.single.$1, MatchAction.point);
      expect(repository.sent.single.$2, Side.blue);
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets('going back from a match that is over finishes it', (
    tester,
  ) async {
    tester.view.physicalSize = sizes['phone']!;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final repository = FakeScoreboardRepository(
      played([for (var i = 0; i < 15; i++) (MatchAction.point, Side.red)]),
    );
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

    repository.next = matchView(status: MatchStatus.finished, redPoints: 15);
    await tester.tap(find.byIcon(Icons.arrow_back));
    await settle(tester);

    expect(repository.sent.single.$1, MatchAction.finish);
    expect(find.text('board'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
  });

  final longNames = matchView(
    status: MatchStatus.inProgress,
    running: true,
    canUndo: true,
    red: corner(
      'María de los Ángeles Fernández-Villaverde',
      points: 7,
      oneHandRule: true,
    ),
    blue: corner('Juan Sebastián Rodríguez de la Fuente', points: 5),
  );

  const layouts = {...sizes, 'landscape phone': Size(800, 360)};

  Finder undoButton() => find.widgetWithText(OutlinedButton, 'Undo');

  void setSize(WidgetTester tester, Size size, {double scale = 1}) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  }

  for (final MapEntry(key: device, value: size) in layouts.entries) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('long names fit on $device with text at ${scale * 100}%', (
        tester,
      ) async {
        setSize(tester, size, scale: scale);
        await open(tester, longNames);

        expect(tester.takeException(), isNull);
        final name = tester.widget<Text>(
          find.text('María de los Ángeles Fernández-Villaverde'),
        );
        expect(name.maxLines, 1);
        expect(
          find.byTooltip('María de los Ángeles Fernández-Villaverde'),
          findsOneWidget,
        );

        await tester.pumpWidget(const SizedBox());
      });
    }
  }

  testWidgets('in landscape the clock sits between red and blue', (
    tester,
  ) async {
    setSize(tester, layouts['landscape phone']!);
    await open(tester, longNames);

    double x(Finder f) => tester.getCenter(f).dx;
    expect(x(find.text('Red')), lessThan(x(find.text('Stop'))));
    expect(x(find.text('Stop')), lessThan(x(find.text('Blue'))));
    expect(
      tester.getCenter(find.text('2:00')).dy,
      lessThan(tester.getCenter(find.text('Stop')).dy),
    );

    await tester.pumpWidget(const SizedBox());
  });

  for (final MapEntry(key: device, value: size) in sizes.entries) {
    testWidgets('nothing scores before the clock first starts on $device', (
      tester,
    ) async {
      setSize(tester, size);
      FilledButton point() => tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, '+1').first,
      );
      OutlinedButton warnings() => tester.widget<OutlinedButton>(
        find.descendant(of: flag(0), matching: find.byType(OutlinedButton)),
      );

      // Before the start each corner says it is ready; no buttons yet (Raul's design).
      await open(tester, matchView());
      expect(find.text('+1'), findsNothing);
      expect(find.text('Ready'), findsNothing);
      expect(find.text('Call both to the mat'), findsOneWidget);

      // Started once and stopped again: scoring is allowed.
      await tester.pumpWidget(const SizedBox());
      await open(tester, matchView(status: MatchStatus.inProgress));
      expect(point().onPressed, isNotNull);
      expect(warnings().onPressed, isNotNull);

      await tester.pumpWidget(const SizedBox());
    });
  }

  for (final MapEntry(key: device, value: size) in sizes.entries) {
    testWidgets('undo says what it undoes and confirms it on $device', (
      tester,
    ) async {
      setSize(tester, size);
      final (repository, _) = await open(
        tester,
        matchView(status: MatchStatus.inProgress, redPoints: 1, canUndo: true),
      );

      final undo = undoButton();
      expect(undo, findsOneWidget);
      expect(find.text('Last: +1, Ana'), findsOneWidget);
      // Said as what it does, not as the point it takes back (a screen reader heard «+1 Red»).
      expect(find.bySemanticsLabel('Undo +1 Red · 0:05'), findsOneWidget);
      expect(tester.getSize(undo).height, greaterThanOrEqualTo(48));

      repository.next = matchView(status: MatchStatus.inProgress);
      await tester.tap(undo);
      await settle(tester);

      expect(repository.sent.single.$1, MatchAction.undo);
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.text('Undone: +1 Red'), findsOneWidget);
      expect(tester.widget<OutlinedButton>(undoButton()).onPressed, isNull);
      await tester.pump(const Duration(seconds: 4));
      await settle(tester);
      expect(find.text('Undone: +1 Red'), findsNothing);

      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets('a warning undo names the warning and the corner', (
    tester,
  ) async {
    setSize(tester, sizes['tablet']!);
    final view = matchView(status: MatchStatus.inProgress);
    await open(
      tester,
      MatchView(
        id: view.id,
        matId: view.matId,
        matNumber: view.matNumber,
        groupNumber: view.groupNumber,
        status: view.status,
        length: view.length,
        pointsLimit: view.pointsLimit,
        remaining: view.remaining,
        running: false,
        red: view.red,
        blue: view.blue,
        timeline: [
          ...view.timeline,
          TimelineEntry(
            action: MatchAction.warning,
            side: Side.blue,
            reason: 'x',
            at: DateTime(2027, 3, 10, 10, 1),
            clock: const Duration(seconds: 30),
            automatic: false,
            undone: false,
            gaveRivalPoint: false,
          ),
        ],
      ),
    );

    expect(find.text('Last: Blue warning'), findsOneWidget);
    expect(find.bySemanticsLabel('Undo Blue warning · 0:30'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the last ten seconds show in the warning colour', (
    tester,
  ) async {
    setSize(tester, sizes['phone']!);
    await open(
      tester,
      matchView(
        status: MatchStatus.inProgress,
        remaining: const Duration(seconds: 8),
      ),
    );

    final clock = tester.widget<Text>(find.text('0:08'));
    final colors = BracketyColors.of(tester.element(find.text('0:08')));
    expect(clock.style?.color, colors.warning);

    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('stop is strong and unlike start', (tester) async {
    setSize(tester, sizes['phone']!);
    final (repository, _) = await open(
      tester,
      played([(MatchAction.stop, null)]),
    );
    // Filled to go on, outlined to stop: the button also says whether the clock runs.
    expect(find.widgetWithText(FilledButton, 'Resume'), findsOneWidget);

    repository.next = matchView(status: MatchStatus.inProgress, running: true);
    await tester.tap(find.text('Resume'));
    await settle(tester);

    expect(find.widgetWithText(OutlinedButton, 'Stop'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Stop'), findsNothing);

    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the disqualification sits apart, dashed', (tester) async {
    setSize(tester, sizes['tablet']!);
    await open(tester, matchView(status: MatchStatus.inProgress));

    await tester.tap(flag(0));
    await settle(tester);
    expect(
      find.ancestor(
        of: find.text('Disqualify Ana Prueba…'),
        matching: find.byType(DashedBorder),
      ),
      findsOneWidget,
    );

    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('screen readers tell the corners apart and hear each name once', (
    tester,
  ) async {
    setSize(tester, sizes['phone']!);
    await open(tester, matchView(status: MatchStatus.inProgress));

    expect(find.bySemanticsLabel('+1 Red'), findsOneWidget);
    expect(find.bySemanticsLabel('+1 Blue'), findsOneWidget);
    expect(find.byTooltip('Warnings of Red: 0 warnings'), findsOneWidget);
    expect(find.byTooltip('Warnings of Blue: 0 warnings'), findsOneWidget);
    expect(
      find.bySemanticsLabel(RegExp('Ana Prueba.*Ana Prueba')),
      findsNothing,
    );

    await tester.pumpWidget(const SizedBox());
  });

  for (final MapEntry(key: device, value: size) in layouts.entries) {
    testWidgets('a finished match marks the winner on $device', (tester) async {
      setSize(tester, size, scale: 2);
      await open(
        tester,
        matchView(
          status: MatchStatus.finished,
          red: corner('Ana Prueba', points: 15),
        ),
      );

      expect(find.text('Wins'), findsOneWidget);
      expect(find.text('Red'), findsOneWidget);
      expect(find.text('Blue'), findsOneWidget);
      expect(find.text('15'), findsOneWidget);
      expect(find.text('Ana wins on points, 15 to 0'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets('the screen stays on while the scoreboard is open', (
    tester,
  ) async {
    final calls = <bool>[];
    final original = KeepScreenOn.toggle;
    KeepScreenOn.toggle = calls.add;
    addTearDown(() => KeepScreenOn.toggle = original);

    await open(tester, matchView());
    expect(calls, [true]);

    await tester.pumpWidget(const SizedBox());
    expect(calls, [true, false]);
  });

  // Grappling's rules (FELODA): the buttons, the finish and the extra time come from them.
  const grappling = Scoring(
    actions: [
      ScoringAction(value: 1, label: 'Salida o ataque'),
      ScoringAction(value: 2, label: 'Derribo'),
      ScoringAction(value: 3, label: 'Montada lateral'),
      ScoringAction(value: 4, label: 'Montada o espalda'),
    ],
    warningPoints: [1],
    warningsToDisqualify: 4,
    superiorityGap: 15,
    pointsAfterTime: false,
    disqualificationScores: false,
    oneHandWarnings: false,
    finishes: ['Sumisión'],
    tiebreaks: [
      Tiebreak.bestAction,
      Tiebreak.fewerWarnings,
      Tiebreak.extraTime,
    ],
  );

  // 2-2 with one 2 each and no warnings, the 2 minutes long over: only the extra time decides.
  MatchView tiedAtTheEnd() {
    final start = DateTime(2027, 3, 10, 9, 57);
    OfflineOp op(int i, MatchAction action, {Side? side, int points = 1}) =>
        OfflineOp(
          opId: 'op$i',
          matchId: 'm1',
          action: action,
          side: side,
          points: points,
          at: start.add(Duration(seconds: i * 10)),
          knownEvents: i,
        );
    return LocalMatch.project(
      matchView(
        status: MatchStatus.inProgress,
        scoring: grappling,
        started: false,
      ),
      [
        op(0, MatchAction.start),
        op(1, MatchAction.point, side: Side.red, points: 2),
        op(2, MatchAction.point, side: Side.blue, points: 2),
      ],
      DateTime(2027, 3, 10, 10, 0, 30),
    ).view;
  }

  for (final MapEntry(key: device, value: size) in sizes.entries) {
    testWidgets('the sport gives each value its button on $device', (
      tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final (repository, _) = await open(
        tester,
        matchView(status: MatchStatus.inProgress, scoring: grappling),
      );

      for (final value in ['+1', '+2', '+3', '+4']) {
        expect(find.text(value), findsNWidgets(2));
      }
      await tester.tap(find.text('+4').first);
      await settle(tester);

      expect(repository.sent.last, (
        MatchAction.point,
        Side.red,
        'Montada o espalda',
      ));
      expect(repository.sentPoints.last, 4);
      expect(find.text('4'), findsWidgets);
      // The foot says what it was; undo, the value it takes back and why it was scored.
      expect(find.text('Last: +4 Montada o espalda, Ana'), findsOneWidget);
      expect(
        find.bySemanticsLabel(RegExp(r'^Undo \+4 Montada o espalda, Red · ')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const SizedBox());
    });

    testWidgets(
      'a tie no tiebreak settles asks who won the extra time on $device',
      (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final (repository, _) = await open(tester, tiedAtTheEnd());

        expect(find.text('with the extra time'), findsNWidgets(2));
        expect(find.text('Tie: the extra time decides'), findsOneWidget);
        expect(find.text('+4'), findsNothing);
        await tester.tap(find.bySemanticsLabel('Blue won the extra time'));
        await settle(tester);
        await tester.tap(find.text('Give the win'));
        await settle(tester);

        expect(repository.sent.last, (MatchAction.extraTime, Side.blue, null));
        expect(tester.takeException(), isNull);

        await tester.pumpWidget(const SizedBox());
      },
    );
  }

  testWidgets(
    'a submission has its own button, is confirmed, and ends the match',
    (tester) async {
      final (repository, _) = await open(
        tester,
        matchView(status: MatchStatus.inProgress, scoring: grappling),
      );

      await tester.tap(find.bySemanticsLabel('Sumisión: Red'));
      await settle(tester);
      expect(find.text('Sumisión?'), findsOneWidget);
      await tester.tap(find.text('Give the win'));
      await settle(tester);

      expect(repository.sent.single, (
        MatchAction.submission,
        Side.red,
        'Sumisión',
      ));
    },
  );

  // GR-1: each +N with its −N in sight; the flag holds only warnings and the disqualification.
  for (final MapEntry(key: device, value: size) in layouts.entries) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('every value has its pair and the flag only warns on $device '
          'with text at ${scale * 100}%', (tester) async {
        setSize(tester, size, scale: scale);
        await open(
          tester,
          matchView(status: MatchStatus.inProgress, scoring: grappling),
        );

        for (final value in ['+1', '+2', '+3', '+4', '−1', '−2', '−3', '−4']) {
          expect(find.text(value), findsNWidgets(2));
        }
        // Short corners (phones) show only its trophy; it still says its name.
        expect(find.bySemanticsLabel('Sumisión: Red'), findsOneWidget);
        expect(find.bySemanticsLabel('Sumisión: Blue'), findsOneWidget);
        expect(tester.takeException(), isNull);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

        await tester.tap(flag(0));
        await settle(tester);
        expect(find.text('Other reason…'), findsOneWidget);
        expect(find.text('Disqualify Ana Prueba…'), findsOneWidget);
        final sheet = find.byType(BottomSheet);
        for (final gone in ['Sumisión', 'Take']) {
          expect(
            find.descendant(of: sheet, matching: find.textContaining(gone)),
            findsNothing,
          );
        }

        await tester.pumpWidget(const SizedBox());
      });
    }
  }

  // Each point says why (Raul, 2026-12-08): a value with several actions always asks which,
  // centred on a wide screen and from the bottom on a phone; what was chosen shows under the name.
  for (final (device, size, asked) in [
    ('phone', sizes['phone']!, BottomSheet),
    ('desktop', sizes['desktop']!, Dialog),
  ]) {
    testWidgets('the mat manager says why each point was scored on $device', (
      tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final split = Scoring(
        actions: const [
          ScoringAction(value: 1, label: 'Salida'),
          ScoringAction(value: 4, label: 'Montada'),
          ScoringAction(value: 4, label: 'Espalda'),
        ],
        warningPoints: grappling.warningPoints,
        warningsToDisqualify: grappling.warningsToDisqualify,
        superiorityGap: grappling.superiorityGap,
        pointsAfterTime: false,
        disqualificationScores: false,
        oneHandWarnings: false,
        finishes: grappling.finishes,
        tiebreaks: grappling.tiebreaks,
      );
      final (repository, _) = await open(
        tester,
        matchView(status: MatchStatus.inProgress, scoring: split),
      );

      await tester.tap(find.text('+4').first);
      await settle(tester);
      expect(find.byType(asked), findsOneWidget);
      expect(find.textContaining(': what did they do?'), findsOneWidget);
      await tester.tap(find.text('Espalda'));
      await settle(tester);

      expect(repository.sent.last, (MatchAction.point, Side.red, 'Espalda'));
      expect(find.text('Last: +4 Espalda, Ana'), findsOneWidget);
      // A value with one action is saved with it at once.
      await tester.tap(find.text('+1').first);
      await settle(tester);
      expect(find.byType(asked), findsNothing);
      expect(repository.sent.last, (MatchAction.point, Side.red, 'Salida'));
      if (device == 'desktop') {
        expect(find.text('+4 Espalda'), findsOneWidget);
        expect(find.text('+1 Salida'), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets('a value is taken back with its own −N', (tester) async {
    final (repository, _) = await open(
      tester,
      matchView(status: MatchStatus.inProgress, scoring: grappling),
    );
    await tester.tap(find.text('+3').first);
    await settle(tester);

    // Only what Red has can be taken back; a correction, so outlined, quieter than +N.
    Finder minus(String label) => find.ancestor(
      of: find.bySemanticsLabel(label),
      matching: find.byType(OutlinedButton),
    );
    expect(
      tester.widget<OutlinedButton>(minus('Take 4 points from Red')).enabled,
      isFalse,
    );
    expect(
      tester.widget<OutlinedButton>(minus('Take 3 points from Blue')).enabled,
      isFalse,
    );
    await tester.tap(minus('Take 3 points from Red'));
    await settle(tester);

    expect(repository.sent.last, (MatchAction.pointRemoved, Side.red, null));
    expect(repository.sentPoints.last, 3);
  });
  // On short screens only the buttons showed (Raul, 2026-12-18): the name and the score keep
  // their room, also with four values and the text at 200 %.
  for (final (device, size, text) in [
    ('a small phone', const Size(360, 640), 1.0),
    ('a phone on its side', const Size(640, 360), 1.0),
    ('a phone with large text', const Size(360, 800), 2.0),
  ]) {
    testWidgets('the name and the score stay visible on $device', (
      tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = text;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await open(
        tester,
        matchView(status: MatchStatus.inProgress, scoring: grappling),
      );

      for (final name in ['Ana Prueba', 'Bea Prueba']) {
        expect(tester.getRect(find.text(name)).height, greaterThan(8));
      }
      for (final score in find.text('0').evaluate()) {
        expect(
          tester.getRect(find.byWidget(score.widget)).height,
          greaterThan(30),
        );
      }
      expect(find.text('+4'), findsNWidgets(2));
    });
  }

  for (final MapEntry(key: device, value: size) in sizes.entries) {
    testWidgets('in a blocked event the match is only looked at on $device', (
      tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final (repository, _) = await open(
        tester,
        matchView(status: MatchStatus.inProgress, running: true),
        blocked: true,
      );

      expect(find.textContaining('Event blocked.'), findsOneWidget);
      expect(find.text('Ana Prueba'), findsOneWidget);
      for (final gone in ['Start', 'Stop', '+1', 'Undo', 'Finish']) {
        expect(find.text(gone), findsNothing, reason: gone);
      }
      expect(repository.sent, isEmpty);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  }
}
