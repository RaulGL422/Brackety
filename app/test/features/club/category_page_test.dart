import 'package:brackety/features/club/ui/category_page.dart';
import 'package:brackety/features/events/data/category_division.dart';
import 'package:brackety/features/events/data/event_category.dart';
import 'package:brackety/features/events/data/podium_rules.dart';
import 'package:brackety/features/events/data/sex.dart';
import 'package:brackety/l10n/gen/app_localizations.dart';
import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// A category as a page, not a dialog (docs/producto/ajustes-rediseno.md, sesión 2).
void main() {
  const sizes = {
    'phone': Size(360, 800),
    'tablet': Size(800, 1280),
    'desktop': Size(1440, 900),
  };

  Future<void> open(
    WidgetTester tester,
    Size size, {
    EventCategory? initial,
    List<EventCategory> taken = const [],
    bool format = true,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: lightTheme(),
        locale: const Locale('es'),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...coreLocalizationsDelegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.of(context).push<List<EventCategory>>(
              MaterialPageRoute(
                builder: (_) => CategoryPage(
                  initial: initial,
                  taken: taken,
                  format: format,
                  testNames: const ['Katas', 'Combate'],
                  teams: true,
                  eventPodium: PodiumRules.standard,
                ),
              ),
            ),
            child: const Text('abrir'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
  }

  Future<void> type(WidgetTester tester, String label, String text) async {
    final field = find.widgetWithText(TextFormField, label).first;
    await tester.ensureVisible(field);
    await tester.enterText(field, text);
    await tester.pumpAndSettle();
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    final finder = find.text(text).first;
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  for (final MapEntry(:key, :value) in sizes.entries) {
    testWidgets('$key: a new category split by sex and weight makes six', (
      tester,
    ) async {
      await open(tester, value);
      await type(tester, 'Nombre', 'Infantil');
      await type(tester, 'Desde', '7');
      await type(tester, 'Hasta', '9');
      await tapText(tester, 'Dividir en varias categorías');
      await tapText(tester, 'Separar mujeres y hombres');
      await type(tester, 'Límites de peso (kg)', '30, 40');
      expect(find.textContaining('Se crearán 6 categorías'), findsOneWidget);
      expect(find.textContaining('Infantil Mujer -30 kg'), findsOneWidget);

      await tapText(tester, 'Aceptar');
      expect(find.text('abrir'), findsOneWidget);
    });
  }

  testWidgets('a category that clashes cannot be accepted', (tester) async {
    const taken = EventCategory(
      id: 'c1',
      name: 'Infantil Mujer',
      minAge: 7,
      maxAge: 9,
      divisions: [
        CategoryDivision(measure: DivisionMeasure.sex, sex: Sex.female),
      ],
    );
    await open(tester, sizes['phone']!, taken: const [taken]);
    await type(tester, 'Nombre', 'Otra');
    await type(tester, 'Desde', '8');
    await type(tester, 'Hasta', '10');
    expect(
      find.textContaining('Coincide con «Infantil Mujer»'),
      findsOneWidget,
    );
    await tester.ensureVisible(find.text('Aceptar'));
    expect(
      tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, 'Aceptar'))
          .onPressed,
      isNull,
    );
    await tester.tap(find.text('Hombre'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Coincide con'), findsNothing);
  });

  testWidgets('with tests, the category says which it plays', (tester) async {
    await open(tester, sizes['phone']!, format: false);
    await tapText(tester, 'Pruebas');
    expect(find.textContaining('Juega: Katas, Combate'), findsOneWidget);
  });
}
