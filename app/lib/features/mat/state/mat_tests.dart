import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../match/data/mat_board.dart';

/// A category's tests on a mat: the names known from its matches, how many and which one it
/// plays now (null once all are played). Each category moves on at its own pace.
typedef CategoryTests = ({
  String category,
  Map<int, String> names,
  int tests,
  int? current,
});

/// The tests of each category on [board], in the order its groups first appear; none without tests.
List<CategoryTests> matTests(MatBoard board) {
  final categoryOf = {for (final g in board.groups) g.id: g.categoryName};
  final byCategory = <String, List<BoardMatch>>{};
  for (final m in board.matches) {
    if (m.testNumber == null || m.tests == null || m.test == null) continue;
    final category = categoryOf[m.groupId];
    if (category == null) continue;
    byCategory.putIfAbsent(category, () => []).add(m);
  }
  return [
    for (final MapEntry(key: category, value: matches) in byCategory.entries)
      (
        category: category,
        names: {for (final m in matches) m.testNumber!: m.test!},
        tests: matches.first.tests!,
        current: matches
            .where((m) => m.status != MatchStatus.finished)
            .map((m) => m.testNumber!)
            .fold<int?>(null, (a, b) => a == null || b < a ? b : a),
      ),
  ];
}

/// The matches that open a test after the first for their group: the first not played of each
/// group and test, when none of that group and test is played yet.
Set<String> newTestMatchIds(MatBoard board) {
  String key(BoardMatch m) => '${m.groupId}/${m.testNumber}';
  final started = {
    for (final m in board.matches)
      if (m.status != MatchStatus.pending) key(m),
  };
  final ids = <String>{};
  for (final m in board.matches) {
    if ((m.testNumber ?? 1) < 2 || m.status != MatchStatus.pending) continue;
    if (started.add(key(m))) ids.add(m.id);
  }
  return ids;
}

/// The test each category of a mat played when this device last looked ('mat/category' → test
/// number): a higher one now means the test changed, and the mat manager is told once.
final seenMatTestsProvider = NotifierProvider<SeenMatTests, Map<String, int>>(
  SeenMatTests.new,
);

class SeenMatTests extends Notifier<Map<String, int>> {
  @override
  Map<String, int> build() => {};

  void see(Map<String, int> tests) => state = {...state, ...tests};
}
