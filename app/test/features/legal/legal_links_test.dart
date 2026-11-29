import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fakes.dart';
import '../auth/auth_app.dart';

const _footer = [
  'Privacy',
  'Terms',
  'Cookies',
  'Legal notice',
  'Software licenses',
];

void main() {
  for (final location in ['/login', '/register']) {
    testWidgets('$location has the legal footer', (tester) async {
      await pumpAuthApp(tester, FakeAuthApi(), location: location);

      for (final label in _footer) {
        expect(find.widgetWithText(TextButton, label), findsOneWidget);
      }
    });
  }

  for (final MapEntry(key: device, value: size) in screenSizes.entries) {
    testWidgets('the footer fits and opens a page and back on $device', (
      tester,
    ) async {
      useSize(tester, size);
      await pumpAuthApp(tester, FakeAuthApi());

      await tapText(tester, 'Cookies');
      expect(find.text('cookies (en)'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();
      expect(find.text('Create an account'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('"Software licenses" opens the licenses page', (tester) async {
    await pumpAuthApp(tester, FakeAuthApi());

    await tapText(tester, 'Software licenses');

    expect(find.byType(LicensePage), findsOneWidget);
  });

  testWidgets('my account lists the legal documents', (tester) async {
    await pumpAuthApp(
      tester,
      FakeAuthApi(signedIn: true),
      location: '/settings/legal',
    );
    await tester.scrollUntilVisible(
      find.widgetWithText(ListTile, 'Legal notice'),
      200,
      scrollable: find.byType(Scrollable).first,
    );

    for (final title in [
      'Privacy policy',
      'Terms of use',
      'Cookie policy',
      'Legal notice',
    ]) {
      expect(find.widgetWithText(ListTile, title), findsOneWidget);
    }

    await tapText(tester, 'Terms of use');
    expect(find.text('terms (en)'), findsOneWidget);
  });

  // The licenses are the app's, not the account's: they moved to «Ajustes de la app».
  testWidgets('app settings list the software licenses', (tester) async {
    await pumpAuthApp(
      tester,
      FakeAuthApi(signedIn: true),
      location: '/app-settings',
    );
    await tester.scrollUntilVisible(
      find.widgetWithText(ListTile, 'Software licenses'),
      200,
      scrollable: find.byType(Scrollable).first,
    );

    expect(find.widgetWithText(ListTile, 'Software licenses'), findsOneWidget);
    expect(find.widgetWithText(ListTile, 'Privacy policy'), findsNothing);
  });
}
