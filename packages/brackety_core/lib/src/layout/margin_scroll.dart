import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

/// The mouse wheel over an empty margin (beside a page capped in width) scrolls the page next
/// to it, as on any web page. Wheels over a list still go to that list first.
class MarginScroll extends StatelessWidget {
  const MarginScroll({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Listener(
    onPointerSignal: (event) {
      if (event is! PointerScrollEvent) return;
      GestureBinding.instance.pointerSignalResolver.register(event, (e) {
        final position = scrollBeside(context, e.position);
        position?.pointerScroll((e as PointerScrollEvent).scrollDelta.dy);
      });
    },
    child: child,
  );
}

/// The vertical scroll of the current page that spans [point]'s height and sits nearest to it.
ScrollPosition? scrollBeside(BuildContext root, Offset point) {
  ScrollPosition? best;
  var bestDistance = double.infinity;
  void visit(Element element) {
    if (element is StatefulElement && element.state is ScrollableState) {
      final state = element.state as ScrollableState;
      final box = element.findRenderObject();
      if (axisDirectionToAxis(state.axisDirection) == Axis.vertical &&
          state.position.maxScrollExtent > 0 &&
          box is RenderBox &&
          box.hasSize) {
        final rect = box.localToGlobal(Offset.zero) & box.size;
        final distance = point.dx < rect.left
            ? rect.left - point.dx
            : point.dx > rect.right
            ? point.dx - rect.right
            : 0.0;
        if (point.dy >= rect.top &&
            point.dy < rect.bottom &&
            distance < bestDistance &&
            _onTop(root, box, Offset(_inside(point.dx, rect), point.dy))) {
          best = state.position;
          bestDistance = distance;
        }
      }
    }
    element.visitChildElements(visit);
  }

  root.visitChildElements(visit);
  return best;
}

double _inside(double x, Rect rect) => x.clamp(rect.left, rect.right - 1);

/// Seen and not covered: hidden tabs, pages under another and dialogs don't get the pointer.
bool _onTop(BuildContext root, RenderBox box, Offset at) {
  final result = HitTestResult();
  GestureBinding.instance.hitTestInView(result, at, View.of(root).viewId);
  return result.path.any((entry) => entry.target == box);
}
