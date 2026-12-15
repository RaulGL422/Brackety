import 'package:brackety/features/grouping/ui/group_created_dialog.dart';
import 'package:brackety/l10n/gen/app_localizations.dart';
import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<GroupCreatedChoice?> open(
    WidgetTester tester, {
    required int left,
    ThemeData? theme,
  }) async {
    GroupCreatedChoice? choice;
    await tester.pumpWidget(
      MaterialApp(
        theme: theme ?? lightTheme(),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...coreLocalizationsDelegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async => choice = await showGroupCreated(
                context,
                number: 4,
                category: '4-7 años',
                matNumber: 1,
                members: const [
                  (name: 'Mateo Ruiz García', club: 'Club Budo Sur'),
                  (name: 'Lucía Gómez Ruiz', club: null),
                ],
                left: left,
                canUndo: true,
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    return choice;
  }

  testWidgets('the last group of the category offers another category', (
    tester,
  ) async {
    await open(tester, left: 0);

    expect(find.text('Everyone in 4-7 años has a group.'), findsOneWidget);
    await tester.tap(find.text('Go to another category'));
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsNothing);
  });

  for (final dark in [false, true]) {
    testWidgets(
      'on a phone with text at 200% nothing overflows (dark: $dark)',
      (tester) async {
        tester.view.physicalSize = const Size(360, 800);
        tester.view.devicePixelRatio = 1;
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

        await open(tester, left: 3, theme: dark ? darkTheme() : lightTheme());

        expect(find.text('Club Budo Sur'), findsOneWidget);
        expect(find.text('Goes to Mat 1'), findsOneWidget);
        expect(tester.takeException(), isNull);
        await expectLater(tester, meetsGuideline(textContrastGuideline));
      },
    );
  }
}
