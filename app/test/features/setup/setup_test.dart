import 'package:brackety/features/events/data/event_test.dart';
import 'package:brackety/features/events/data/my_event.dart';
import 'package:brackety/features/league/data/league_models.dart';
import 'package:brackety/features/match/data/scoring.dart';
import 'package:brackety/features/setup/data/setup_draft.dart';
import 'package:brackety/features/setup/data/setup_repository.dart';
import 'package:brackety/features/setup/ui/setup_screen.dart';
import 'package:brackety/features/setup/ui/step_review.dart';
import 'package:brackety/l10n/gen/app_localizations.dart';
import 'package:brackety/l10n/gen/app_localizations_en.dart';
import 'package:brackety/l10n/gen/app_localizations_es.dart';
import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

class _Repository extends Fake implements SetupRepository {
  final saved = <(String?, String, Map<String, dynamic>)>[];

  @override
  Future<String> saveDraft(String? id, String title, SetupDraft draft) async {
    saved.add((id, title, draft.toJson()));
    return 'd1';
  }
}

const _tambo = Sport(
  code: 'TAMBO',
  names: {'es': 'Tambo', 'en': 'Tambo'},
  available: true,
);

/// A league as the club leaves it in the assistant (docs/producto/asistente-eventos.md).
SetupDraft _league() => SetupDraft(mode: SetupMode.league)
  ..name = 'Liga Escuelas Sur'
  ..date = DateTime(2027, 1, 24)
  ..place = ' Pabellón Norte '
  ..discipline = 'TAMBO'
  ..plannedPhases = 3
  ..phases = [
    const PlannedPhase(number: 2, name: 'Fase 2'),
    const PlannedPhase(number: 3, name: 'Fase 3'),
    const PlannedPhase(number: 4, name: 'Sobra'),
  ]
  ..categories = [
    SetupCategory(name: '4-6', minAge: 4, maxAge: 6),
    SetupCategory(name: '7-9', minAge: 7, maxAge: 9),
  ]
  ..tests = [
    EventTest(
      name: 'Tambo',
      matchLength: const Duration(minutes: 1),
      pointsLimit: 15,
      scoring: Scoring.tambo.toJson(),
      format: const TestFormat(),
      plays: const [
        TestPlay(category: '4-6', matchLength: Duration(seconds: 45)),
        TestPlay(category: '7-9', teamSize: 3),
      ],
    ),
    EventTest(
      name: 'Suelo',
      matchLength: const Duration(minutes: 2),
      pointsLimit: 0,
      scoring: Scoring.tambo.toJson(),
      format: const TestFormat(),
      plays: const [TestPlay(category: '4-6')],
    ),
  ];

