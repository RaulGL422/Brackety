import 'package:brackety/features/events/data/event_category.dart';
import 'package:brackety/features/events/data/event_settings.dart';
import 'package:brackety/features/events/data/event_test.dart';
import 'package:brackety/features/events/data/my_event.dart';
import 'package:brackety/features/events/data/participant.dart';
import 'package:brackety/features/events/data/staff_member.dart';
import 'package:brackety/features/events/state/club_providers.dart';
import 'package:brackety/features/events/state/events_providers.dart';
import 'package:brackety/features/match/data/scoring.dart';
import 'package:brackety/features/offline/state/offline_sync.dart';
import 'package:brackety/features/phase/data/phase_repository.dart';
import 'package:brackety/features/phase/ui/phase_bar.dart';
import 'package:brackety/l10n/gen/app_localizations.dart';
import 'package:brackety_core/brackety_core.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fakes.dart';

import '../auth/auth_app.dart';

/// The server's phase as it changes with each action.
class FakePhaseRepository extends PhaseRepository {
  FakePhaseRepository(this.current) : super(Dio());

  Phase current;
  final calls = <String>[];

  /// What the server answers to a start instead of starting.
  DioException? startError;

  @override
  Future<Phase> phase(String eventId) async => current;

  @override
  Future<Phase> start(String eventId) async {
    calls.add('start');
    if (startError case final error?) throw error;
    // A group was created meanwhile: three matches would stay unplayed.
    return current = const Phase(
      state: PhaseState.inProgress,
      pendingMatches: 3,
    );
  }

  @override
  Future<Phase> finish(String eventId) async {
    calls.add('finish');
    return current = const Phase(state: PhaseState.finished);
  }

  @override
  Future<Phase> reopen(String eventId, String reason) async {
    calls.add('reopen $reason');
    return current = const Phase(state: PhaseState.inProgress);
  }
}

/// Everything ready: one entry, one mat with its mat manager, a helper who makes groups.
final readySettings = EventSettings(
  name: 'Fase 1',
  date: DateTime(2027, 3, 10),
  managersByMat: const ['r1'],
  matManagers: const [],
  staff: const [
    StaffMember(
      id: 'h1',
      username: 'ayudante1',
      roles: ['GROUPER'],
      permissions: {EventPermission.groups},
    ),
  ],
  categories: const [
    EventCategory(id: 'c1', name: 'Todas las edades', minAge: 0, maxAge: 120),
  ],
  matchLength: const Duration(minutes: 1),
  pointsLimit: 15,
  attendancePoints: 0,
);

Participant entry(String id, {String? category = 'Todas las edades'}) =>
    Participant(
      id: id,
      firstName: 'Ana',
      lastName: 'Test',
      birthDate: DateTime(2018, 1, 1),
      guardianConsent: true,
      age: 9,
      categoryName: category,
    );

