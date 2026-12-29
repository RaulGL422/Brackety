import 'package:brackety/features/events/data/my_event.dart';
import 'package:brackety/features/events/state/events_providers.dart';
import 'package:brackety/features/league/data/league_models.dart';
import 'package:brackety/features/league/data/league_repository.dart';
import 'package:brackety/features/league/state/league_prize_deliveries.dart';
import 'package:brackety/features/league/state/league_providers.dart';
import 'package:brackety/features/league/ui/league_prizes_screen.dart';
import 'package:brackety/features/league/ui/league_routes.dart';
import 'package:brackety/features/league/ui/league_settings_screen.dart';
import 'package:brackety/l10n/gen/app_localizations.dart';
import 'package:brackety/l10n/gen/app_localizations_en.dart';
import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

class _Repository extends Fake implements LeagueRepository {
  final closed = <bool>[];
  final attendance = <(int?, Map<int, int>?)>[];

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
    attendance.add((attendancePoints, phaseAttendance));
    return _league();
  }

  @override
  Future<League> close(String eventId, {required bool closed}) async {
    this.closed.add(closed);
    return _league();
  }
}

/// Marks kept in a list instead of the device's queue.
class _Deliveries extends LeaguePrizeDeliveries {
  final marked = <(String, String, bool)>[];

  @override
  Map<String, bool> build() => const {};

  @override
  Future<bool> mark(String eventId, String id, bool delivered) async {
    marked.add((eventId, id, delivered));
    return true;
  }
}

/// Two phases, both played: the league is over and its prizes can be handed out.
League _league({bool closed = false}) => League(
  name: 'Liga Escuelas Sur',
  podium: const Podium(firsts: 1, seconds: 1, thirds: 2),
  categoryPodiums: const [],
  phases: [
    for (final n in [1, 2])
      LeaguePhase(
        eventId: 'e$n',
        number: n,
        name: 'Fase $n',
        date: DateTime(2027, n, 24),
        sport: 'TAMBO',
        participants: 30,
        state: PhaseState.finished,
        attendancePoints: 10,
      ),
  ],
  categoryNames: const ['4-6', '7-8'],
  sports: const [
    Sport(
      code: 'TAMBO',
      names: {'es': 'Tambo', 'en': 'Tambo'},
      available: true,
    ),
  ],
  plannedPhases: 2,
  closed: closed,
  attendancePoints: 10,
);

final _prizes = [
  const LeaguePrize(
    categoryName: '4-6',
    ready: true,
    places: [
      (
        medal: 1,
        position: 1,
        name: 'Ana Test',
        organizationName: 'Club Norte',
        total: 60,
      ),
      (
        medal: 2,
        position: 2,
        name: 'Eva Test',
        organizationName: null,
        total: 52,
      ),
    ],
  ),
  LeaguePrize(
    categoryName: '7-8',
    ready: true,
    places: const [
      (
        medal: 1,
        position: 1,
        name: 'Leo Test',
        organizationName: null,
        total: 70,
      ),
    ],
    deliveredAt: DateTime(2027, 2, 24, 13, 5),
    deliveredBy: 'Rosa Test',
    deliveredPodium: const ['1 Hugo Test'],
  ),
];

