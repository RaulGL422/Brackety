import 'package:brackety/features/club/ui/tests_editor.dart';
import 'package:brackety/features/events/data/club_repository.dart';
import 'package:brackety/features/events/data/event_category.dart';
import 'package:brackety/features/events/data/event_settings.dart';
import 'package:brackety/features/events/data/event_test.dart';
import 'package:brackety/features/league/data/league_repository.dart';
import 'package:brackety/features/match/data/scoring.dart';
import 'package:brackety/l10n/gen/app_localizations.dart';
import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _Repository extends Fake implements ClubRepository {
  List<EventTest>? tests;
  List<EventCategory>? categories;

  @override
  Future<List<EventTest>> saveTests(
    String eventId,
    List<EventTest> t, {
    bool? wildcards,
  }) async => tests = t;

  @override
  Future<List<EventCategory>> saveCategories(
    String eventId,
    List<EventCategory> c,
  ) async => categories = c;
}

/// The club sets the Trofeo de Navidad's tests and which each category plays
/// (docs/producto/competicion-2026-12-20.md, step 7).
void main() {
  const sizes = {
    'phone': Size(360, 800),
    'tablet': Size(800, 1280),
    'desktop': Size(1440, 900),
  };

  EventTest test(String id, String name, List<ScoringAction> actions) =>
      EventTest(
        id: id,
        name: name,
        matchLength: const Duration(seconds: 90),
        pointsLimit: 16,
        scoring: {
          ...Scoring.tambo.toJson(),
          'actions': [for (final a in actions) a.toJson()],
        },
      );

  EventSettings settings({
    List<EventTest> tests = const [],
    List<String> firstPlays = const [],
  }) => EventSettings(
    name: 'Trofeo',
    date: DateTime(2026, 12, 20),
    managersByMat: const [null],
    matManagers: const [],
    categories: [
      EventCategory(
        id: 'c1',
        name: '4-7 años',
        minAge: 4,
        maxAge: 7,
        testIds: firstPlays,
      ),
      const EventCategory(id: 'c2', name: '8-10 años', minAge: 8, maxAge: 10),
    ],
    matchLength: const Duration(minutes: 2),
    pointsLimit: 0,
    attendancePoints: 0,
    tests: tests,
    scoring: Scoring.tambo.toJson(),
  );

  Future<_Repository> open(
    WidgetTester tester,
    EventSettings settings, {
    Size size = const Size(360, 800),
    double scale = 1,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final repository = _Repository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          clubRepositoryProvider.overrideWithValue(repository),
          sportsProvider.overrideWith((_) async => const []),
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
              children: [TestsEditor(eventId: 'e1', settings: settings)],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return repository;
  }

  // Lists build their rows as they come into view: scroll the top one until [finder] is there.
  Future<Finder> reveal(WidgetTester tester, Finder finder) async {
    if (finder.evaluate().isEmpty) {
      await tester.scrollUntilVisible(
        finder,
        200,
        scrollable: find
            .descendant(
              of: find.byType(ListView).last,
              matching: find.byType(Scrollable),
            )
            .first,
      );
    }
    await tester.ensureVisible(finder.last);
    await tester.pumpAndSettle();
    return finder.last;
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.tap(await reveal(tester, find.text(text)));
    await tester.pumpAndSettle();
  }

  Future<void> type(WidgetTester tester, String label, String text) async {
    final field = await reveal(
      tester,
      find.widgetWithText(TextFormField, label),
    );
    await tester.enterText(field, text);
  }

  for (final MapEntry(key: device, value: size) in sizes.entries) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('the club adds a test with no clock on $device '
          'with text at ${scale * 100}%', (tester) async {
        final repository = await open(
          tester,
          settings(),
          size: size,
          scale: scale,
        );

        await tapText(tester, 'Add test');
        await type(tester, 'Test name', 'El duelo');
        await type(tester, 'Length', '0');
        await type(tester, 'First to reach', '1');
        await tapText(tester, 'Add action');
        await type(tester, 'What it is, for example Takedown', 'Captura');
        await tapText(tester, 'Save');
        expect(find.text('+1 Captura'), findsOneWidget);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        expect(tester.takeException(), isNull);

        await tester.tap(find.text('Save').first);
        await tester.pumpAndSettle();

        final saved = repository.tests!.single;
        expect(saved.id, isNull);
        expect(saved.name, 'El duelo');
        expect(saved.matchLength, Duration.zero);
        expect(saved.pointsLimit, 1);
        expect([for (final a in saved.actions) a.label], ['Punto', 'Captura']);
        // What the page does not edit goes back as the event has it.
        expect(saved.scoring['warningPoints'], [0, 1]);
      });
    }
  }

  testWidgets('a lock names the action that frees it, and follows a rename', (
    tester,
  ) async {
    final repository = await open(
      tester,
      settings(
        tests: [
          test('t1', 'Grappling', const [
            ScoringAction(value: 3, label: 'Montada lateral'),
            ScoringAction(value: 4, label: 'Montada'),
          ]),
        ],
      ),
    );
    await tapText(tester, 'Grappling');

    await tapText(tester, '+3 Montada lateral');
    await tester.tap(find.text('No limit'));
    await tester.pumpAndSettle();
    await tapText(tester, 'Not again until another action or a reset');
    // The first chips free it; the ones under them are what it needs first.
    await tester.tap(find.text('Montada').first);
    await tester.pumpAndSettle();
    await tapText(tester, 'Save');
    expect(find.text('Until Montada or a reset'), findsOneWidget);

    await tapText(tester, '+4 Montada');
    await type(tester, 'What it is, for example Takedown', 'Montada o espalda');
    await tapText(tester, 'Save');
    expect(find.text('Until Montada o espalda or a reset'), findsOneWidget);

    await tester.tap(find.text('Save').first);
    await tester.pumpAndSettle();
    final lateral = repository.tests!.single.actions.first;
    expect(lateral.repeat, Repeat.until);
    expect(lateral.unlockedBy, ['Montada o espalda']);
  });

  testWidgets('removing an action drops it from what others need', (
    tester,
  ) async {
    final repository = await open(
      tester,
      settings(
        tests: [
          test('t1', 'Suelo', const [
            ScoringAction(value: 2, label: 'Inversión'),
            ScoringAction(value: 5, label: 'Juji', requires: ['Inversión']),
          ]),
        ],
      ),
    );
    await tapText(tester, 'Suelo');
    await reveal(tester, find.text('Add action'));
    await tester.ensureVisible(find.byTooltip('Remove action').first);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Remove action').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save').first);
    await tester.pumpAndSettle();

    final juji = repository.tests!.single.actions.single;
    expect(juji.label, 'Juji');
    expect(juji.requires, isEmpty);
  });

  // docs/producto/asistente-eventos.md: the test says who plays it; a category only orders its tests.
  for (final MapEntry(key: device, value: size) in sizes.entries) {
    testWidgets(
      'a test picks its categories and a category orders them on $device',
      (tester) async {
        final repository = await open(
          tester,
          settings(
            tests: [
              test('t1', 'Suelo', const [ScoringAction(value: 1, label: 'P')]),
              test('t2', 'El duelo', const [
                ScoringAction(value: 1, label: 'P'),
              ]),
            ],
            firstPlays: const ['t1', 't2'],
          ),
          size: size,
        );
        expect(find.text('1. Suelo  2. El duelo'), findsOneWidget);

        await tapText(tester, 'El duelo');
        await tapText(tester, '8-10 años');
        await tapText(tester, 'Save');
        final duel = repository.tests!.firstWhere((t) => t.id == 't2');
        expect([for (final p in duel.plays!) p.category], ['c1', 'c2']);
        expect(
          [for (final p in repository.tests!.first.plays!) p.category],
          ['c1'],
        );

        await tapText(tester, '1. Suelo  2. El duelo');
        await tester.tap(find.byTooltip('Move down').first);
        await tester.pumpAndSettle();
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await tapText(tester, 'Save');
        expect(repository.categories!.firstWhere((c) => c.id == 'c1').testIds, [
          't2',
          't1',
        ]);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
