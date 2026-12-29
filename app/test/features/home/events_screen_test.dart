import 'package:brackety/features/appearance/data/device_prefs.dart';
import 'package:brackety/features/appearance/state/device_prefs_provider.dart';
import 'package:brackety/features/auth/state/auth_providers.dart';
import 'package:brackety/features/events/data/my_event.dart';
import 'package:brackety/features/events/state/events_providers.dart';
import 'package:brackety/features/home/data/league_overview.dart';
import 'package:brackety/features/home/ui/events_screen.dart';
import 'package:brackety/features/setup/data/setup_repository.dart';
import 'package:brackety/l10n/gen/app_localizations.dart';
import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../support/fakes.dart';

const _sizes = {
  'phone': Size(360, 800),
  'tablet': Size(800, 1280),
  'desktop': Size(1440, 900),
};

/// Phase [number] of a six-phase league, in [state].
MyEvent _phase(
  int number,
  PhaseState state, {
  Set<EventRole> roles = const {EventRole.club},
  Set<EventPermission> permissions = const {...EventPermission.values},
}) => MyEvent(
  id: 'p$number',
  name: 'Liga Yoseikan · Fase $number',
  date: DateTime(2026, 9, 1).add(Duration(days: 28 * number)),
  roles: roles,
  permissions: permissions,
  leagueId: 'l1',
  leagueName: 'Liga Yoseikan',
  phaseNumber: number,
  phaseState: state,
);

/// A standalone event: a competition, a league of one phase on the inside.
MyEvent _single(
  String id,
  String name,
  DateTime date,
  PhaseState state, {
  Set<EventRole> roles = const {EventRole.club},
  Set<EventPermission> permissions = const {...EventPermission.values},
  int? mat,
}) => MyEvent(
  id: id,
  name: name,
  date: date,
  roles: roles,
  permissions: permissions,
  isCompetition: true,
  matId: mat == null ? null : 'm$mat',
  matNumber: mat,
  phaseState: state,
);

/// A club with a six-phase league on its fourth phase, an event to come and four finished.
final _clubEvents = [
  for (var n = 1; n <= 6; n++)
    _phase(
      n,
      n < 4
          ? PhaseState.finished
          : n == 4
          ? PhaseState.inProgress
          : PhaseState.notStarted,
    ),
  _single(
    'g1',
    'Open de Grappling',
    DateTime(2026, 12, 20),
    PhaseState.notStarted,
  ),
  for (var i = 1; i <= 4; i++)
    _single('f$i', 'Copa $i', DateTime(2026, 6, i), PhaseState.finished),
];

/// Phase 2 of a league, played: [planned] phases in all, or the club never said.
MyEvent _played({
  int? planned,
  bool closed = false,
  Set<EventRole> roles = const {EventRole.club},
}) => MyEvent(
  id: 'p2',
  name: 'Liga Yoseikan · Fase 2',
  date: DateTime(2026, 11, 1),
  roles: roles,
  permissions: const {...EventPermission.values},
  leagueId: 'l1',
  leagueName: 'Liga Yoseikan',
  phaseNumber: 2,
  phaseState: PhaseState.finished,
  plannedPhases: planned,
  leagueClosed: closed,
);

