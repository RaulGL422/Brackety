import 'dart:math';

import 'package:flutter/widgets.dart';

/// How much bigger than on a phone the scoreboard draws: 1 on a phone, up to 1.5 on a computer
/// or a tablet, so the text, the buttons and the icons keep their proportion to the screen
/// instead of floating small in large cards (Raul, 2026-12-07).
class BoardScale extends InheritedWidget {
  const BoardScale({super.key, required this.factor, required super.child});

  final double factor;

  /// From the window: a phone (either way round) stays at 1.
  static double fit(Size size) {
    final landscape = size.width > size.height;
    final factor = landscape
        ? min(size.height / 660, size.width / 1100)
        : min(size.width / 420, size.height / 900);
    return factor.clamp(1.0, 1.5);
  }

  static double of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<BoardScale>()?.factor ?? 1;

  @override
  bool updateShouldNotify(BoardScale oldWidget) => oldWidget.factor != factor;
}