Future<void> pumpBar(
  WidgetTester tester,
  FakePhaseRepository phases, {
  Set<EventRole> roles = const {EventRole.club},
  Set<EventPermission> permissions = const {...EventPermission.values},
  bool competition = false,
  void Function()? onEventsLoaded,
  DateTime? today,
  EventSettings? settings,
  List<Participant>? participants,
  bool quietInProgress = false,
}) async {
  final me = MyEvent(
    id: 'e1',
    name: 'Fase 1',
    date: DateTime(2027, 3, 10),
    roles: roles,
    permissions: permissions,
    isCompetition: competition,
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        phaseRepositoryProvider.overrideWithValue(phases),
        // The event's day, unless the test says otherwise.
        deviceClockProvider.overrideWithValue(
          () => today ?? DateTime(2027, 3, 10, 9),
        ),
        eventSettingsProvider.overrideWith(
          (ref, _) async => settings ?? readySettings,
        ),
        participantsProvider.overrideWith(
          (ref, _) async => participants ?? [entry('p1')],
        ),
        myEventsProvider.overrideWith((ref) async {
          onEventsLoaded?.call();
          return [me];
        }),
      ],
      child: MaterialApp(
        builder: (_, child) => ToastHost(child: child!),
        theme: lightTheme(),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...coreLocalizationsDelegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: PhaseBar(eventId: 'e1', quietInProgress: quietInProgress),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  // Their data now follows the live socket, which looks for a saved session first.
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  for (final MapEntry(key: device, value: size) in screenSizes.entries) {
    testWidgets('the club starts, finishes and reopens the phase on $device', (
      tester,
    ) async {
      useSize(tester, size);
      final phases = FakePhaseRepository(
        const Phase(state: PhaseState.notStarted),
      );
      await pumpBar(tester, phases);

      expect(find.text('All set to start'), findsOneWidget);
      await tester.tap(find.text('Start phase'));
      await tester.pumpAndSettle();
      expect(find.text('Phase in progress'), findsOneWidget);

      await tester.tap(find.text('Finish phase'));
      await tester.pumpAndSettle();
      expect(find.textContaining('3 matches are left to play'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Finish phase'));
      await tester.pumpAndSettle();
      expect(find.text('Phase finished: read only'), findsOneWidget);

      await tester.tap(find.text('Reopen phase'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Falta un combate');
      await tester.pump();
      await tester.tap(find.widgetWithText(FilledButton, 'Reopen phase'));
      await tester.pumpAndSettle();

      expect(phases.calls, ['start', 'finish', 'reopen Falta un combate']);
      expect(find.text('Phase in progress'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'a competition is started and finished as an event, never a phase',
    (tester) async {
      final phases = FakePhaseRepository(
        const Phase(state: PhaseState.notStarted),
      );
      await pumpBar(tester, phases, competition: true);

      expect(find.text('All set to start'), findsOneWidget);
      await tester.tap(find.text('Start event'));
      await tester.pumpAndSettle();
      expect(find.text('Event in progress'), findsOneWidget);
      await tester.tap(find.text('Finish event'));
      await tester.pumpAndSettle();
      expect(find.text('Finish the event?'), findsOneWidget);
      expect(find.textContaining('phase', findRichText: true), findsNothing);
    },
  );

  // The helper's categories (Raul, 2026-12-08): «in progress» goes without saying there.
  testWidgets('a quiet bar hides the event under way from who cannot end it', (
    tester,
  ) async {
    await pumpBar(
      tester,
      FakePhaseRepository(const Phase(state: PhaseState.inProgress)),
      roles: const {EventRole.grouper},
      permissions: const {EventPermission.groups},
      quietInProgress: true,
    );
    expect(find.text('Phase in progress'), findsNothing);
  });

  testWidgets('a quiet bar still lets who may end the event end it', (
    tester,
  ) async {
    await pumpBar(
      tester,
      FakePhaseRepository(const Phase(state: PhaseState.inProgress)),
      roles: const {EventRole.grouper},
      permissions: const {EventPermission.groups, EventPermission.phase},
      quietInProgress: true,
    );
    expect(find.text('Phase in progress'), findsOneWidget);
    expect(find.text('Finish phase'), findsOneWidget);
  });

  testWidgets('starting the phase reloads my events, which sort by it', (
    tester,
  ) async {
    var loads = 0;
    await pumpBar(
      tester,
      FakePhaseRepository(const Phase(state: PhaseState.notStarted)),
      onEventsLoaded: () => loads++,
    );
    final before = loads;

    await tester.tap(find.text('Start phase'));
    await tester.pumpAndSettle();

    expect(loads, greaterThan(before));
  });

  // Without a privacy contact the server refuses to start (LEGAL_GATE): the club is told why.
  testWidgets('a start refused by the legal gate says why', (tester) async {
    final phases = FakePhaseRepository(
      const Phase(state: PhaseState.notStarted),
    )..startError = httpError(403, body: {'code': 'LEGAL_GATE'});
    await pumpBar(tester, phases);

    await tester.tap(find.text('Start phase'));
    await tester.pumpAndSettle();

    expect(find.textContaining('no privacy contact'), findsOneWidget);
    expect(find.text('Start phase'), findsOneWidget);
  });

  testWidgets('a helper sees the state but cannot change it', (tester) async {
    await pumpBar(
      tester,
      FakePhaseRepository(const Phase(state: PhaseState.finished)),
      roles: {EventRole.grouper},
      permissions: {EventPermission.groups},
    );

    expect(find.text('Phase finished: read only'), findsOneWidget);
    expect(find.byType(TextButton), findsNothing);
    expect(find.byType(FilledButton), findsNothing);
  });

  testWidgets('finishing warns of the groups never sent to a mat', (
    tester,
  ) async {
    final phases = FakePhaseRepository(
      const Phase(state: PhaseState.inProgress, waitingGroups: 2),
    );
    await pumpBar(
      tester,
      phases,
      roles: {EventRole.club},
      permissions: {EventPermission.phase},
    );

    await tester.tap(find.text('Finish phase'));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('2 groups were never sent to a mat.'),
      findsOneWidget,
    );
  });

  testWidgets(
    'a helper the club allows starts the phase but never reopens it',
    (tester) async {
      final phases = FakePhaseRepository(
        const Phase(state: PhaseState.notStarted),
      );
      await pumpBar(
        tester,
        phases,
        roles: {EventRole.grouper},
        permissions: {EventPermission.phase},
      );

      await tester.tap(find.text('Start phase'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Finish phase'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Finish phase'));
      await tester.pumpAndSettle();

      expect(phases.calls, ['start', 'finish']);
      expect(find.text('Phase finished: read only'), findsOneWidget);
      expect(find.text('Reopen phase'), findsNothing);
    },
  );

  // docs/producto/montar-evento.md: the start bar, case by case.
  testWidgets('before the event day nobody sees it', (tester) async {
    await pumpBar(
      tester,
      FakePhaseRepository(const Phase(state: PhaseState.notStarted)),
      today: DateTime(2027, 3, 9, 20),
    );

    expect(find.text('Start phase'), findsNothing);
    expect(find.text('All set to start'), findsNothing);
  });

  testWidgets('before the start a helper who cannot start sees nothing', (
    tester,
  ) async {
    await pumpBar(
      tester,
      FakePhaseRepository(const Phase(state: PhaseState.notStarted)),
      roles: {EventRole.grouper},
      permissions: {EventPermission.groups},
    );

    expect(find.byType(FilledButton), findsNothing);
    expect(find.textContaining('started'), findsNothing);
  });

  for (final MapEntry(key: device, value: size) in screenSizes.entries) {
    testWidgets('one sport: its rules, and every warning on $device', (
      tester,
    ) async {
      useSize(tester, size);
      final phases = FakePhaseRepository(
        const Phase(state: PhaseState.notStarted),
      );
      await pumpBar(
        tester,
        phases,
        settings: EventSettings(
          name: 'Open',
          date: DateTime(2027, 3, 10),
          managersByMat: const ['r1', null, null],
          matManagers: const [],
          categories: const [
            EventCategory(id: 'c1', name: '4-7', minAge: 4, maxAge: 7),
            EventCategory(id: 'c2', name: '8-10', minAge: 8, maxAge: 10),
          ],
          matchLength: const Duration(minutes: 1),
          pointsLimit: 15,
          attendancePoints: 0,
          teamCategories: true,
        ),
        participants: [
          entry('p1', category: '4-7'),
          entry('p2', category: null),
        ],
      );

      expect(find.text('Before starting, check'), findsOneWidget);
      expect(find.textContaining('2 entries in 2 categories'), findsOneWidget);
      expect(
        find.textContaining('1 entry outside the categories'),
        findsOneWidget,
      );
      expect(
        find.textContaining('Matches of 1:00, to 15 points; teams of 3:00'),
        findsOneWidget,
      );
      expect(
        find.textContaining('Mats 2, 3 without a mat manager'),
        findsOneWidget,
      );
      expect(find.textContaining('you make them'), findsOneWidget);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      // Warnings do not stop the start.
      await tester.ensureVisible(find.text('Start phase'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Start phase'));
      await tester.pumpAndSettle();
      expect(phases.calls, ['start']);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('several tests per category: the line counts the tests', (
    tester,
  ) async {
    await pumpBar(
      tester,
      FakePhaseRepository(const Phase(state: PhaseState.notStarted)),
      settings: EventSettings(
        name: 'Trofeo',
        date: DateTime(2027, 3, 10),
        managersByMat: const ['r1'],
        matManagers: const [],
        categories: const [
          EventCategory(
            id: 'c1',
            name: '4-7',
            minAge: 4,
            maxAge: 7,
            testIds: ['t1'],
          ),
        ],
        matchLength: const Duration(minutes: 1),
        pointsLimit: 15,
        attendancePoints: 0,
        multipleTests: true,
        tests: [
          EventTest(
            id: 't1',
            name: 'Suelo',
            matchLength: const Duration(minutes: 2),
            pointsLimit: 0,
            scoring: Scoring.tambo.toJson(),
          ),
        ],
      ),
    );

    expect(find.textContaining('Each category with its tests'), findsOneWidget);
    expect(find.textContaining('Matches of'), findsNothing);
  });

  testWidgets('without a privacy contact it cannot start, and says so', (
    tester,
  ) async {
    final phases = FakePhaseRepository(
      const Phase(state: PhaseState.notStarted, privacyContact: false),
    );
    await pumpBar(tester, phases);

    expect(find.text('It cannot start'), findsOneWidget);
    expect(find.textContaining('no privacy contact'), findsOneWidget);
    await tester.tap(find.text('Start phase'));
    await tester.pumpAndSettle();
    expect(phases.calls, isEmpty);
  });

  testWidgets('the start bar fits a phone with text at 200 %', (tester) async {
    useSize(tester, screenSizes['phone']!);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpBar(
      tester,
      FakePhaseRepository(const Phase(state: PhaseState.notStarted)),
      participants: [entry('p1'), entry('p2', category: null)],
    );

    expect(find.text('All set to start'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
