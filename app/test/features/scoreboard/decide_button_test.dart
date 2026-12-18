import 'package:brackety/features/scoreboard/ui/corner_cells.dart';
import 'package:brackety/l10n/gen/app_localizations.dart';
import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> pump(
    WidgetTester tester,
    ThemeData theme,
    CompetitorColor color,
  ) => tester.pumpWidget(
    MaterialApp(
      theme: theme,
      locale: const Locale('es'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: DecideButton(
          color: color,
          name: 'Lucía',
          how: 'por decisión del encargado',
          semantics: 'Gana Lucía',
          onPressed: () {},
        ),
      ),
    ),
  );

  Color? ink(WidgetTester tester, String text) =>
      tester.widget<Text>(find.text(text)).style?.color;

  testWidgets(
    'the name keeps the corner ink whatever the theme (Raul, 2026-12-18)',
    (tester) async {
      for (final (theme, color) in [
        (darkTheme(), CompetitorColor.red),
        (lightTheme(), CompetitorColor.white),
      ]) {
        await pump(tester, theme, color);
        expect(ink(tester, 'Gana Lucía'), color.color);
        expect(ink(tester, 'por decisión del encargado'), color.color);
      }
    },
  );
}