void main() {
  // docs/producto/asistente-eventos.md: a league waits between phases until its club closes it.
  group('between phases', () {
    test('a club league with phases to come waits for the next', () {
      final planned = LeagueOverview([_played(planned: 4)]);
      expect(
        (planned.stage, planned.asksWhetherItGoesOn),
        (LeagueStage.between, false),
      );
      final open = LeagueOverview([_played()]);
      expect(
        (open.stage, open.asksWhetherItGoesOn),
        (LeagueStage.between, true),
      );
    });

    test('its last phase played, closed or seen by a helper: finished', () {
      for (final league in [
        _played(planned: 2),
        _played(closed: true),
        _played(roles: const {EventRole.grouper}),
      ]) {
        expect(LeagueOverview([league]).stage, LeagueStage.finished);
      }
    });
  });

  Future<void> pump(
    WidgetTester tester,
    List<MyEvent> events, {
    Size size = const Size(360, 800),
    bool organizer = true,
    DateTime? today,
    DevicePrefs prefs = const DevicePrefs(),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    Widget page(String text) => Scaffold(body: Text(text));
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => const EventsScreen()),
        GoRoute(
          path: '/events/:id/club',
          builder: (_, s) => page('Panel ${s.pathParameters['id']}'),
        ),
        GoRoute(
          path: '/events/:id/categories',
          builder: (_, s) => page('Groups ${s.pathParameters['id']}'),
        ),
        GoRoute(
          path: '/mats/:id',
          builder: (_, s) => page('Mat ${s.pathParameters['id']}'),
        ),
        GoRoute(
          path: '/events/:id/mat/:mat',
          builder: (_, s) => page(
            'Event ${s.pathParameters['id']} on ${s.pathParameters['mat']}',
          ),
        ),
        GoRoute(
          path: '/leagues/:id',
          builder: (_, s) => page('League ${s.pathParameters['id']}'),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          myEventsProvider.overrideWith((ref) async => events),
          draftsProvider.overrideWith((ref) async => const []),
          accountOverride(organizer ? clubAccount : testAccount()),
          savedDevicePrefsProvider.overrideWithValue(prefs),
          todayProvider.overrideWithValue(today ?? DateTime(2026, 11, 26)),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          theme: lightTheme(),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...coreLocalizationsDelegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text(text).first);
    await tester.pumpAndSettle();
  }

  group('sections', () {
    test('a league goes where its phase that matters now is', () {
      final sections = overviewOf(_clubEvents);

      expect(sections.live.single.featured.id, 'p4');
      expect(sections.upcoming.single.featured.id, 'g1');
      // The finished, latest first.
      expect(sections.finished.map((l) => l.featured.id), [
        'f4',
        'f3',
        'f2',
        'f1',
      ]);
    });

    test('a league with no phase started waits for its first', () {
      final league = LeagueOverview([
        _phase(2, PhaseState.notStarted),
        _phase(1, PhaseState.notStarted),
      ]);

      expect((league.stage, league.featured.id), (LeagueStage.upcoming, 'p1'));
    });

    test('a mat manager mat opens only while the phase is on', () {
      MyEvent matManager(PhaseState state) => _single(
        'r',
        'Open',
        DateTime(2026, 12, 20),
        state,
        roles: {EventRole.matManager},
        permissions: {EventPermission.ownMat},
        mat: 2,
      );

      expect(tasksOf(matManager(PhaseState.notStarted)), isEmpty);
      expect(tasksOf(matManager(PhaseState.inProgress)), [EventTask.mat]);
    });

    // The helper at the medal table: only the podiums, before and during the day.
    test('a helper for the medals opens only the podiums', () {
      final medals = _single(
        'm',
        'Trofeo',
        DateTime(2026, 12, 20),
        PhaseState.inProgress,
        roles: {EventRole.grouper},
        permissions: {EventPermission.podiums},
      );

      expect(tasksOf(medals), [EventTask.podiums]);
      expect(taskRoute(medals, EventTask.podiums), '/events/m/podiums');
    });
  });

  for (final MapEntry(key: device, value: size) in _sizes.entries) {
    testWidgets('the club sees now, next and finished on $device', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pump(tester, _clubEvents, size: size);

      expect(
        tester.getTopLeft(find.text('On now').first).dy,
        lessThan(tester.getTopLeft(find.text('Coming up')).dy),
      );
      expect(find.text('Liga Yoseikan'), findsOneWidget);
      expect(find.text('Phase 4 of 6'), findsOneWidget);
      expect(find.text('Open phase 4'), findsOneWidget);
      expect(find.text('Prepare the event'), findsOneWidget);
      expect(find.text('New event'), findsOneWidget);
      // Three finished in view, the fourth on demand.
      await tester.scrollUntilVisible(
        find.text('See all 4 finished'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Copa 1'), findsNothing);
      expect(tester.takeException(), isNull);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      handle.dispose();
    });
  }

  for (final MapEntry(key: device, value: size) in _sizes.entries) {
    testWidgets('a league without a count asks whether it goes on on $device', (
      tester,
    ) async {
      await pump(tester, [_played()], size: size);

      expect(find.text('Does the league go on?'), findsOneWidget);
      expect(find.text('Yes, prepare phase 3'), findsOneWidget);
      expect(find.text('No, close the league'), findsOneWidget);
      expect(find.text('Finished'), findsNothing);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('text at 200 % fits my events on a phone', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pump(tester, _clubEvents);

    await tester.scrollUntilVisible(
      find.text('See all 4 finished'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('the phases scroll sideways and each opens its own', (
    tester,
  ) async {
    await pump(tester, _clubEvents);

    // The current phase starts in view; the others are a swipe away.
    expect(find.text('Phase 4'), findsOneWidget);
    await tester.drag(find.text('Phase 4'), const Offset(300, 0));
    await tester.pumpAndSettle();
    await tapText(tester, 'Phase 1');

    expect(find.text('Panel p1'), findsOneWidget);
  });

  testWidgets('the club reaches the whole league from its card', (
    tester,
  ) async {
    await pump(tester, _clubEvents);

    await tapText(tester, 'See the league and its phases');

    expect(find.text('League p4'), findsOneWidget);
  });

  testWidgets('a league with only its first phase is still a league (TN-1)', (
    tester,
  ) async {
    await pump(tester, [_phase(1, PhaseState.inProgress)]);

    expect(find.text('Open phase 1'), findsOneWidget);
    await tapText(tester, 'See the league and its phases');
    expect(find.text('League p1'), findsOneWidget);
  });

  testWidgets('a competition never talks of phases (TN-1)', (tester) async {
    await pump(tester, [
      _single('t1', 'Open', DateTime(2026, 12, 20), PhaseState.inProgress),
    ], today: DateTime(2026, 12, 20, 9));

    expect(find.text('Open the event'), findsOneWidget);
    expect(find.text('See the league and its phases'), findsNothing);
    expect(find.textContaining('phase'), findsNothing);
  });

  testWidgets('a finished list shows three and the rest on demand', (
    tester,
  ) async {
    await pump(tester, _clubEvents);

    await tapText(tester, 'See all 4 finished');

    expect(find.text('Copa 1'), findsOneWidget);
    expect(find.text('See fewer'), findsOneWidget);
  });

  testWidgets('a helper with several tasks enters the event and picks one', (
    tester,
  ) async {
    await pump(tester, [
      _single(
        'h1',
        'Open de Grappling',
        DateTime(2026, 12, 20),
        PhaseState.inProgress,
        roles: {EventRole.grouper},
        permissions: {EventPermission.groups, EventPermission.control},
      ),
    ], organizer: false);

    expect(find.text('Your tasks'), findsOneWidget);
    expect(find.text('Event panel'), findsOneWidget);
    expect(find.text('New event'), findsNothing);

    await tapText(tester, 'Enter the event');
    expect(find.text('What do you want to open?'), findsOneWidget);
    // The sheet's own entry, over the card's label of the same task.
    await tester.tap(find.text('Make groups').last);
    await tester.pumpAndSettle();

    expect(find.text('Groups h1'), findsOneWidget);
  });

  testWidgets('a helper whose task is not decided sees just that', (
    tester,
  ) async {
    await pump(tester, [
      _single(
        'h2',
        'Trofeo Ciudad de Málaga',
        DateTime(2027, 3, 14),
        PhaseState.notStarted,
        roles: {EventRole.grouper},
        permissions: const {},
      ),
    ], organizer: false);

    expect(find.text('Not decided yet'), findsOneWidget);
    expect(find.byType(FilledButton), findsNothing);
    expect(find.textContaining('Mat'), findsNothing);
  });

  MyEvent matManager(PhaseState state) => _single(
    'r1',
    'Open de Grappling',
    DateTime(2026, 12, 20),
    state,
    roles: {EventRole.matManager},
    permissions: {EventPermission.ownMat},
    mat: 2,
  );

  testWidgets('a mat manager mat waits for the phase to start', (tester) async {
    await pump(tester, [matManager(PhaseState.notStarted)], organizer: false);

    expect(find.text('Opens when the club starts it'), findsOneWidget);
    expect(find.byType(FilledButton), findsNothing);
  });

  // Who may start the event enters to start it (the start bar is in groups and the panel).
  testWidgets('before the start a helper who may start it is not locked', (
    tester,
  ) async {
    await pump(tester, [
      _single(
        'h5',
        'Open de Grappling',
        DateTime(2026, 12, 20),
        PhaseState.notStarted,
        roles: {EventRole.grouper},
        permissions: {EventPermission.phase, EventPermission.groups},
      ),
    ], organizer: false);

    // One task: the same words as any event, straight into it.
    expect(find.text('Enter the event'), findsOneWidget);
    expect(find.text('Opens when the club starts it'), findsNothing);
  });

  // docs/producto/montar-evento.md: before the start only what prepares the day opens.
  testWidgets(
    'before the start a helper only opens entries, measures and teams',
    (tester) async {
      await pump(tester, [
        _single(
          'h3',
          'Open de Grappling',
          DateTime(2026, 12, 20),
          PhaseState.notStarted,
          roles: {EventRole.grouper},
          permissions: {
            EventPermission.groups,
            EventPermission.control,
            EventPermission.participants,
          },
        ),
        _single(
          'h4',
          'Trofeo de Navidad',
          DateTime(2026, 12, 21),
          PhaseState.notStarted,
          roles: {EventRole.grouper},
          permissions: {EventPermission.groups, EventPermission.podiums},
        ),
      ], organizer: false);

      // Entries open; groups, control and podiums wait for the club.
      expect(find.text('Enter the event'), findsOneWidget);
      expect(find.text('Make groups'), findsNothing);
      expect(find.text('Opens when the club starts it'), findsOneWidget);
    },
  );

  testWidgets('a mat manager opens the event, with their mat inside (TN-3)', (
    tester,
  ) async {
    await pump(tester, [matManager(PhaseState.inProgress)], organizer: false);

    expect(find.text('Open my mat 2'), findsNothing);
    await tapText(tester, 'Open the event');

    expect(find.text('Event r1 on m2'), findsOneWidget);
  });

  testWidgets(
    'a mat manager with more tasks opens the event too, not a chooser',
    (tester) async {
      await pump(tester, [
        _single(
          'h3',
          'Open de Grappling',
          DateTime(2026, 12, 20),
          PhaseState.inProgress,
          roles: {EventRole.grouper, EventRole.matManager},
          permissions: {EventPermission.groups, EventPermission.ownMat},
          mat: 2,
        ),
      ], organizer: false);

      await tapText(tester, 'Open the event');

      expect(find.text('Event h3 on m2'), findsOneWidget);
    },
  );

  testWidgets('with no events an organizer is offered to create one', (
    tester,
  ) async {
    await pump(tester, const []);

    expect(find.text('Create your first event'), findsOneWidget);
  });

  testWidgets('with no events a helper is told how events arrive', (
    tester,
  ) async {
    await pump(tester, const [], organizer: false);

    expect(find.text('Create your first event'), findsNothing);
    expect(
      find.textContaining('When a club adds you to a league'),
      findsOneWidget,
    );
  });

  testWidgets('a club event due today says it is today', (tester) async {
    await pump(tester, [
      _single(
        't1',
        'Open de Grappling',
        DateTime(2026, 12, 20),
        PhaseState.notStarted,
      ),
    ], today: DateTime(2026, 12, 20, 9));

    expect(find.textContaining('It is today.'), findsOneWidget);
    expect(find.textContaining('It starts on'), findsNothing);
  });

  testWidgets('each card says whether it is a league or a competition', (
    tester,
  ) async {
    await pump(tester, [
      _phase(1, PhaseState.inProgress),
      _single(
        't1',
        'Open de Grappling',
        DateTime(2026, 12, 20),
        PhaseState.notStarted,
      ),
    ], today: DateTime(2026, 11, 30, 9));

    expect(find.text('League', skipOffstage: false), findsOneWidget);
    expect(find.text('Competition', skipOffstage: false), findsOneWidget);
  });

  testWidgets('a device can show every finished event or none', (tester) async {
    await pump(
      tester,
      _clubEvents,
      prefs: const DevicePrefs(finished: FinishedShown.all),
    );
    await tester.scrollUntilVisible(
      find.text('Copa 1'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.textContaining('See all'), findsNothing);
  });

  testWidgets('a device that hides the finished events has no such section', (
    tester,
  ) async {
    await pump(
      tester,
      _clubEvents,
      prefs: const DevicePrefs(finished: FinishedShown.none),
    );

    await tester.scrollUntilVisible(
      find.text('Open de Grappling'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Copa 4'), findsNothing);
    expect(find.textContaining('See all'), findsNothing);
  });

  for (final MapEntry(key: device, value: size) in _sizes.entries) {
    testWidgets('a blocked event says so and can only be seen on $device', (
      tester,
    ) async {
      await pump(tester, [
        blockedEvent(
          _single('b1', 'Copa', DateTime(2026, 12, 20), PhaseState.inProgress),
        ),
      ], size: size);

      expect(find.text('Blocked'), findsOneWidget);
      expect(
        find.text(
          'Brackety is reviewing it. You can look at it but change nothing.',
        ),
        findsOneWidget,
      );
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await tester.tap(find.text('See the event'));
      await tester.pumpAndSettle();
      expect(find.text('Panel b1'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a league between phases prepares none if blocked on $device', (
      tester,
    ) async {
      await pump(tester, [blockedEvent(_played())], size: size);

      expect(find.textContaining('repare phase'), findsNothing);
      expect(find.textContaining('change nothing'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