void main() {
  final l10n = AppLocalizationsEn();

  group('the draft', () {
    test('sends the whole league at once, by category names', () {
      final request = _league().toSetupRequest('d1');

      expect(request['kind'], 'LEAGUE');
      expect(request['place'], 'Pabellón Norte');
      expect(request['plannedPhases'], 3);
      // A phase beyond the count the club lowered to is not sent.
      expect(
        [for (final p in request['phases'] as List) (p as Map)['number']],
        [2, 3],
      );
      final tests = request['tests'] as List;
      final first = tests.first as Map<String, dynamic>;
      final plays = [
        for (final p in first['plays'] as List) p as Map<String, dynamic>,
      ];
      expect(plays[0]['category'], '4-6');
      expect(plays[0]['matchSeconds'], 45);
      expect(plays[1]['teamSize'], 3);
      expect(first.containsKey('id'), isFalse);
      // The order is only sent where a category plays more than one test.
      expect(request['order'], {
        '4-6': ['Tambo', 'Suelo'],
      });
      expect(request['draftId'], 'd1');
    });

    test('a tournament is a competition without phases', () {
      final request = _league().as(SetupMode.tournament).toSetupRequest(null);

      expect(request['kind'], 'COMPETITION');
      expect(request.containsKey('plannedPhases'), isFalse);
    });

    test('survives being saved and opened again', () {
      final again = SetupDraft.fromJson(_league().toJson());

      expect(again.toSetupRequest('d1'), _league().toSetupRequest('d1'));
    });

    test('a sport with rules and one test skips «Pruebas»', () {
      final rules = {'matchSeconds': 60};
      final d = _league()..severalTests = false;
      expect(d.oneSportTest(rules), isTrue);
      expect(
        SetupStep.of(d.mode, withTests: !d.oneSportTest(rules)),
        isNot(contains(SetupStep.tests)),
      );
      d.useOnly(_league().tests.first);
      expect(d.tests.single.plays!.map((p) => p.category), ['4-6', '7-9']);
      // Several tests, no rules or preparing a phase: the step stays.
      expect((d..severalTests = true).oneSportTest(rules), isFalse);
      expect(_league().oneSportTest(null), isFalse);
      expect(
        SetupDraft(mode: SetupMode.phase, fromEventId: 'e').oneSportTest(rules),
        isFalse,
      );
    });

    test('a competition without a sport cannot be created', () {
      final d = SetupDraft(mode: SetupMode.tournament)
        ..name = 'Open'
        ..date = DateTime(2027, 1, 24)
        ..discipline = null;
      expect(
        setupProblems(l10n, d, const []).map((p) => p.text),
        contains(l10n.setupProblemSport),
      );
    });

    test('says what is missing before creating', () {
      expect(setupProblems(l10n, _league(), const []), isEmpty);
      final empty = SetupDraft(mode: SetupMode.tournament);
      expect([
        for (final p in setupProblems(l10n, empty, const [])) p.text,
      ], containsAll([l10n.setupProblemTests]));
    });
  });

  const sizes = {
    'phone': Size(360, 800),
    'tablet': Size(800, 1280),
    'desktop': Size(1440, 900),
  };
  for (final MapEntry(key: device, value: size) in sizes.entries) {
    testWidgets('the assistant walks every step and saves a draft on $device', (
      tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      // Spanish: «Siguiente» is the longest label the bar shows on a phone.
      final es = AppLocalizationsEs();
      final repository = _Repository();
      final router = GoRouter(
        initialLocation: '/events/new',
        routes: [
          GoRoute(path: '/', builder: (_, _) => const Text('Mis eventos')),
          GoRoute(path: '/events/new', builder: (_, _) => const SetupScreen()),
        ],
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            setupRepositoryProvider.overrideWithValue(repository),
            setupSportsProvider.overrideWith((_) async => [_tambo]),
          ],
          child: MaterialApp.router(
            routerConfig: router,
            builder: (_, child) => ToastHost(child: child!),
            theme: lightTheme(),
            locale: const Locale('es'),
            localizationsDelegates: const [
              AppLocalizations.delegate,
              ...coreLocalizationsDelegates,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final steps = SetupStep.of(SetupMode.league);
      for (var i = 1; i < steps.length; i++) {
        // Right after the step's content, not in a bar at the window's foot.
        await tester.ensureVisible(find.text(es.setupNext));
        await tester.pumpAndSettle();
        final next = tester.renderObject<RenderParagraph>(
          find.text(es.setupNext),
        );
        expect(
          next.size.width,
          greaterThanOrEqualTo(next.getMaxIntrinsicWidth(double.infinity)),
          reason: 'the next button is cut off on ${steps[i - 1].name}',
        );
        await tester.tap(find.text(es.setupNext));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: steps[i].name);
        if (steps[i] == SetupStep.phases) {
          // Next waits for a sport, picked from the list with its search box.
          await tester.ensureVisible(find.text(es.sportPickerChoose));
          await tester.tap(find.text(es.sportPickerChoose));
          await tester.pumpAndSettle();
          expect(find.text(es.sportPickerMissingTitle), findsOneWidget);
          await tester.enterText(find.byType(TextField).last, 'zzz');
          await tester.pumpAndSettle();
          expect(find.text(es.sportPickerEmpty), findsOneWidget);
          await tester.enterText(find.byType(TextField).last, 'tam');
          await tester.pumpAndSettle();
          await tester.ensureVisible(find.text('Tambo'));
          await tester.tap(find.text('Tambo'));
          await tester.pumpAndSettle();
        }
      }
      // The last step creates; with nothing filled in it cannot yet.
      expect(find.text(es.setupProblemTests), findsOneWidget);

      // In words on every size: an icon alone went unnoticed on a phone.
      await tester.tap(
        find.text(
          device == 'desktop' ? es.setupSaveDraft : es.setupSaveDraftShort,
        ),
      );
      await tester.pumpAndSettle();
      expect(repository.saved.single.$1, isNull);
      expect(repository.saved.single.$3['mode'], 'league');
      expect(find.text('Mis eventos'), findsOneWidget);
    });
  }
}
