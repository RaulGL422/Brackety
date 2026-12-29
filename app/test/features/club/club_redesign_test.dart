import 'package:brackety/core/steps_bar.dart';
import 'package:brackety/features/club/ui/group_results_view.dart';
import 'package:brackety/features/club/ui/live_shared_matches.dart';
import 'package:brackety/features/club/ui/mat_manager_dialog.dart';
import 'package:brackety/features/club/ui/podium_editor.dart';
import 'package:brackety/features/events/data/club_repository.dart';
import 'package:brackety/features/events/data/event_settings.dart';
import 'package:brackety/features/events/data/my_event.dart';
import 'package:brackety/features/events/data/podium_rules.dart';
import 'package:brackety/features/events/data/staff_member.dart';
import 'package:brackety/features/events/state/events_providers.dart';
import 'package:brackety/features/group_standings/data/group_result.dart';
import 'package:brackety/features/group_standings/data/group_standings.dart';
import 'package:brackety/features/group_standings/state/group_standings_providers.dart';
import 'package:brackety/features/importing/ui/template_step.dart';
import 'package:brackety/l10n/gen/app_localizations.dart';
import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fakes.dart';

class _Standings extends Fake implements GroupStandingsRepository {
  @override
  Future<GroupStandings> load(GroupRef group) async => const GroupStandings(
    groupNumber: 1,
    complete: true,
    awaitsMatManager: false,
    rows: [
      StandingsRow(
        competitorId: 'Ana Test',
        name: 'Ana Test',
        wins: 2,
        points: 6,
        warnings: 1,
        place: 1,
        tied: false,
      ),
    ],
  );
}

class _Repository extends Fake implements ClubRepository {
  _Repository(this.current);

  EventSettings current;
  final savedPodiums = <PodiumRules?>[];

  @override
  Future<EventSettings> settings(String eventId) async => current;

  @override
  Future<EventSettings> saveOptions(
    String eventId,
    EventSettings current, {
    PodiumRules? podium,
    bool? severalSports,
  }) async {
    savedPodiums.add(podium);
    return current;
  }
}

