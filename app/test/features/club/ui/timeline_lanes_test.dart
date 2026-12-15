import 'package:brackety/features/club/ui/day_timeline.dart';
import 'package:brackety/features/events/data/mat_overview.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final start = DateTime(2027, 3, 6, 10);
  double x(DateTime t) => t.difference(start).inMinutes.toDouble();
  Stretch at(int group, int from, int to) => Stretch(
    group: group,
    from: start.add(Duration(minutes: from)),
    to: start.add(Duration(minutes: to)),
    state: StretchState.todo,
  );

  test('groups one after another share a lane', () {
    expect(timelineLanes([at(1, 0, 20), at(2, 30, 50)], x), [0, 0]);
  });

  test('groups at the same time on a mat stack', () {
    expect(timelineLanes([at(1, 0, 40), at(2, 10, 30), at(3, 20, 60)], x), [
      0,
      1,
      2,
    ]);
  });

  test(
    'a group too close to the last one moves down, then the lane is reused',
    () {
      expect(timelineLanes([at(2, 22, 40), at(1, 0, 20), at(3, 45, 60)], x), [
        1,
        0,
        0,
      ]);
    },
  );
}
