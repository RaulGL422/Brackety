import 'package:brackety_admin/features/events/state/events_controller.dart';
import 'package:brackety_admin/features/import_event/data/import_event_api.dart';
import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fakes.dart';
import '../events/events_screen_test.dart' show FakeEventsApi;

const _summary = ImportSummary(
  name: 'XIV Trofeo de Navidad',
  categories: ['4-7 años', '8-10 años', '11-13 años'],
  tests: 6,
  testRulebooks: 6,
  mats: 3,
  rulebook: false,
  participants: 24,
  staff: 5,
  organizations: 3,
  results: false,
);

class FakeImportEventApi implements ImportEventApi {
  FakeImportEventApi({this.invalidFile = false});

  final bool invalidFile;
  final created = <String>[];

  @override
  Future<List<ClubAccount>> clubs(String query) async => const [
    ClubAccount(id: 'c1', email: 'club1', organization: 'C.D. Ejemplo Navidad'),
  ];

  @override
  Future<ImportSummary> preview(List<int> file) async {
    if (invalidFile) {
      throw dioError(400, data: {'detail': 'Not a valid event file'});
    }
    return _summary;
  }

  @override
  Future<ImportSummary> create(
    List<int> file, {
    required String accountId,
    required String name,
    required DateTime date,
  }) async {
    created.add('$accountId $name ${date.toIso8601String().substring(0, 10)}');
    return const ImportSummary(
      eventId: 'e-new',
      name: 'XIV Trofeo de Navidad',
      categories: [],
      tests: 6,
      testRulebooks: 6,
      mats: 3,
      rulebook: false,
      participants: 24,
      staff: 5,
      organizations: 3,
      results: false,
    );
  }
}

void main() {
  Future<FakeImportEventApi> open(
    WidgetTester tester, {
    bool invalidFile = false,
  }) async {
    final api = FakeImportEventApi(invalidFile: invalidFile);
    await pumpAdmin(
      tester,
      location: '/events',
      overrides: [
        eventsApiProvider.overrideWithValue(FakeEventsApi()),
        importEventApiProvider.overrideWithValue(api),
        pickFilesProvider.overrideWithValue(
          ({required accept, required multiple}) async => [
            const PickedFile(
              name: 'xiv-trofeo-de-navidad-2026-12-20.brackety',
              bytes: [1, 2, 3],
            ),
          ],
        ),
      ],
    );
    await tapText(tester, 'Import event');
    return api;
  }

  for (final MapEntry(key: device, value: size) in screenSizes.entries) {
    testWidgets('a club gets the event from a file on $device', (tester) async {
      useSize(tester, size);
      final api = await open(tester);

      expect(
        find.text(
          'Choose the file, the account, the name and the date to go on.',
        ),
        findsOneWidget,
      );
      await tapText(tester, 'Choose file (.brackety or .zip)');
      expect(find.text('What comes'), findsOneWidget);
      expect(
        find.text('3 categories: 4-7 años, 8-10 años, 11-13 años'),
        findsOneWidget,
      );
      expect(find.text('6 tests, 6 with rulebook'), findsOneWidget);
      expect(find.text('24 participants'), findsOneWidget);
      expect(find.text('Event rulebook: not included'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextField, 'Search by email or club name'),
        'club',
      );
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      final club = find.widgetWithText(ListTile, 'club1');
      await tester.ensureVisible(club);
      await tester.pumpAndSettle();
      await tester.tap(club);
      await tester.pumpAndSettle();
      expect(find.text('C.D. Ejemplo Navidad'), findsOneWidget);

      // The date starts empty, so it is never the package's by mistake.
      await tapText(tester, 'Choose date');
      await tapText(tester, 'OK');
      await tester.ensureVisible(find.text('Create event in club1'));
      await tapText(tester, 'Create event in club1');

      expect(api.created, ['c1 XIV Trofeo de Navidad 2026-11-02']);
      expect(find.text("Event created in club1's account"), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tapText(tester, 'See the event');
      expect(find.byType(Dialog), findsNothing);
      expect(find.text('Fase 1'), findsWidgets);
    });
  }

  testWidgets('a file that is not a package says so and creates nothing', (
    tester,
  ) async {
    useSize(tester, screenSizes['desktop']!);
    final api = await open(tester, invalidFile: true);

    await tapText(tester, 'Choose file (.brackety or .zip)');

    expect(
      find.text(
        'This file is not a Brackety package. Export the event again with «Export package».',
      ),
      findsOneWidget,
    );
    expect(find.text('What comes'), findsNothing);
    final create = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Create event'),
    );
    expect(create.onPressed, isNull);
    expect(api.created, isEmpty);
  });
}
