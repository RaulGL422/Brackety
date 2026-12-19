import 'category_division.dart';
import 'podium_rules.dart';

/// An age band of the event; [teamSize] is null when it competes individually. [matchLength]:
/// null when its matches last as the event says (grappling: U13, U15 and veterans fight 4 min).
/// Group sizes and return leg: null in a category not saved yet (the server makes groups of 4, one
/// leg) and sent back as they came, so editing a category keeps them.
/// [own]: each group on a mat of its own; [shared]: its matches go to the first free mat.
enum MatMode { own, shared }

class EventCategory {
  const EventCategory({
    this.id,
    required this.name,
    required this.minAge,
    required this.maxAge,
    this.teamSize,
    this.minGroupSize,
    this.maxGroupSize,
    this.returnLeg,
    this.matchLength,
    this.testIds = const [],
    this.matMode = MatMode.own,
    this.podium,
    this.divisions = const [],
  });

  factory EventCategory.fromJson(Map<String, dynamic> json) => EventCategory(
    id: json['id'] as String,
    name: json['name'] as String,
    minAge: json['minAge'] as int,
    maxAge: json['maxAge'] as int,
    teamSize: json['format'] == 'TEAM' ? json['teamSize'] as int? : null,
    minGroupSize: json['minGroupSize'] as int?,
    maxGroupSize: json['maxGroupSize'] as int?,
    returnLeg: json['returnLeg'] as bool?,
    matchLength: switch (json['matchSeconds']) {
      final int seconds => Duration(seconds: seconds),
      _ => null,
    },
    testIds: [
      for (final t in json['testIds'] as List? ?? const []) t as String,
    ],
    matMode: json['matMode'] == 'SHARED' ? MatMode.shared : MatMode.own,
    podium: PodiumRules.maybeFromJson(json['podium']),
    divisions: CategoryDivision.listFromJson(json['divisions']),
  );

  /// Null for a category not saved yet.
  final String? id;
  final String name;
  final int minAge;
  final int maxAge;
  final int? teamSize;

  /// Participants or teams per group, wildcards included.
  final int? minGroupSize;
  final int? maxGroupSize;

  /// Everyone in a group fights everyone twice.
  final bool? returnLeg;
  final Duration? matchLength;

  /// Its tests in order (Trofeo de Navidad); empty: it fights on the event's own rules.
  final List<String> testIds;

  /// How its matches go to the mats, when the event lets each category choose.
  final MatMode matMode;

  /// Its own medals and ties; null follows the event's.
  final PodiumRules? podium;

  /// Its sex, weight or height classes inside its ages, outer first; empty: everyone of those ages.
  final List<CategoryDivision> divisions;

  EventCategory withTests(List<String> testIds) => EventCategory(
    id: id,
    name: name,
    minAge: minAge,
    maxAge: maxAge,
    teamSize: teamSize,
    minGroupSize: minGroupSize,
    maxGroupSize: maxGroupSize,
    returnLeg: returnLeg,
    matchLength: matchLength,
    testIds: testIds,
    matMode: matMode,
    podium: podium,
    divisions: divisions,
  );

  EventCategory withChoices({
    required MatMode matMode,
    required PodiumRules? podium,
  }) => EventCategory(
    id: id,
    name: name,
    minAge: minAge,
    maxAge: maxAge,
    teamSize: teamSize,
    minGroupSize: minGroupSize,
    maxGroupSize: maxGroupSize,
    returnLeg: returnLeg,
    matchLength: matchLength,
    testIds: testIds,
    matMode: matMode,
    podium: podium,
    divisions: divisions,
  );

  bool get isTeam => teamSize != null;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'minAge': minAge,
    'maxAge': maxAge,
    'format': isTeam ? 'TEAM' : 'INDIVIDUAL',
    'teamSize': teamSize,
    'minGroupSize': minGroupSize,
    'maxGroupSize': maxGroupSize,
    'returnLeg': returnLeg,
    'matchSeconds': matchLength?.inSeconds,
    'testIds': testIds,
    'matMode': matMode == MatMode.shared ? 'SHARED' : 'OWN',
    'podium': podium?.sendable.toJson(),
    'divisions': [for (final d in divisions) d.toJson()],
  };
}
