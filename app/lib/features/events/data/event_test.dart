import '../../match/data/scoring.dart';

/// A test of the event (Trofeo de Navidad, docs/producto/competicion-2026-12-20.md): its own
/// length, points limit and scoring. [matchLength] zero: no clock. [scoring] is kept as the
/// server sent it, so what this screen does not edit (warnings, finishes, classification)
/// goes back untouched.
class EventTest {
  const EventTest({
    this.id,
    required this.name,
    required this.matchLength,
    required this.pointsLimit,
    required this.scoring,
    this.minRestSeconds,
    this.warningReasons,
  });

  factory EventTest.fromJson(Map<String, dynamic> json) => EventTest(
    id: json['id'] as String,
    name: json['name'] as String,
    matchLength: Duration(seconds: json['matchSeconds'] as int),
    pointsLimit: json['pointsLimit'] as int,
    scoring: json['scoring'] as Map<String, dynamic>,
    minRestSeconds: json['minRestSeconds'] as int?,
    warningReasons: (json['warningReasons'] as List?)?.cast<String>(),
  );

  /// A new test on the event's own rules, with a single +1.
  factory EventTest.blank(Map<String, dynamic> eventScoring) => EventTest(
    name: '',
    matchLength: const Duration(minutes: 2),
    pointsLimit: 0,
    scoring: {
      ...eventScoring,
      'actions': [const ScoringAction(value: 1, label: 'Punto').toJson()],
    },
  );

  /// Null for a test not saved yet.
  final String? id;
  final String name;
  final Duration matchLength;
  final int pointsLimit;
  final Map<String, dynamic> scoring;

  /// Its least rest; null (a new test) takes the event's.
  final int? minRestSeconds;

  /// Its own warning reasons; null follows the event's list.
  final List<String>? warningReasons;

  List<int> get warningPoints => [
    for (final p in scoring['warningPoints'] as List? ?? const [0]) p as int,
  ];

  int get warningsToDisqualify => scoring['warningsToDisqualify'] as int? ?? 0;

  List<ScoringAction> get actions => [
    for (final a in scoring['actions'] as List)
      ScoringAction.fromJson(a as Map<String, dynamic>),
  ];

  List<Tiebreak> get tiebreaks => [
    for (final t in scoring['tiebreaks'] as List? ?? const [])
      Tiebreak.fromWire(t as String),
  ];

  bool get pointsAfterTime => scoring['pointsAfterTime'] as bool? ?? false;

  EventTest copyWith({
    required String name,
    required Duration matchLength,
    required int pointsLimit,
    required List<ScoringAction> actions,
    required List<Tiebreak> tiebreaks,
    required bool pointsAfterTime,
    required int? minRestSeconds,
    required List<String>? warningReasons,
    required List<int> warningPoints,
    required int warningsToDisqualify,
  }) => EventTest(
    id: id,
    name: name,
    matchLength: matchLength,
    pointsLimit: pointsLimit,
    minRestSeconds: minRestSeconds,
    warningReasons: warningReasons,
    scoring: {
      ...scoring,
      'warningPoints': warningPoints,
      'warningsToDisqualify': warningsToDisqualify,
      'actions': [for (final a in actions) a.toJson()],
      'tiebreaks': [for (final t in tiebreaks) t.wire],
      'pointsAfterTime': pointsAfterTime,
    },
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'matchSeconds': matchLength.inSeconds,
    'pointsLimit': pointsLimit,
    'scoring': scoring,
    'minRestSeconds': minRestSeconds,
    'warningReasons': warningReasons,
  };
}
