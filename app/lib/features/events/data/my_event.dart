import 'measure_rules.dart';

enum EventRole {
  club('CLUB'),
  grouper('GROUPER'),
  matManager('MAT_MANAGER');

  const EventRole(this.wire);

  final String wire;

  /// Null for one this app does not know yet: a newer server's.
  static EventRole? fromWire(String wire) =>
      values.where((r) => r.wire == wire).firstOrNull;
}

/// Whether the club has started or finished a phase; an older server's events have not started.
enum PhaseState {
  notStarted('NOT_STARTED'),
  inProgress('IN_PROGRESS'),
  finished('FINISHED');

  const PhaseState(this.wire);

  final String wire;

  static PhaseState fromWire(Object? wire) =>
      values.where((s) => s.wire == wire).firstOrNull ?? notStarted;
}

/// What a helper or mat manager may do in an event, as the club chose (F1-7 C); the club may do all.
enum EventPermission {
  view('VIEW'),
  groups('GROUPS'),
  teams('TEAMS'),
  measures('MEASURES'),
  ownMat('OWN_MAT'),
  phase('PHASE'),
  control('CONTROL'),
  reviews('REVIEWS'),
  deviceImport('DEVICE_IMPORT'),
  participants('PARTICIPANTS'),
  moveGroups('MOVE_GROUPS'),
  personalData('PERSONAL_DATA'),
  podiums('PODIUMS');

  const EventPermission(this.wire);

  final String wire;

  /// Null for one this app does not know yet: a newer server's.
  static EventPermission? fromWire(String wire) =>
      values.where((p) => p.wire == wire).firstOrNull;

  static Set<EventPermission> fromJson(Object? json) => {
    for (final p in json as List? ?? const []) ?fromWire(p as String),
  };
}

/// An event where the signed-in account has a role.
class MyEvent {
  const MyEvent({
    required this.id,
    required this.name,
    required this.date,
    required this.roles,
    this.permissions = const {},
    this.matId,
    this.matNumber,
    String? leagueId,
    String? leagueName,
    this.phaseNumber = 1,
    this.isCompetition = false,
    this.measures = const MeasureRules(),
    this.phaseState = PhaseState.notStarted,
    this.wildcards = true,
  }) : leagueId = leagueId ?? id,
       leagueName = leagueName ?? name;

  factory MyEvent.fromJson(Map<String, dynamic> json) => MyEvent(
    id: json['id'] as String,
    name: json['name'] as String,
    date: DateTime.parse(json['date'] as String),
    roles: {
      for (final role in json['roles'] as List)
        ?EventRole.fromWire(role as String),
    },
    permissions: EventPermission.fromJson(json['permissions']),
    matId: json['matId'] as String?,
    matNumber: json['matNumber'] as int?,
    leagueId: json['leagueId'] as String?,
    leagueName: json['leagueName'] as String?,
    phaseNumber: json['phaseNumber'] as int? ?? 1,
    isCompetition: json['kind'] == 'COMPETITION',
    measures: MeasureRules(
      weight:
          MeasureRequirement.fromJson(json['weightRequirement']) ??
          MeasureRequirement.optional,
      height:
          MeasureRequirement.fromJson(json['heightRequirement']) ??
          MeasureRequirement.optional,
    ),
    phaseState: PhaseState.fromWire(json['phaseState']),
    wildcards: json['wildcards'] as bool? ?? true,
  );

  final String id;
  final String name;
  final DateTime date;
  final Set<EventRole> roles;
  final Set<EventPermission> permissions;

  bool can(EventPermission permission) => permissions.contains(permission);

  bool get isClub => roles.contains(EventRole.club);

  /// Groups, teams, measures or only looking: the categories screen has something for them.
  bool get buildsGroups =>
      can(EventPermission.groups) ||
      can(EventPermission.teams) ||
      can(EventPermission.measures) ||
      can(EventPermission.view);

  /// Every mat and match: the control panel, the reviews or only looking.
  bool get watchesMats =>
      can(EventPermission.control) ||
      can(EventPermission.reviews) ||
      can(EventPermission.view);

  /// A helper with something in the event's panel: its mats, its participants or a device's CSV.
  bool get opensPanel =>
      watchesMats ||
      can(EventPermission.participants) ||
      can(EventPermission.deviceImport);

  /// The mat manager's mat, if any.
  final String? matId;
  final int? matNumber;

  /// Each event is a phase of a league; one without league is phase 1 of its own.
  final String leagueId;
  final String leagueName;
  final int phaseNumber;

  /// A single event (a tournament), not a league's phase: it never says «fase».
  final bool isCompetition;

  /// Whether weight and height are asked (its own choice or its sport's).
  final MeasureRules measures;

  final PhaseState phaseState;

  /// Whether a group or a team may be filled in with wildcards; an older server always allowed them.
  final bool wildcards;
}
