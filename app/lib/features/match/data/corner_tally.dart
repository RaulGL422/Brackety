import 'scoring.dart';

/// Why a fighter cannot score an action now: [locked] by its repeat, [requires] while an
/// action it needs is missing.
enum ActionLock { locked, requires }

/// Why an action is off for a corner, and for [ActionLock.requires] what it still needs.
typedef ActionBlock = ({ActionLock lock, List<String> missing});

/// What one corner has in a match: points, warnings and the actions that scored, for the
/// tiebreaks. The same as the server's `CornerTally`.
class CornerTally {
  var points = 0;
  var warnings = 0;
  var oneHandWarnings = 0;

  // Each scoring action still in force: its value, its place among all the match's actions
  // and which action it was (null: a point from before actions had names). Not the points of
  // the rival's warnings.
  final _actions = <({int value, int order, String? label})>[];

  void score(int value, int order, String? label) {
    points += value;
    _actions.add((value: value, order: order, label: label));
  }

  // The latest action of that value goes; with a label, the latest of that action.
  void takeBack(int value, String? label) {
    points = points > value ? points - value : 0;
    final i = _actions.lastIndexWhere(
      (a) => a.value == value && (label == null || a.label == label),
    );
    if (i >= 0) _actions.removeAt(i);
  }

  /// Why this corner cannot score [action] now, or null if it can. [resetOrder]: how many
  /// actions had been scored at the last position reset.
  ActionLock? lockOf(ScoringAction action, int resetOrder) {
    if (!action.requires.every(_has)) return ActionLock.requires;
    final locked = switch (action.repeat) {
      Repeat.free => false,
      Repeat.once => _has(action.label),
      Repeat.until => _lockedUntil(action, resetOrder),
    };
    return locked ? ActionLock.locked : null;
  }

  bool _lockedUntil(ScoringAction action, int resetOrder) {
    final order = _actions
        .where((a) => a.label == action.label)
        .fold(-1, (last, a) => a.order > last ? a.order : last);
    if (order < 0 || order <= resetOrder) return false;
    return !_actions.any(
      (a) => a.order > order && action.unlockedBy.contains(a.label),
    );
  }

  /// The actions [action] requires that this corner has not scored yet.
  List<String> missingFor(ScoringAction action) => [
    for (final r in action.requires)
      if (!_has(r)) r,
  ];

  bool _has(String label) => _actions.any((a) => a.label == label);

  void clear() {
    points = 0;
    warnings = 0;
    oneHandWarnings = 0;
    _actions.clear();
  }

  /// Positive when [red] leads, negative when [blue] does, 0 on a tie. A tie on points
  /// goes through [tiebreaks] in order; [Tiebreak.extraTime] and [Tiebreak.matManager] are not
  /// decided here: the mat manager says who won.
  static int compare(
    CornerTally red,
    CornerTally blue, {
    required List<Tiebreak> tiebreaks,
  }) {
    var result = red.points.compareTo(blue.points);
    for (final tiebreak in tiebreaks) {
      if (result != 0) return result;
      result = switch (tiebreak) {
        // Grappling, art. 31: a 4 beats any number of 2s, two 2s beat one 2.
        Tiebreak.bestAction => _byBestAction(red, blue),
        Tiebreak.fewerWarnings =>
          (blue.warnings + blue.oneHandWarnings).compareTo(
            red.warnings + red.oneHandWarnings,
          ),
        Tiebreak.lastToScore => red._lastOrder.compareTo(blue._lastOrder),
        Tiebreak.extraTime || Tiebreak.matManager => 0,
      };
    }
    return result;
  }

  static int _byBestAction(CornerTally red, CornerTally blue) {
    final byBest = red._best.compareTo(blue._best);
    if (byBest != 0) return byBest;
    return red._countOf(red._best).compareTo(blue._countOf(blue._best));
  }

  int get _best =>
      _actions.fold(0, (most, a) => a.value > most ? a.value : most);

  int _countOf(int value) => _actions.where((a) => a.value == value).length;

  int get _lastOrder =>
      _actions.fold(-1, (last, a) => a.order > last ? a.order : last);
}
