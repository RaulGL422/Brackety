import 'package:brackety/features/events/data/my_event.dart';
import 'package:brackety/features/staff/ui/permission_picker.dart';
import 'package:brackety/l10n/gen/app_localizations.dart';
import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('each set of permissions is the kind it matches exactly', () {
    expect(PermissionPreset.of({}), isNull);
    expect(PermissionPreset.of({EventPermission.ownMat}), PermissionPreset.mat);
    expect(
      PermissionPreset.of({EventPermission.podiums, EventPermission.view}),
      PermissionPreset.podiums,
    );
    expect(
      PermissionPreset.of({EventPermission.ownMat, EventPermission.podiums}),
      PermissionPreset.custom,
    );
    // Raul, 2026-12-14: the event's administrator does not download personal data.
    expect(
      PermissionPreset.admin.permissions,
      isNot(contains(EventPermission.personalData)),
    );
  });

  // Raul, 2026-12-18: a group maker made the medal presenter must lose the groups.
  testWidgets('another kind replaces the boxes; custom keeps them', (
    tester,
  ) async {
    final chosen = {...PermissionPreset.groups.permissions};
    await _pump(tester, chosen);
    expect(find.text('Group maker'), findsOneWidget);
    expect(find.byType(CheckboxListTile), findsNothing);

    await tester.tap(find.text('Group maker'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Medal presenter').last);
    await tester.pumpAndSettle();
    expect(chosen, {EventPermission.podiums, EventPermission.view});

    await tester.tap(find.text('Medal presenter'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Custom').last);
    await tester.pumpAndSettle();
    expect(chosen, {EventPermission.podiums, EventPermission.view});
    expect(find.byType(CheckboxListTile), findsNWidgets(12));
  });

  testWidgets(
    'custom boxes: moving groups needs the mat, reviews bring seeing',
    (tester) async {
      final chosen = {EventPermission.ownMat, EventPermission.moveGroups};
      await _pump(tester, chosen);
      expect(find.byType(CheckboxListTile), findsNWidgets(12));

      await tester.tap(find.text('Run their mat'));
      await tester.pump();
      expect(chosen, isEmpty);

      final reviews = find.text(
        'Resolve matches in review and import a device\'s actions (CSV)',
      );
      await tester.ensureVisible(reviews);
      await tester.tap(reviews);
      await tester.pump();
      expect(chosen, {EventPermission.reviews, EventPermission.view});
      expect(
        find.text('Comes with the panel, the reviews or the podiums'),
        findsOneWidget,
      );
    },
  );
}

Future<void> _pump(WidgetTester tester, Set<EventPermission> chosen) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: lightTheme(),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...coreLocalizationsDelegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: SingleChildScrollView(
          child: StatefulBuilder(
            builder: (context, setState) => PermissionPicker(
              chosen: chosen,
              onChanged: () => setState(() {}),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}
