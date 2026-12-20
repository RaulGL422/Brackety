import 'package:brackety/core/settings_style.dart';
import 'package:brackety/features/club/ui/settings_tab.dart';
import 'package:brackety/features/events/data/event_settings.dart';
import 'package:brackety/features/events/data/my_event.dart';
import 'package:brackety/features/events/data/staff_member.dart';
import 'package:brackety/features/events/state/events_providers.dart';
import 'package:brackety/features/staff/data/staff_repository.dart';
import 'package:brackety/features/staff/data/temporary_access.dart';
import 'package:brackety/features/staff/state/staff_people.dart';
import 'package:brackety/l10n/gen/app_localizations.dart';
import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/staff_fakes.dart';

/// «Ajustes › Personal» as pages: the list, a person and «Añadir persona», at the three sizes.
void main() {
  const sizes = {
    'phone': Size(360, 800),
    'tablet': Size(800, 1280),
    'desktop': Size(1440, 900),
  };

  const matManager = StaffMember(
    id: 'r1',
    username: 'arbitro1',
    personName: 'Juan Pérez',
    roles: ['MAT_MANAGER'],
    permissions: {EventPermission.ownMat},
  );
  const helper = StaffMember(
    id: 'h1',
    username: 'ayudante2',
    roles: ['GROUPER'],
    permissions: {EventPermission.view, EventPermission.podiums},
  );
  const byQr = StaffMember(
    id: 'q1',
    username: 'marta.ruiz.4821',
    personName: 'Marta Ruiz',
    roles: ['MAT_MANAGER'],
    permissions: {EventPermission.ownMat},
  );
  const waitingAccess = TemporaryAccess(
    id: 'a1',
    accountId: 'q1',
    name: 'Marta Ruiz',
    role: StaffRole.matManager,
    waiting: true,
    ended: false,
  );

  final settings = EventSettings(
    name: 'Trofeo',
    date: DateTime(2026, 12, 20),
    managersByMat: const ['r1', null],
    matManagers: const [matManager],
    staff: const [matManager, helper, byQr],
    categories: const [],
    matchLength: const Duration(minutes: 2),
    pointsLimit: 0,
    attendancePoints: 0,
  );

  Future<void> open(WidgetTester tester, Size size, String? item) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          staffRepositoryProvider.overrideWithValue(
            FakeStaffRepository(
              pending: const [
                Invitation(
                  id: 'i1',
                  email: 'mesa@ejemplo.test',
                  role: StaffRole.grouper,
                  expired: false,
                ),
              ],
            ),
          ),
          temporaryAccessesProvider.overrideWith(
            (ref, _) async => [waitingAccess],
          ),
          isCompetitionProvider.overrideWith((ref, _) => true),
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
              padding: const EdgeInsets.all(16),
              children: [
                StaffSettings(eventId: 'e1', settings: settings, item: item),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> accessible(WidgetTester tester) async {
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    expect(tester.takeException(), isNull);
  }

  test('mat managers, helpers and who has not come in yet apart', () {
    final people = staffPeople(settings.staff, const [waitingAccess]);
    expect(people.matManagers, [matManager]);
    expect(people.helpers, [helper]);
    expect(people.waiting, [byQr]);
    expect(accessOf(byQr, const [waitingAccess]), waitingAccess);
    expect(accessOf(helper, const [waitingAccess]), isNull);
  });

  for (final MapEntry(key: device, value: size) in sizes.entries) {
    testWidgets('the list groups the staff on $device', (tester) async {
      await open(tester, size, null);

      expect(find.text('Mat managers'), findsOneWidget);
      expect(find.text('Juan Pérez'), findsOneWidget);
      expect(find.text('Mat 1'), findsOneWidget);
      expect(find.text('Helpers'), findsOneWidget);
      expect(find.text('ayudante2'), findsOneWidget);
      expect(find.text('Not in yet'), findsOneWidget);
      expect(find.text('Marta Ruiz'), findsOneWidget);
      expect(find.text('mesa@ejemplo.test'), findsOneWidget);
      expect(find.byTooltip('Cancel invitation'), findsOneWidget);
      expect(find.textContaining('Mats without a mat manager: 2'), findsOne);
      expect(find.text('Nobody but the club can create groups.'), findsOne);
      expect(find.text('Add person'), findsOneWidget);
      await accessible(tester);
    });

    testWidgets('a person by QR shows their access on $device', (tester) async {
      await open(tester, size, 'q1');

      expect(find.textContaining('marta.ruiz.4821'), findsOneWidget);
      expect(find.text('QR access'), findsOneWidget);
      expect(find.text('New QR and password'), findsOneWidget);
      expect(find.text('What they do'), findsOneWidget);
      expect(find.text('What they may do'), findsOneWidget);
      expect(find.widgetWithText(FilledButton, 'Save'), findsOneWidget);
      expect(find.text('Remove from staff'), findsOneWidget);
      await accessible(tester);
    });

    testWidgets('a kind ticks its permissions on $device', (tester) async {
      await open(tester, size, 'h1');
      expect(find.text('QR access'), findsNothing);

      final groups = find.text('Group maker');
      await tester.ensureVisible(groups);
      await tester.pumpAndSettle();
      await tester.tap(groups);
      await tester.pumpAndSettle();

      final box = tester.widget<CheckboxListTile>(
        find.widgetWithText(CheckboxListTile, 'Create and undo groups'),
      );
      expect(box.value, isTrue);
      await accessible(tester);
    });

    testWidgets('adding someone asks how they come in on $device', (
      tester,
    ) async {
      await open(tester, size, 'new');

      expect(find.text('By QR'), findsOneWidget);
      expect(find.text('By email'), findsOneWidget);
      final create = find.ancestor(
        of: find.text('Create QR'),
        matching: find.bySubtype<FilledButton>(),
      );
      expect(tester.widget<FilledButton>(create).onPressed, isNull);

      await tester.tap(find.text('By email'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(LabeledField, 'Email'), findsOneWidget);
      expect(find.text('Send invitation'), findsOneWidget);
      await accessible(tester);
    });
  }

  testWidgets('the texts fit at 200 % on a phone', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    for (final item in [null, 'q1', 'new']) {
      await open(tester, sizes['phone']!, item);
      expect(tester.takeException(), isNull);
    }
  });
}
