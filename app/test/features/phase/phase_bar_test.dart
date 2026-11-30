import 'package:brackety/features/events/data/my_event.dart';
import 'package:brackety/features/events/state/events_providers.dart';
import 'package:brackety/features/phase/data/phase_repository.dart';
import 'package:brackety/features/phase/ui/phase_bar.dart';
import 'package:brackety/l10n/gen/app_localizations.dart';
import 'package:brackety_core/brackety_core.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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

Future<void> pumpBar(
  WidgetTester tester,
  FakePhaseRepository phases, {
  Set<EventRole> roles = const {EventRole.club},
  Set<EventPermission> permissions = const {...EventPermission.values},
  bool competition = false,
  void Function()? onEventsLoaded,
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
        home: const Scaffold(body: PhaseBar(eventId: 'e1')),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  for (final MapEntry(key: device, value: size) in screenSizes.entries) {
    testWidgets('the club starts, finishes and reopens the phase on $device', (
      tester,
    ) async {
      useSize(tester, size);
      final phases = FakePhaseRepository(
        const Phase(state: PhaseState.notStarted),
      );
      await pumpBar(tester, phases);

      expect(find.textContaining('has not started yet'), findsOneWidget);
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

      expect(
        find.textContaining('The event has not started yet'),
        findsOneWidget,
      );
      await tester.tap(find.text('Start event'));
      await tester.pumpAndSettle();
      expect(find.text('Event in progress'), findsOneWidget);
      await tester.tap(find.text('Finish event'));
      await tester.pumpAndSettle();
      expect(find.text('Finish the event?'), findsOneWidget);
      expect(find.textContaining('phase', findRichText: true), findsNothing);
    },
  );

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
    expect(find.textContaining('has not started yet'), findsOneWidget);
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
}
