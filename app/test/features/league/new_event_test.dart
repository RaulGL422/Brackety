import 'package:brackety/features/events/state/events_providers.dart';
import 'package:brackety/features/home/ui/events_screen.dart';
import 'package:brackety/features/league/data/league_models.dart';
import 'package:brackety/features/league/data/league_repository.dart';
import 'package:brackety/l10n/gen/app_localizations.dart';
import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../support/fakes.dart';

/// Creates a standalone event and says what it was asked.
class _FakeLeagueRepository extends Fake implements LeagueRepository {
  final created = <(String, String, int)>[];
  final options =
      <({bool league, bool tests, bool teams, bool wildcards, bool global})>[];

  @override
  Future<List<Sport>> sports() async => const [
    Sport(
      code: 'TAMBO',
      names: {'es': 'Tambo', 'en': 'Tambo'},
      available: true,
    ),
    Sport(
      code: 'GRAPPLING',
      names: {'es': 'Grappling', 'en': 'Grappling'},
      available: true,
    ),
    Sport(
      code: 'GROUND',
      names: {'es': 'Suelo', 'en': 'Ground'},
      available: false,
    ),
  ];

  @override
  Future<LeaguePhase> createEvent({
    required String name,
    required DateTime date,
    required String sport,
    required int mats,
    bool league = false,
    bool multipleTests = false,
    bool teamCategories = false,
    bool wildcards = false,
    bool globalStandings = false,
  }) async {
    created.add((name, sport, mats));
    options.add((
      league: league,
      tests: multipleTests,
      teams: teamCategories,
      wildcards: wildcards,
      global: globalStandings,
    ));
    return LeaguePhase.fromJson({
      'eventId': 'new',
      'number': 1,
      'name': name,
      'date': '2027-05-08',
      'discipline': 'GRAPPLING',
      'participants': 0,
    });
  }
}

void main() {
  const sizes = {
    'phone': Size(360, 800),
    'tablet': Size(800, 1280),
    'desktop': Size(1440, 900),
  };

  Future<_FakeLeagueRepository> open(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final repository = _FakeLeagueRepository();
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => const EventsScreen()),
        GoRoute(
          path: '/events/:id/club',
          builder: (_, state) =>
              Scaffold(body: Text('Panel ${state.pathParameters['id']}')),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          leagueRepositoryProvider.overrideWithValue(repository),
          myEventsProvider.overrideWith((ref) async => []),
          accountOverride(clubAccount),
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
    await tester.pumpAndSettle();
    return repository;
  }

  for (final MapEntry(key: device, value: size) in sizes.entries) {
    testWidgets(
      'an account creates a grappling event and lands in its panel on $device',
      (tester) async {
        final repository = await open(tester, size);

        await tester.tap(find.text('Create your first event'));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Event name'),
          'Open de grappling',
        );
        await tester.tap(find.byType(DropdownButtonFormField<String>));
        await tester.pumpAndSettle();
        // The names come from each sport's template; one without a scoreboard is listed for later.
        expect(find.text('Ground (coming soon)'), findsWidgets);
        await tester.tap(find.text('Grappling').last);
        await tester.pumpAndSettle();
        await tester.enterText(find.widgetWithText(TextFormField, 'Mats'), '3');
        await tester.tap(find.text('Create tournament'));
        await tester.pumpAndSettle();

        expect(repository.options.single, (
          league: false,
          tests: false,
          teams: false,
          wildcards: false,
          global: false,
        ));
        expect(repository.created.single, (
          'Open de grappling',
          'GRAPPLING',
          3,
        ));
        expect(find.text('Panel new'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('the sport and the mats are checked before anything is sent', (
    tester,
  ) async {
    final repository = await open(tester, sizes['phone']!);

    await tester.tap(find.text('Create your first event'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Event name'),
      'Open',
    );
    await tester.enterText(find.widgetWithText(TextFormField, 'Mats'), '0');
    await tester.tap(find.text('Create tournament'));
    await tester.pumpAndSettle();

    // No sport picked.
    expect(find.text('Required.'), findsOneWidget);
    expect(find.text('From 1 to 20'), findsOneWidget);
    expect(repository.created, isEmpty);
  });

  testWidgets(
    'a league with several tests: its options are folded until opened',
    (tester) async {
      final repository = await open(tester, sizes['desktop']!);

      await tester.tap(find.text('Create your first event'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('League'));
      await tester.pumpAndSettle();
      expect(
        find.text('Several matchdays that add up; this is the first.'),
        findsOneWidget,
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Event name'),
        'Liga Tambo',
      );
      await tester.tap(find.byType(DropdownButtonFormField<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tambo').last);
      await tester.pumpAndSettle();
      expect(find.text('Several tests per category'), findsNothing);
      await tester.tap(find.text('Advanced options'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Several tests per category'));
      await tester.ensureVisible(find.text('Wildcards'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Wildcards'));
      await tester.ensureVisible(find.text('Global standings'));
      await tester.tap(find.text('Global standings'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Create league'));
      await tester.pumpAndSettle();

      expect(repository.options.single, (
        league: true,
        tests: true,
        teams: false,
        wildcards: true,
        global: true,
      ));
      expect(find.text('Panel new'), findsOneWidget);
    },
  );
}
