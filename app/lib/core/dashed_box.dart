import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

/// A rounded box with a dashed edge: where something is still missing.
class DashedBox extends StatelessWidget {
  const DashedBox({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _Dashes(Theme.of(context).colorScheme.outline),
    child: Padding(padding: const EdgeInsets.all(AppSpacing.m), child: child),
  );
}

class _Dashes extends CustomPainter {
  const _Dashes(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final edge = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Offset.zero & size,
          const Radius.circular(AppRadius.xl),
        ),
      );
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke;
    for (final line in edge.computeMetrics()) {
      for (var at = 0.0; at < line.length; at += 8) {
        canvas.drawPath(line.extractPath(at, at + 4), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_Dashes old) => old.color != color;
}
