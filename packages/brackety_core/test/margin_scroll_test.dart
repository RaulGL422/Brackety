import 'dart:async';

import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final controller = ScrollController();

  Future<void> page(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        builder: (_, child) => MarginScroll(child: child!),
        home: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: ListView(
              controller: controller,
              children: [for (var i = 0; i < 100; i++) Text('$i')],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> wheel(WidgetTester tester, Offset at) async {
    final mouse = TestPointer(1, PointerDeviceKind.mouse);
    await tester.sendEventToBinding(mouse.hover(at));
    await tester.sendEventToBinding(mouse.scroll(const Offset(0, 100)));
    await tester.pump();
  }

  testWidgets('the wheel over an empty margin scrolls the page', (
    tester,
  ) async {
    await page(tester);
    await wheel(tester, const Offset(20, 400));
    expect(controller.offset, 100);
  });

  testWidgets('the wheel over the list scrolls it once', (tester) async {
    await page(tester);
    controller.jumpTo(0);
    await wheel(tester, const Offset(720, 400));
    expect(controller.offset, 100);
  });

  testWidgets('a dialog on top keeps the page still', (tester) async {
    await page(tester);
    controller.jumpTo(0);
    unawaited(
      showDialog<void>(
        context: tester.element(find.text('0')),
        builder: (_) => const AlertDialog(content: Text('hi')),
      ),
    );
    await tester.pumpAndSettle();
    await wheel(tester, const Offset(20, 400));
    expect(controller.offset, 0);
  });
}
