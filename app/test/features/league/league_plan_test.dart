import 'package:brackety/features/events/data/my_event.dart';
import 'package:brackety/features/events/state/events_providers.dart';
import 'package:brackety/features/league/data/league_models.dart';
import 'package:brackety/features/league/data/league_repository.dart';
import 'package:brackety/features/league/ui/league_plan.dart';
import 'package:brackety/l10n/gen/app_localizations.dart';
import 'package:brackety/l10n/gen/app_localizations_en.dart';
import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _Repository extends Fake implements LeagueRepository {
  _Repository(this.answer);

  final League answer;
  final saved = <(int?, List<PlannedPhase>?)>[];

  @override
  Future<League> save(
    String eventId, {
    required String name,
    required Podium podium,
    required List<CategoryPodium> categoryPodiums,
    required bool globalStandings,
    int? plannedPhases,
    List<PlannedPhase>? plan,
    int? attendancePoints,
    Map<int, int>? phaseAttendance,
  }) async {
    saved.add((plannedPhases, plan));
    return answer;
  }
}

/// A league of 3 phases with the first played (docs/producto/asistente-eventos.md).
League _league() => League(
  name: 'Liga Escuelas Sur',
  podium: const Podium(firsts: 2, seconds: 2, thirds: 3),
  categoryPodiums: const [],
  phases: [
    LeaguePhase(
      eventId: 'e1',
      number: 1,
      name: 'Fase 1',
      date: DateTime(2027, 1, 24),
      sport: 'TAMBO',
      participants: 30,
    ),
  ],
  categoryNames: const ['4-6'],
  sports: const [
    Sport(
      code: 'TAMBO',
      names: {'es': 'Tambo', 'en': 'Tambo'},
      available: true,
    ),
  ],
  plannedPhases: 3,
  plan: [
    PlannedPhase(
      number: 2,
      name: 'Fase 2',
      date: DateTime(2027, 2, 21),
      place: 'Polideportivo Este',
    ),
  ],
);

void main() {
  final l10n = AppLocalizationsEn();
  const sizes = {
    'phone': Size(360, 800),
    'tablet': Size(800, 1280),
    'desktop': Size(1440, 900),
  };

  Future<_Repository> open(
    WidgetTester tester,
    Size size,
    League league,
  ) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final repository = _Repository(league);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          leagueRepositoryProvider.overrideWithValue(repository),
          clubPhasesProvider.overrideWith((ref, _) async => const []),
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
            body: ListView(
              children: [LeaguePhasesPage(eventId: 'e1', league: league)],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return repository;
  }

  for (final MapEntry(key: device, value: size) in sizes.entries) {
    testWidgets('the league plans its phases on $device', (tester) async {
      final repository = await open(tester, size, _league());

      // Every phase to come, also the one nothing is known of yet.
      expect(find.text('Fase 2'), findsOneWidget);
      expect(find.textContaining('Polideportivo Este'), findsOneWidget);
      expect(find.text(l10n.setupPhaseN(3)), findsOneWidget);
      expect(find.text(l10n.leaguePlanToPrepare), findsOneWidget);

      await tester.tap(find.byTooltip(l10n.setupMore(l10n.leaguePlanCount)));
      await tester.pumpAndSettle();
      final (count, plan) = repository.saved.single;
      expect(count, 4);
      expect([for (final p in plan!) p.number], [2, 3, 4]);
      expect(plan.first.place, 'Polideportivo Este');
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      expect(tester.takeException(), isNull);
    });
  }
}
