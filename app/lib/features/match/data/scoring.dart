/// How often a fighter may score an action. The same as the server's `ScoringRules.Repeat`.
enum Repeat {
  free('FREE'),

  /// Once per match, unless it is taken back.
  once('ONCE'),

  /// Not again until the fighter scores one of its `unlockedBy` or the mat manager resets the
  /// position.
  until('UNTIL');

  const Repeat(this.wire);

  final String wire;

  static Repeat fromWire(String? wire) =>
      values.firstWhere((r) => r.wire == wire, orElse: () => free);
}

/// A scoring button: what the mat manager saw and the points it gives, and when a fighter may
/// score it (each fighter on their own). Several may share a value, told apart by [label],
/// which a point carries as its reason.
class ScoringAction {
  const ScoringAction({
    required this.value,
    required this.label,
    this.repeat = Repeat.free,
    this.unlockedBy = const [],
    this.requires = const [],
  });

  factory ScoringAction.fromJson(Map<String, dynamic> json) => ScoringAction(
    value: json['value'] as int,
    label: json['label'] as String,
    repeat: Repeat.fromWire(json['repeat'] as String?),
    unlockedBy: (json['unlockedBy'] as List? ?? const []).cast<String>(),
    requires: (json['requires'] as List? ?? const []).cast<String>(),
  );

  final int value;
  final String label;
  final Repeat repeat;

  /// For [Repeat.until]: the actions (by label) that free it again; a position reset always
  /// does.
  final List<String> unlockedBy;

  /// The actions (by label) the fighter must have scored first.
  final List<String> requires;

  /// The same action naming [from] as [to]; with [to] null, it stops naming it.
  ScoringAction naming(String from, String? to) {
    List<String> swap(List<String> labels) => [
      for (final l in labels) ?(l == from ? to : l),
    ];
    return ScoringAction(
      value: value,
      label: label,
      repeat: repeat,
      unlockedBy: swap(unlockedBy),
      requires: swap(requires),
    );
  }

  Map<String, dynamic> toJson() => {
    'value': value,
    'label': label,
    if (repeat != Repeat.free) 'repeat': repeat.wire,
    if (unlockedBy.isNotEmpty) 'unlockedBy': unlockedBy,
    if (requires.isNotEmpty) 'requires': requires,
  };
}

/// A way to break a tie on points, checked in the order the rules list them. The same as
/// the server's `ScoringRules.Tiebreak`.
enum Tiebreak {
  /// The action of most value, then how many of it (grappling, art. 31).
  bestAction('BEST_ACTION'),
  fewerWarnings('FEWER_WARNINGS'),

  /// Whoever scored the last action still in force.
  lastToScore('LAST_TO_SCORE'),

  /// Still tied: an extra time decides, and the mat manager says who won it.
  extraTime('EXTRA_TIME'),

  /// Still tied: the mat manager names the winner, with no extra time.
  matManager('MAT_MANAGER');

  const Tiebreak(this.wire);

  final String wire;

  static Tiebreak fromWire(String wire) =>
      values.firstWhere((t) => t.wire == wire);
}

/// How the match's sport scores: the server's `ScoringRules`, sent with each match and kept by
/// its event, so the app holds no copy of any sport's rules.
class Scoring {
  const Scoring({
    required this.actions,
    required this.warningPoints,
    required this.warningsToDisqualify,
    required this.superiorityGap,
    required this.pointsAfterTime,
    required this.disqualificationScores,
    required this.oneHandWarnings,
    required this.finishes,
    required this.tiebreaks,
  });

  /// A view stored by an app from before the rules came with the match (only tambo existed).
  static const tambo = Scoring(
    actions: [ScoringAction(value: 1, label: 'Punto')],
    warningPoints: [0, 1],
    warningsToDisqualify: 0,
    superiorityGap: 0,
    pointsAfterTime: true,
    disqualificationScores: true,
    oneHandWarnings: true,
    finishes: [],
    tiebreaks: [],
  );

  /// Null: a view from an older server, which only scored tambo.
  static Scoring fromJson(Map<String, dynamic>? json) => json == null
      ? tambo
      : Scoring(
          actions: [
            for (final a
                in (json['actions'] as List).cast<Map<String, dynamic>>())
              ScoringAction.fromJson(a),
          ],
          warningPoints: (json['warningPoints'] as List).cast<int>(),
          warningsToDisqualify: json['warningsToDisqualify'] as int,
          superiorityGap: json['superiorityGap'] as int,
          pointsAfterTime: json['pointsAfterTime'] as bool,
          disqualificationScores: json['disqualificationScores'] as bool,
          oneHandWarnings: json['oneHandWarnings'] as bool,
          finishes: (json['finishes'] as List).cast<String>(),
          tiebreaks: [
            for (final t in (json['tiebreaks'] as List).cast<String>())
              Tiebreak.fromWire(t),
          ],
        );

  /// The mat manager's buttons, each with its points.
  final List<ScoringAction> actions;

  /// What the rival gets for each warning of a fighter, in order, starting over when the
  /// list ends: tambo [0, 1] (every second one), grappling [1] (every one).
  final List<int> warningPoints;

  /// The warning that disqualifies; 0: none.
  final int warningsToDisqualify;

  /// The points difference that ends the match; 0: none.
  final int superiorityGap;

  /// The last action's point still counts once the clock shows 0:00.
  final bool pointsAfterTime;

  /// A disqualification scores 0 for the disqualified and the limit for the rival.
  final bool disqualificationScores;
  final bool oneHandWarnings;

  /// The actions that win the match at once (grappling: a submission), by name.
  final List<String> finishes;

  /// What breaks a tie on points, in order; empty: the tie stands (tambo).
  final List<Tiebreak> tiebreaks;

  /// Some button is worth [value] points.
  bool hasValue(int value) => actions.any((a) => a.value == value);

  /// What the rival gets for a fighter's [n]th warning (1: the first).
  int warningPointsFor(int n) => warningPoints[(n - 1) % warningPoints.length];

  bool get hasExtraTime => tiebreaks.contains(Tiebreak.extraTime);

  bool get hasMatManagerDecision => tiebreaks.contains(Tiebreak.matManager);

  /// Some action waits for a reset, so the mat manager has the button.
  bool get hasPositionReset => actions.any((a) => a.repeat == Repeat.until);

  List<ScoringAction> actionsWorth(int value) => [
    for (final a in actions)
      if (a.value == value) a,
  ];

  /// The action a point of [value] names in [reason]; with no reason, the only action of
  /// that value. Null when the reason names none of that value, or when it says none and
  /// several share it.
  ScoringAction? action(int value, String? reason) {
    final worth = actionsWorth(value);
    if (reason == null) return worth.length == 1 ? worth.first : null;
    for (final a in worth) {
      if (a.label == reason) return a;
    }
    return null;
  }

  Map<String, dynamic> toJson() => {
    'actions': [for (final a in actions) a.toJson()],
    'warningPoints': warningPoints,
    'warningsToDisqualify': warningsToDisqualify,
    'superiorityGap': superiorityGap,
    'pointsAfterTime': pointsAfterTime,
    'disqualificationScores': disqualificationScores,
    'oneHandWarnings': oneHandWarnings,
    'finishes': finishes,
    'tiebreaks': [for (final t in tiebreaks) t.wire],
  };
}
