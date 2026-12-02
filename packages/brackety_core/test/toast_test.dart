import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('a notice with an action runs it once and closes', (
    tester,
  ) async {
    var undone = 0;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: coreLocalizationsDelegates,
        builder: (_, child) => ToastHost(child: child!),
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Toasts.of(context).show(
                'Grupo 2 creado: va al tapiz 1',
                action: (label: 'Deshacer', onPressed: () => undone++),
              ),
              child: const Text('crear'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('crear'));
    await tester.pumpAndSettle();
    expect(find.text('Grupo 2 creado: va al tapiz 1'), findsOneWidget);

    await tester.tap(find.text('Deshacer'));
    await tester.pumpAndSettle();
    expect(undone, 1);
    expect(find.text('Grupo 2 creado: va al tapiz 1'), findsNothing);
  });
}