void main() {
  final l10n = AppLocalizationsEn();
  const sizes = {
    'phone': Size(360, 800),
    'tablet': Size(800, 1280),
    'desktop': Size(1440, 900),
  };

  Future<void> open(
    WidgetTester tester,
    Size size,
    Widget screen, {
    League? league,
    List<Override> overrides = const [],
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          leagueProvider.overrideWith((ref, _) async => league ?? _league()),
          leaguePrizesProvider.overrideWith((ref, _) async => _prizes),
          clubPhasesProvider.overrideWith((ref, _) async => const []),
          ...overrides,
        ],
        child: MaterialApp.router(
          builder: (_, child) => ToastHost(child: child!),
          theme: lightTheme(),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...coreLocalizationsDelegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: GoRouter(
            routes: [GoRoute(path: '/', builder: (_, _) => screen)],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  for (final MapEntry(key: device, value: size) in sizes.entries) {
    testWidgets('a blocked league is only looked at on $device', (
      tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final router = GoRouter(
        initialLocation: '/leagues/e2/prizes',
        routes: leagueRoutes(),
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            leagueProvider.overrideWith((ref, _) async => _league()),
            leaguePrizesProvider.overrideWith((ref, _) async => _prizes),
            leagueStandingsProvider.overrideWith(
              (ref, _) async => throw Exception('not here'),
            ),
            clubPhasesProvider.overrideWith((ref, _) async => const []),
            eventBlockedProvider.overrideWith((ref, _) => true),
          ],
          child: MaterialApp.router(
            theme: lightTheme(),
            localizationsDelegates: const [
              AppLocalizations.delegate,
              ...coreLocalizationsDelegates,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            routerConfig: router,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining(l10n.eventBlockedBand), findsOneWidget);
      expect(find.text(l10n.leaguePrizeMark), findsNothing);
      expect(find.text(l10n.undo), findsNothing);

      router.go('/leagues/e2/settings/close');
      await tester.pumpAndSettle();
      expect(find.textContaining(l10n.eventBlockedBand), findsOneWidget);
      expect(find.byType(LeagueSettingsScreen), findsNothing);

      router.go('/leagues/e2');
      await tester.pumpAndSettle();
      expect(find.textContaining(l10n.eventBlockedBand), findsOneWidget);
      expect(find.text(l10n.leagueClose), findsNothing);
      expect(find.byIcon(Icons.settings_outlined), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('closing warns of the prizes still to hand out on $device', (
      tester,
    ) async {
      final repository = _Repository();
      await open(
        tester,
        size,
        const LeagueSettingsScreen(eventId: 'e2', page: 'close'),
        overrides: [leagueRepositoryProvider.overrideWithValue(repository)],
      );

      expect(find.text(l10n.leagueOf(2, 2)), findsOneWidget);
      expect(find.text(l10n.leagueOf(1, 2)), findsOneWidget);
      await tester.tap(find.text(l10n.leagueCloseNow));
      await tester.pumpAndSettle();
      expect(find.textContaining(l10n.leagueCloseUndelivered(1)), findsOne);
      await tester.tap(find.widgetWithText(FilledButton, l10n.leagueClose));
      await tester.pumpAndSettle();

      expect(repository.closed, [true]);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      expect(tester.takeException(), isNull);
    });

    testWidgets('prizes are handed out per category on $device', (
      tester,
    ) async {
      final deliveries = _Deliveries();
      await open(
        tester,
        size,
        const LeaguePrizesScreen(eventId: 'e2'),
        overrides: [
          leaguePrizeDeliveriesProvider.overrideWith(() => deliveries),
        ],
      );

      expect(find.text(l10n.leaguePrizesProgress(1, 2)), findsOneWidget);
      expect(find.text('Ana Test'), findsOneWidget);
      // Handed out, then the podium changed: said, and the delivery holds.
      expect(find.text(l10n.leaguePrizeChanged('1 Hugo Test')), findsOneWidget);
      expect(find.textContaining('Rosa Test'), findsOneWidget);

      await tester.tap(find.text(l10n.leaguePrizeMark));
      await tester.pumpAndSettle();
      expect(deliveries.marked, [('e2', '4-6', true)]);

      await tester.tap(find.text(l10n.leaguePrizesTodo(1)));
      await tester.pumpAndSettle();
      expect(find.text('Leo Test'), findsNothing);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('a closed league opens again without asking', (tester) async {
    final repository = _Repository();
    await open(
      tester,
      sizes['phone']!,
      const LeagueSettingsScreen(eventId: 'e2', page: 'close'),
      league: _league(closed: true),
      overrides: [leagueRepositoryProvider.overrideWithValue(repository)],
    );

    await tester.tap(find.text(l10n.leagueReopen));
    await tester.pumpAndSettle();
    expect(repository.closed, [false]);
  });

  testWidgets('a phase may count its own attendance points', (tester) async {
    final repository = _Repository();
    await open(
      tester,
      sizes['desktop']!,
      const LeagueSettingsScreen(eventId: 'e2', page: 'attendance'),
      overrides: [leagueRepositoryProvider.overrideWithValue(repository)],
    );

    await tester.tap(find.text(l10n.setupPhaseN(2)).first);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(l10n.setupMore(l10n.setupPhaseN(2))));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    // Records compare their map by identity: field by field.
    expect(repository.attendance, hasLength(1));
    expect(repository.attendance.single.$1, 10);
    expect(repository.attendance.single.$2, {2: 11});
    expect(tester.takeException(), isNull);
  });
}
