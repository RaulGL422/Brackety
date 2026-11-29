import 'package:brackety/core/keep_screen_on.dart';
import 'package:brackety/features/match/data/mat_board.dart';
import 'package:brackety/features/match/data/match_view.dart';
import 'package:brackety/features/match/data/offline_op.dart';
import 'package:brackety/features/match/data/scoreboard_repository.dart';
import 'package:brackety/features/match/data/scoring.dart';
import 'package:brackety/features/offline/data/local_match.dart';
import 'package:brackety/features/scoreboard/state/bell.dart';
import 'package:brackety/features/scoreboard/ui/corner_buttons.dart';
import 'package:brackety/features/scoreboard/ui/scoreboard_screen.dart';
import 'package:brackety/l10n/gen/app_localizations.dart';
import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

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
    MatchView view,
  ) async {
    final repository = FakeScoreboardRepository(view);
    final bell = FakeBell();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...quietQueueOverrides(),
          scoreboardRepositoryProvider.overrideWithValue(repository),
          bellProvider.overrideWithValue(bell),
        ],
        child: MaterialApp(
          builder: (_, child) => ToastHost(child: child!),
          theme: lightTheme(),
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
    return (repository, bell);
  }

  for (final MapEntry(key: device, value: size) in sizes.entries) {
    testWidgets('the referee starts the clock and scores on $device', (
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
          await tester.tap(
            find.byType(PopupMenuButton<CornerChoice>).at(corner),
          );
          await settle(tester);
          await tester.tap(find.text('Warning'));
          await settle(tester);
        }

        await warn(0);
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

    await tester.tap(find.byType(PopupMenuButton<CornerChoice>).first);
    await settle(tester);
    await tester.tap(find.text('Disqualification'));
    await settle(tester);
    await tester.tap(
      find.widgetWithText(OutlinedButton, 'Conducta antideportiva'),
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

    await tester.tap(find.byType(PopupMenuButton<CornerChoice>).first);
    await settle(tester);
    expect(find.text('Warning for hitting with one hand'), findsOneWidget);
    await tester.tap(find.text('Warning'));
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

    expect(find.text('Ended on points'), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, '+1').first)
          .onPressed,
      isNull,
    );

    repository.next = matchView(status: MatchStatus.finished, redPoints: 15);
    await tester.tap(find.text('Finish\nmatch'));
    await settle(tester);

    expect(repository.sent.single.$1, MatchAction.finish);
    expect(find.text('Match finished'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
  });

  for (final MapEntry(key: device, value: size) in sizes.entries) {
    testWidgets(
      'at 0:00 the last point still counts but no warning on $device',
      (tester) async {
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

        final menu = tester.widget<PopupMenuButton<CornerChoice>>(
          find.byType(PopupMenuButton<CornerChoice>).first,
        );
        expect(menu.enabled, isFalse);
        await tester.tap(find.widgetWithText(FilledButton, '+1').last);
        await settle(tester);

        expect(repository.sent.single.$1, MatchAction.point);
        expect(repository.sent.single.$2, Side.blue);
        expect(tester.takeException(), isNull);

        await tester.pumpWidget(const SizedBox());
      },
    );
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

  Finder undoButton(String label) => find.ancestor(
    of: find.text(label),
    matching: find.byWidgetPredicate((w) => w is FilledButton),
  );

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
      PopupMenuButton<CornerChoice> menu() =>
          tester.widget<PopupMenuButton<CornerChoice>>(
            find.byType(PopupMenuButton<CornerChoice>).first,
          );

      await open(tester, matchView());
      expect(point().onPressed, isNull);
      expect(menu().enabled, isFalse);

      // Started once and stopped again: scoring is allowed.
      await tester.pumpWidget(const SizedBox());
      await open(tester, matchView(status: MatchStatus.inProgress));
      expect(point().onPressed, isNotNull);
      expect(menu().enabled, isTrue);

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

      final undo = undoButton('+1 Red · 0:05');
      expect(undo, findsOneWidget);
      expect(tester.getSize(undo).height, greaterThanOrEqualTo(48));

      repository.next = matchView(status: MatchStatus.inProgress);
      await tester.tap(undo);
      await settle(tester);

      expect(repository.sent.single.$1, MatchAction.undo);
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.text('Undone: +1 Red'), findsOneWidget);
      expect(undoButton('Undo'), findsOneWidget);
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

    expect(find.text('Blue warning · 0:30'), findsOneWidget);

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
    Color? background(String label) => tester
        .widget<FilledButton>(
          find.ancestor(
            of: find.text(label),
            matching: find.byWidgetPredicate((w) => w is FilledButton),
          ),
        )
        .style
        ?.backgroundColor
        ?.resolve({});
    final scheme = Theme.of(tester.element(find.text('Resume'))).colorScheme;
    final start = background('Resume');

    repository.next = matchView(status: MatchStatus.inProgress, running: true);
    await tester.tap(find.text('Resume'));
    await settle(tester);

    expect(background('Stop'), Colors.transparent);
    expect(start, scheme.primary);
    expect(background('Stop'), isNot(start));

    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('disqualification is in the error colour', (tester) async {
    setSize(tester, sizes['tablet']!);
    await open(tester, matchView(status: MatchStatus.inProgress));

    await tester.tap(find.byType(PopupMenuButton<CornerChoice>).first);
    await settle(tester);
    final label = find.text('Disqualification');
    final item = tester.widget<ListTile>(
      find.ancestor(of: label, matching: find.byType(ListTile)),
    );
    final scheme = Theme.of(tester.element(label)).colorScheme;
    expect(item.textColor, scheme.error);
    expect(item.iconColor, scheme.error);

    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('screen readers tell the corners apart and hear each name once', (
    tester,
  ) async {
    setSize(tester, sizes['phone']!);
    await open(tester, matchView(status: MatchStatus.inProgress));

    expect(find.bySemanticsLabel('+1 Red'), findsOneWidget);
    expect(find.bySemanticsLabel('+1 Blue'), findsOneWidget);
    expect(find.byTooltip('Warnings: Red'), findsOneWidget);
    expect(find.byTooltip('Warnings: Blue'), findsOneWidget);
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

      expect(find.text('Red · Winner'), findsOneWidget);
      expect(find.text('Blue'), findsOneWidget);
      expect(find.text('15'), findsOneWidget);
      expect(find.byIcon(Icons.emoji_events), findsOneWidget);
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
      // Undo says the value it takes back.
      expect(find.textContaining('+4 Red'), findsWidgets);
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

        expect(find.text('Won the extra time'), findsNWidgets(2));
        expect(find.text('+4'), findsNothing);
        await tester.tap(find.text('Won the extra time').last);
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

        await tester.tap(find.byTooltip('Warnings: Red'));
        await settle(tester);
        expect(find.text('Warning'), findsOneWidget);
        expect(find.text('Disqualification'), findsOneWidget);
        final items = find.byType(PopupMenuItem<CornerChoice>);
        for (final gone in ['Sumisión', 'Take']) {
          expect(
            find.descendant(of: items, matching: find.textContaining(gone)),
            findsNothing,
          );
        }

        await tester.pumpWidget(const SizedBox());
      });
    }
  }

  testWidgets('a value is taken back with its own −N', (tester) async {
    final (repository, _) = await open(
      tester,
      matchView(status: MatchStatus.inProgress, scoring: grappling),
    );
    await tester.tap(find.text('+3').first);
    await settle(tester);

    // Only what Red has can be taken back.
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
}
