import 'package:brackety/features/club/ui/participants_tab.dart';
import 'package:brackety/features/events/data/club_repository.dart';
import 'package:brackety/features/events/data/event_settings.dart';
import 'package:brackety/features/events/data/measure_rules.dart';
import 'package:brackety/features/events/data/my_event.dart';
import 'package:brackety/features/events/data/participant.dart';
import 'package:brackety/features/events/state/club_providers.dart';
import 'package:brackety/features/events/state/events_providers.dart';
import 'package:brackety/l10n/gen/app_localizations.dart';
import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _Repository extends Fake implements ClubRepository {
  final deleted = <String>[];

  @override
  Future<EventSettings> settings(String eventId) async => EventSettings(
    name: 'Trofeo',
    date: DateTime(2026, 12, 20),
    managersByMat: const [],
    matManagers: const [],
    categories: const [],
    matchLength: const Duration(minutes: 2),
    pointsLimit: 0,
    attendancePoints: 0,
  );

  @override
  Future<void> deleteParticipant(String eventId, String participantId) async =>
      deleted.add(participantId);
}

/// Inscripciones (docs/producto/panel-club-rediseno.md, 6) at the three sizes.
void main() {
  const sizes = {
    'phone': Size(360, 800),
    'tablet': Size(800, 1280),
    'desktop': Size(1440, 900),
  };

  Participant person(
    String id,
    String first, {
    int? height,
    bool consent = true,
    String? club,
    bool paid = false,
  }) => Participant(
    id: id,
    firstName: first,
    lastName: 'Prueba',
    birthDate: DateTime(2016, 5, 1),
    guardianConsent: consent,
    age: 10,
    categoryName: '8-10',
    heightCm: height,
    organizationId: club == null ? null : 'o-$club',
    organizationName: club,
    paid: paid,
  );

  final people = [
    person('p1', 'Alba', height: 130, club: 'Sur', paid: true),
    person('p2', 'Bruno', club: 'Norte'),
    person('p3', 'Carla', height: 125, consent: false, club: 'Sur'),
  ];

  Future<_Repository> open(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final repository = _Repository();
    final event = MyEvent(
      id: 'e1',
      name: 'Trofeo',
      date: DateTime(2026, 12, 20),
      roles: {EventRole.club},
      permissions: {...EventPermission.values},
      measures: const MeasureRules(height: MeasureRequirement.required),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          clubRepositoryProvider.overrideWithValue(repository),
          myEventsProvider.overrideWith((ref) async => [event]),
          participantsProvider.overrideWith(
            (ref, _) async => [
              for (final p in people)
                if (!repository.deleted.contains(p.id)) p,
            ],
          ),
          groupNumbersProvider.overrideWith((ref, _) async => {'p1': 2}),
        ],
        child: MaterialApp(
          builder: (_, child) => ToastHost(child: child!),
          theme: lightTheme(),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...coreLocalizationsDelegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(body: ParticipantsTab(eventId: 'e1')),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return repository;
  }

  for (final MapEntry(key: device, value: size) in sizes.entries) {
    testWidgets('the club filters, opens and deletes an entry on $device', (
      tester,
    ) async {
      final repository = await open(tester, size);

      expect(find.text('3 entries'), findsOneWidget);
      expect(find.text('All 3'), findsOneWidget);
      expect(find.text('Not in a group 2'), findsOneWidget);
      // Bruno lacks the required height, Carla her guardian.
      expect(find.text('Missing details 2'), findsOneWidget);
      // Alba paid: the other two are still to pay.
      expect(find.text('Not paid 2'), findsOneWidget);
      expect(find.text('Height missing'), findsOneWidget);
      expect(find.text('Guardian missing'), findsOneWidget);
      expect(find.text('10 years · 8-10 · Sur'), findsNWidgets(2));

      await tester.tap(find.text('Missing details 2'));
      await tester.pumpAndSettle();
      expect(find.text('Alba Prueba'), findsNothing);
      await tester.tap(find.text('All 3'));
      await tester.enterText(find.byType(TextField), 'alb');
      await tester.pumpAndSettle();
      expect(find.text('Bruno Prueba'), findsNothing);

      await tester.tap(find.text('Alba Prueba'));
      await tester.pumpAndSettle();
      expect(find.textContaining('· Group 2'), findsOneWidget);
      final delete = find.text('Remove entry');
      await tester.scrollUntilVisible(
        delete,
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(delete);
      await tester.pumpAndSettle();
      expect(find.text('Delete Alba Prueba?'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Remove entry'));
      await tester.pumpAndSettle();

      expect(repository.deleted, ['p1']);
      expect(find.text('Alba Prueba'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('the menu holds import, and export for the club', (tester) async {
    await open(tester, sizes['desktop']!);

    await tester.tap(find.byTooltip('More actions'));
    await tester.pumpAndSettle();

    expect(find.text('Import from CSV'), findsOneWidget);
    expect(find.text('Export entries'), findsOneWidget);
  });
}
