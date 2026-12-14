import 'package:brackety/features/events/data/category_division.dart';
import 'package:brackety/features/setup/data/setup_draft.dart';
import 'package:brackety/features/setup/ui/steps_categories.dart';
import 'package:brackety/l10n/gen/app_localizations.dart';
import 'package:brackety/l10n/gen/app_localizations_es.dart';
import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final es = AppLocalizationsEs();

  test('limits make the classes of martial arts', () {
    final classes = CategoryDivision.fromLimits(DivisionMeasure.weight, [
      40,
      30,
    ]);
    expect([for (final c in classes) c.label], ['-30 kg', '-40 kg', '+40 kg']);
    expect(CategoryDivision.apart(classes[0], classes[1]), isTrue);
    expect(CategoryDivision.apart(classes[0], null), isFalse);
  });

  Future<SetupDraft> pump(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final draft = SetupDraft(mode: SetupMode.tournament)
      ..categories = [SetupCategory(name: 'Alevín', minAge: 10, maxAge: 11)];
    await tester.pumpWidget(
      MaterialApp(
        theme: lightTheme(),
        locale: const Locale('es'),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...coreLocalizationsDelegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: ToastHost(
          child: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) => SingleChildScrollView(
                child: CategoriesStep(
                  draft: draft,
                  changed: () => setState(() {}),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text(es.categoryAdd));
    await tester.pumpAndSettle();
    return draft;
  }

  Future<void> type(WidgetTester tester, String label, String text) async {
    await tester.enterText(find.widgetWithText(TextField, label).first, text);
    await tester.pump();
  }

  const sizes = {
    'phone': Size(360, 800),
    'tablet': Size(800, 1280),
    'desktop': Size(1440, 900),
  };
  for (final MapEntry(key: device, value: size) in sizes.entries) {
    testWidgets(
      'a clash shows as it is typed and weight splits it on $device',
      (tester) async {
        final draft = await pump(tester, size);
        await type(tester, es.categoryNameLabel, 'Infantil');
        await type(tester, es.categoryMinAge, '11');
        await type(tester, es.categoryMaxAge, '13');

        expect(find.text(es.categoryClash('Alevín')), findsOneWidget);
        final save = find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byType(FilledButton),
        );
        expect(tester.widget<FilledButton>(save).onPressed, isNull);

        await type(tester, es.categoryMinAge, '12');
        await tester.tap(find.text(es.divisionWeight));
        await tester.pumpAndSettle();
        await type(tester, es.divisionLimits('kg'), '40, 50');
        expect(find.text('Infantil +50 kg'), findsOneWidget);

        await tester.tap(find.text(es.categoryAddSeveral(3)));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(
          [for (final c in draft.categories) c.name],
          ['Alevín', 'Infantil -40 kg', 'Infantil -50 kg', 'Infantil +50 kg'],
        );
        expect(draft.categories[2].division?.over, 40);
      },
    );
  }
}
