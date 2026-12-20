import 'package:brackety/core/settings_style.dart';
import 'package:brackety/features/club/ui/category_page.dart';
import 'package:brackety/features/events/data/category_division.dart';
import 'package:brackety/features/events/data/event_category.dart';
import 'package:brackety/features/events/data/event_test.dart';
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

  List<EventCategory>? popped;

  Future<void> open(
    WidgetTester tester,
    Size size, {
    List<EventCategory> initial = const [],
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
            onPressed: () async =>
                popped = await Navigator.of(context).push<List<EventCategory>>(
                  MaterialPageRoute(
                    builder: (_) => CategoryPage(
                      initial: initial,
                      taken: taken,
                      format: format,
                      tests: [
                        for (final name in ['Katas', 'Combate'])
                          EventTest(
                            id: name,
                            name: name,
                            matchLength: const Duration(minutes: 2),
                            pointsLimit: 0,
                            scoring: const {'actions': <Object>[]},
                          ),
                      ],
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
    final field = find
        .ancestor(
          of: find.text(label),
          matching: find.byWidgetPredicate(
            (w) => w is LabeledField || w is TextFormField,
          ),
        )
        .first;
    await tester.ensureVisible(field);
    await tester.enterText(field, text);
    await tester.pumpAndSettle();
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    if (find.text(text).evaluate().isEmpty) {
      await tester.scrollUntilVisible(
        find.text(text),
        200,
        scrollable: find
            .descendant(
              of: find.byType(ListView).last,
              matching: find.byType(Scrollable),
            )
            .first,
      );
    }
    final finder = find.text(text).first;
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  const women = CategoryDivision(measure: DivisionMeasure.sex, sex: Sex.female);
  const men = CategoryDivision(measure: DivisionMeasure.sex, sex: Sex.male);
  const upTo30 = CategoryDivision(measure: DivisionMeasure.weight, upTo: 30);
  const over30 = CategoryDivision(measure: DivisionMeasure.weight, over: 30);
  const band = [
    EventCategory(
      id: 'a',
      name: 'Infantil Mujer -30 kg',
      minAge: 7,
      maxAge: 9,
      divisions: [women, upTo30],
    ),
    EventCategory(
      id: 'b',
      name: 'Infantil Mujer +30 kg',
      minAge: 7,
      maxAge: 9,
      divisions: [women, over30],
    ),
    EventCategory(
      id: 'c',
      name: 'Infantil Hombre -30 kg',
      minAge: 7,
      maxAge: 9,
      divisions: [men, upTo30],
    ),
    EventCategory(
      id: 'd',
      name: 'Infantil Hombre +30 kg',
      minAge: 7,
      maxAge: 9,
      divisions: [men, over30],
    ),
  ];

  for (final MapEntry(:key, :value) in sizes.entries) {
    testWidgets('$key: a band shows its levels and what they make', (
      tester,
    ) async {
      await open(tester, value, initial: band);
      expect(find.text('Infantil'), findsWidgets);
      expect(find.text('Por sexo'), findsOneWidget);
      expect(find.text('Por peso'), findsOneWidget);
      expect(find.text('Añadir nivel'), findsOneWidget);
      await tester.ensureVisible(find.text('Así queda'));
      expect(find.text('Hasta 30 kg'), findsWidgets);
      expect(find.text('Más de 30 kg'), findsWidgets);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('saving a band keeps each category as it was', (tester) async {
    final own = [
      for (final c in band)
        EventCategory(
          id: c.id,
          name: c.name,
          minAge: c.minAge,
          maxAge: c.maxAge,
          matMode: c.id == 'b' ? MatMode.shared : MatMode.own,
          divisions: c.divisions,
        ),
    ];
    await open(tester, sizes['desktop']!, initial: own);
    await tester.scrollUntilVisible(
      find.text('Guardar'),
      200,
      scrollable: find
          .descendant(
            of: find.byType(ListView).last,
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tapText(tester, 'Guardar');
    expect(popped!.map((c) => c.id), ['a', 'b', 'c', 'd']);
    expect(popped!.map((c) => c.name), band.map((c) => c.name));
    expect(popped![1].matMode, MatMode.shared);
    expect(popped![0].matMode, MatMode.own);
  });

  testWidgets('a new category with no levels is one and accepts', (
    tester,
  ) async {
    await open(tester, sizes['phone']!);
    await type(tester, 'Nombre', 'Infantil');
    expect(find.text('Añadir nivel'), findsOneWidget);
    expect(find.text('Así queda'), findsNothing);
    await tapText(tester, 'Guardar');
    expect(find.text('abrir'), findsOneWidget);
  });

  testWidgets('a category that clashes cannot be saved', (tester) async {
    const taken = EventCategory(
      id: 'c1',
      name: 'Infantil Mujer',
      minAge: 7,
      maxAge: 9,
      divisions: [women],
    );
    await open(
      tester,
      sizes['phone']!,
      taken: const [taken],
      initial: const [
        EventCategory(id: 'x', name: 'Otra', minAge: 8, maxAge: 10),
      ],
    );
    expect(
      find.textContaining('Coincide con «Infantil Mujer»'),
      findsOneWidget,
    );
    await tester.scrollUntilVisible(
      find.text('Guardar'),
      200,
      scrollable: find
          .descendant(
            of: find.byType(ListView).last,
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(
      tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, 'Guardar'))
          .onPressed,
      isNull,
    );
  });

  testWidgets('with tests, the category says which it plays', (tester) async {
    await open(tester, sizes['phone']!, format: false);
    await tapText(tester, 'Pruebas');
    await tester.tap(find.widgetWithText(CheckboxListTile, 'Combate'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(CheckboxListTile, 'Katas'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Combate · Katas'), findsOneWidget);
  });
}
