import '../../match/data/scoring.dart';
import 'podium_rules.dart';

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
    this.includeGeneralReasons = false,
    this.variantOf,
    this.categoryId,
    this.format,
    this.plays,
    this.sportCode,
    this.tieRules,
  });

  factory EventTest.fromJson(Map<String, dynamic> json) => EventTest(
    variantOf: json['variantOf'] as String?,
    categoryId: json['categoryId'] as String?,
    format: switch (json['format']) {
      final Map<String, dynamic> f => TestFormat.fromJson(f),
      _ => null,
    },
    plays: switch (json['plays']) {
      final List<dynamic> p => [
        for (final x in p) TestPlay.fromJson(x as Map<String, dynamic>),
      ],
      _ => null,
    },
    sportCode: json['sportCode'] as String?,
    tieRules: PodiumRules.maybeFromJson(json['tieRules']),
    id: json['id'] as String?,
    name: json['name'] as String,
    matchLength: Duration(seconds: json['matchSeconds'] as int),
    pointsLimit: json['pointsLimit'] as int,
    scoring: json['scoring'] as Map<String, dynamic>,
    minRestSeconds: json['minRestSeconds'] as int?,
    warningReasons: (json['warningReasons'] as List?)?.cast<String>(),
    includeGeneralReasons: json['includeGeneralReasons'] as bool? ?? false,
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

  /// With its own list, whether the referee gets the event's too.
  final bool includeGeneralReasons;

  /// A category's variant (docs/producto/asistente-eventos.md): the test it varies and the
  /// category that plays it so. Null on a test itself.
  final String? variantOf;
  final String? categoryId;

  /// How its categories compete; null leaves them as they are.
  final TestFormat? format;

  /// The categories that play it, each with what it changes; null leaves who plays it alone.
  final List<TestPlay>? plays;

  /// Its sport when the event has several; null: the event's.
  final String? sportCode;

  /// How a tie in a group of this test is broken; null follows the event's.
  final PodiumRules? tieRules;

  EventTest withPlays(TestFormat? format, List<TestPlay>? plays) => EventTest(
    id: id,
    name: name,
    matchLength: matchLength,
    pointsLimit: pointsLimit,
    scoring: scoring,
    minRestSeconds: minRestSeconds,
    warningReasons: warningReasons,
    includeGeneralReasons: includeGeneralReasons,
    format: format,
    plays: plays,
    sportCode: sportCode,
    tieRules: tieRules,
  );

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
    required bool includeGeneralReasons,
    required List<int> warningPoints,
    required int warningsToDisqualify,
    required PodiumRules? tieRules,
  }) => EventTest(
    id: id,
    format: format,
    plays: plays,
    sportCode: sportCode,
    tieRules: tieRules,
    name: name,
    matchLength: matchLength,
    pointsLimit: pointsLimit,
    minRestSeconds: minRestSeconds,
    warningReasons: warningReasons,
    includeGeneralReasons: includeGeneralReasons,
    scoring: {
      ...scoring,
      'warningPoints': warningPoints,
      'warningsToDisqualify': warningsToDisqualify,
      'actions': [for (final a in actions) a.toJson()],
      'tiebreaks': [for (final t in tiebreaks) t.wire],
      'pointsAfterTime': pointsAfterTime,
    },
  );

  /// [byName]: its plays name their categories (the assistant: they do not exist yet).
  Map<String, dynamic> toJson({bool byName = false}) => {
    if (!byName) 'id': id,
    'name': name,
    'matchSeconds': matchLength.inSeconds,
    'pointsLimit': pointsLimit,
    'scoring': scoring,
    'minRestSeconds': minRestSeconds,
    'warningReasons': warningReasons,
    'includeGeneralReasons': includeGeneralReasons,
    'sportCode': sportCode,
    'tieRules': tieRules?.sendable.toJson(),
    if (format != null) 'format': format!.toJson(),
    if (plays != null)
      'plays': [for (final p in plays!) p.toJson(scoring, byName: byName)],
  };
}

/// How a test's categories compete: alone or in teams of [teamSize], groups of [minGroupSize]
/// to [maxGroupSize], everyone twice with [returnLeg], each group on its own mat or [sharedMats].
class TestFormat {
  const TestFormat({
    this.teamSize,
    this.minGroupSize = 3,
    this.maxGroupSize = 5,
    this.returnLeg = false,
    this.sharedMats = false,
  });

  factory TestFormat.fromJson(Map<String, dynamic> json) => TestFormat(
    teamSize: json['teamSize'] as int?,
    minGroupSize: json['minGroupSize'] as int? ?? 3,
    maxGroupSize: json['maxGroupSize'] as int? ?? 5,
    returnLeg: json['returnLeg'] as bool? ?? false,
    sharedMats: json['matMode'] == 'SHARED',
  );

  final int? teamSize;
  final int minGroupSize;
  final int maxGroupSize;
  final bool returnLeg;
  final bool sharedMats;

  TestFormat copyWith({
    int? Function()? teamSize,
    int? minGroupSize,
    int? maxGroupSize,
    bool? returnLeg,
    bool? sharedMats,
  }) => TestFormat(
    teamSize: teamSize == null ? this.teamSize : teamSize(),
    minGroupSize: minGroupSize ?? this.minGroupSize,
    maxGroupSize: maxGroupSize ?? this.maxGroupSize,
    returnLeg: returnLeg ?? this.returnLeg,
    sharedMats: sharedMats ?? this.sharedMats,
  );

  Map<String, dynamic> toJson() => {
    'teamSize': teamSize,
    'minGroupSize': minGroupSize,
    'maxGroupSize': maxGroupSize,
    'returnLeg': returnLeg,
    'matMode': sharedMats ? 'SHARED' : 'OWN',
  };
}

/// A category that plays a test, by [category] (its id, or its name in the assistant), and its
/// variant: [teamSize] (null as the test, 1 alone), [matchLength], [pointsLimit] and [actions]
/// (null as the test).
class TestPlay {
  const TestPlay({
    required this.category,
    this.teamSize,
    this.matchLength,
    this.pointsLimit,
    this.actions,
  });

  /// The same variant, for another category.
  TestPlay forCategory(String category) => TestPlay(
    category: category,
    teamSize: teamSize,
    matchLength: matchLength,
    pointsLimit: pointsLimit,
    actions: actions,
  );

  factory TestPlay.fromJson(Map<String, dynamic> json) => TestPlay(
    category: (json['categoryId'] ?? json['category']) as String,
    teamSize: json['teamSize'] as int?,
    matchLength: switch (json['matchSeconds']) {
      final int s => Duration(seconds: s),
      _ => null,
    },
    pointsLimit: json['pointsLimit'] as int?,
    actions: switch ((json['scoring'] as Map<String, dynamic>?)?['actions']) {
      final List<dynamic> a => [
        for (final x in a) ScoringAction.fromJson(x as Map<String, dynamic>),
      ],
      _ => null,
    },
  );

  final String category;
  final int? teamSize;
  final Duration? matchLength;
  final int? pointsLimit;
  final List<ScoringAction>? actions;

  bool get isVariant =>
      matchLength != null || pointsLimit != null || actions != null;

  Map<String, dynamic> toJson(
    Map<String, dynamic> testScoring, {
    bool byName = false,
  }) => {
    byName ? 'category' : 'categoryId': category,
    'teamSize': teamSize,
    'matchSeconds': matchLength?.inSeconds,
    'pointsLimit': pointsLimit,
    if (actions != null)
      'scoring': {
        ...testScoring,
        'actions': [for (final a in actions!) a.toJson()],
      },
  };
}