/// The club panel's new screens (docs/producto/panel-club-rediseno-2.md), at the three sizes.
void main() {
  // The group's sheet follows the live socket, which looks for a saved session first.
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  const sizes = {
    'phone': Size(360, 800),
    'tablet': Size(800, 1280),
    'desktop': Size(1440, 900),
  };

  final settings = EventSettings(
    name: 'Trofeo',
    date: DateTime(2026, 12, 20),
    managersByMat: const ['r1', null],
    matManagers: const [
      StaffMember(id: 'r1', username: 'arbitro1', personName: 'Juan Pérez'),
      StaffMember(id: 'r2', username: 'arbitro2', personName: 'Eva Gil'),
    ],
    categories: const [],
    matchLength: const Duration(minutes: 2),
    pointsLimit: 0,
    attendancePoints: 0,
  );

  ResultRow row(String name, int position, int place, {bool tied = false}) =>
      ResultRow(
        competitorId: name,
        name: name,
        position: position,
        place: place,
        tied: tied,
        points: 8 - position * 2,
        warnings: name == 'Ana Test' ? 1 : 0,
      );

  final groups = [
    GroupResult(
      groupId: 'g1',
      categoryId: 'c1',
      categoryName: '4-7 años',
      groupNumber: 1,
      matNumber: 1,
      state: GroupState.done,
      played: 3,
      matches: 3,
      rows: [
        row('Ana Test', 1, 1),
        row('Bea Test', 2, 2),
        row('Eva Test', 3, 3),
      ],
    ),
    GroupResult(
      groupId: 'g2',
      categoryId: 'c1',
      categoryName: '4-7 años',
      groupNumber: 2,
      matNumber: 1,
      state: GroupState.done,
      played: 3,
      matches: 3,
      pendingTie: PendingTie.decide,
      rows: [
        row('Leo Test', 1, 1),
        row('Max Test', 2, 2, tied: true),
        row('Noa Test', 2, 2, tied: true),
      ],
    ),
    GroupResult(
      groupId: 'g3',
      categoryId: 'c2',
      categoryName: '8-10 años',
      groupNumber: 1,
      state: GroupState.live,
      played: 2,
      matches: 6,
      rows: [row('Pau Test', 1, 1), row('Rut Test', 2, 2)],
    ),
  ];

  Future<_Repository> open(
    WidgetTester tester,
    Size size,
    Widget child, {
    double scale = 1,
    Set<EventPermission>? permissions,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final repository = _Repository(settings);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          clubRepositoryProvider.overrideWithValue(repository),
          groupResultsProvider.overrideWith((ref, _) async => groups),
          groupStandingsRepositoryProvider.overrideWithValue(_Standings()),
          // The club, unless a helper is asked for.
          myEventsProvider.overrideWith(
            (ref) async => [
              permissions == null ? clubEvent() : helperEvent(permissions),
            ],
          ),
        ],
        child: MaterialApp(
          builder: (_, child) => ToastHost(child: child!),
          theme: lightTheme(),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...coreLocalizationsDelegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: child),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return repository;
  }

  for (final MapEntry(key: device, value: size) in sizes.entries) {
    testWidgets('the event podium is saved at once on $device', (tester) async {
      final repository = await open(
        tester,
        size,
        SingleChildScrollView(
          child: Column(
            children: [
              PodiumEditor(eventId: 'e1', settings: settings, ties: false),
              PodiumEditor(eventId: 'e1', settings: settings, ties: true),
            ],
          ),
        ),
      );
      expect(find.text('Medals in each group'), findsOneWidget);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

      await tester.tap(find.text('Other'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byTooltip('One more: Thirds'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('One more: Thirds'));
      await tester.pumpAndSettle();
      expect(repository.savedPodiums.single?.thirds, 3);

      // Mid-screen: at the top the «Saved» toast would take the tap.
      await Scrollable.ensureVisible(
        tester.element(find.text('They share the place')),
        alignment: 0.5,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('They share the place'));
      await tester.pumpAndSettle();
      expect(repository.savedPodiums.last?.tie, TieRule.share);
      expect(tester.takeException(), isNull);
    });

    testWidgets('results by group open on the tie to settle on $device', (
      tester,
    ) async {
      await open(
        tester,
        size,
        const GroupResultsView(eventId: 'e1', query: '', pad: 16),
      );
      expect(find.text('Tie to settle'), findsOneWidget);
      expect(find.text('Over'), findsOneWidget);
      expect(find.textContaining('Settle place'), findsOneWidget);
      expect(find.text('Ana Test'), findsOneWidget);
      expect(find.text('Pau Test'), findsNothing);

      await tester.tap(find.text('8-10 años'));
      await tester.pumpAndSettle();
      expect(find.text('Pau Test'), findsOneWidget);
      expect(find.text('Under way: 2 of 6 matches'), findsOneWidget);
      expect(find.text('Provisional: it may change'), findsOneWidget);
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      expect(tester.takeException(), isNull);
    });

    testWidgets('a search finds a name in any category on $device', (
      tester,
    ) async {
      await open(
        tester,
        size,
        const GroupResultsView(eventId: 'e1', query: 'pau', pad: 16),
      );
      expect(find.text('Pau Test'), findsOneWidget);
      expect(find.text('Ana Test'), findsNothing);
    });

    testWidgets('the spread matches show by category on $device', (
      tester,
    ) async {
      await open(
        tester,
        size,
        ListView(children: const [SharedMatches(eventId: 'e1')]),
      );
      expect(find.text('Spread matches'), findsOneWidget);
      expect(
        find.text('4 matches left: the first free mat takes them'),
        findsOneWidget,
      );
      expect(find.text('8-10 años'), findsOneWidget);
      expect(find.text('4-7 años'), findsNothing);
    });

    testWidgets('a new mat takes a lead, nobody or a QR access on $device', (
      tester,
    ) async {
      MatManagerChoice? choice;
      await open(
        tester,
        size,
        Builder(
          builder: (context) => TextButton(
            onPressed: () async => choice = await chooseMatManager(
              context,
              mat: 3,
              adding: true,
              matManagers: settings.matManagers,
              managersByMat: settings.managersByMat,
            ),
            child: const Text('open'),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.text("I'll decide later"), findsOneWidget);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));

      await tester.tap(find.textContaining('Eva Gil'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Add mat 3'));
      await tester.pumpAndSettle();
      expect(choice, isA<MatManagerPicked>());
      expect((choice! as MatManagerPicked).id, 'r2');

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      final name = find.widgetWithText(TextFormField, 'Full name');
      await tester.ensureVisible(name);
      await tester.enterText(name, 'Marta Gil');
      await tester.ensureVisible(find.text('Create QR access'));
      await tester.tap(find.text('Create QR access'));
      await tester.pumpAndSettle();
      expect(choice, isA<MatManagerByQr>());
      expect((choice! as MatManagerByQr).name, 'Marta Gil');
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'the import starts with the template and the AI text on $device',
      (tester) async {
        var downloads = 0;
        var next = 0;
        await open(
          tester,
          size,
          Column(
            children: [
              const StepsBar(
                names: ['Template', 'Upload', 'Review'],
                current: 0,
              ),
              Expanded(
                child: TemplateStep(
                  onDownload: () => downloads++,
                  onNext: () => next++,
                ),
              ),
            ],
          ),
        );
        expect(find.text('Fill in the template'), findsOneWidget);
        await tester.tap(find.text('Download template'));
        await tester.scrollUntilVisible(
          find.textContaining('personal data'),
          200,
          scrollable: find.byType(Scrollable).last,
        );
        expect(find.textContaining('personal data'), findsOneWidget);
        await tester.scrollUntilVisible(
          find.text('I have it filled in'),
          200,
          scrollable: find.byType(Scrollable).last,
        );
        await tester.tap(find.text('I have it filled in'));
        await tester.pumpAndSettle();
        expect((downloads, next), (1, 1));
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('the podium and the results fit a phone with text at 200 %', (
    tester,
  ) async {
    await open(
      tester,
      sizes['phone']!,
      SingleChildScrollView(
        child: Column(
          children: [
            PodiumEditor(eventId: 'e1', settings: settings, ties: false),
            PodiumEditor(eventId: 'e1', settings: settings, ties: true),
          ],
        ),
      ),
      scale: 2,
    );
    expect(tester.takeException(), isNull);
    await open(
      tester,
      sizes['phone']!,
      const GroupResultsView(eventId: 'e1', query: '', pad: 16),
      scale: 2,
    );
    expect(tester.takeException(), isNull);
  });

  // Raul, 2026-12-18: a group's sheet from «Resultados»; the medal table sees only the medals.
  for (final MapEntry(key: device, value: size) in sizes.entries) {
    testWidgets('each group shows its points and warnings on $device', (
      tester,
    ) async {
      await open(
        tester,
        size,
        const GroupResultsView(eventId: 'e1', query: '', pad: 16),
      );
      expect(find.text('6 pts'), findsWidgets);
      expect(find.text('1 warning'), findsOneWidget);
      expect(find.text('See standings'), findsNWidgets(2));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      expect(tester.takeException(), isNull);
    });

    testWidgets('the medal table sees only the medals on $device', (
      tester,
    ) async {
      await open(
        tester,
        size,
        const GroupResultsView(eventId: 'e1', query: '', pad: 16),
        permissions: const {EventPermission.view, EventPermission.podiums},
      );
      expect(find.text('Ana Test'), findsOneWidget);
      expect(find.text('See standings'), findsNothing);
      expect(find.text('6 pts'), findsNothing);
      expect(find.text('1 warning'), findsNothing);
      // Nor do they settle the tie.
      expect(find.textContaining('Settle place'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('on a wide window the sheet opens beside the list', (
    tester,
  ) async {
    await open(
      tester,
      sizes['desktop']!,
      const GroupResultsView(eventId: 'e1', query: '', pad: 16),
    );
    await tester.tap(find.text('See standings').first);
    await tester.pumpAndSettle();

    expect(find.text('4-7 años, group 1'), findsOneWidget);
    expect(find.text('Pts'), findsOneWidget);
    await tester.tap(find.byTooltip('Close the standings'));
    await tester.pumpAndSettle();
    expect(find.text('Pts'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
