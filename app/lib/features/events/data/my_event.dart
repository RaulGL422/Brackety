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
  participants('PARTICIPANTS'),
  moveGroups('MOVE_GROUPS'),
  personalData('PERSONAL_DATA'),
  podiums('PODIUMS');

  const EventPermission(this.wire);

  final String wire;

  /// Null for one this app does not know yet: a newer server's. DEVICE_IMPORT is now part of the reviews.
  static EventPermission? fromWire(String wire) => wire == 'DEVICE_IMPORT'
      ? reviews
      : values.where((p) => p.wire == wire).firstOrNull;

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
    this.place,
    this.plannedPhases,
    this.leagueClosed = false,
    this.phasesAhead = const [],
    this.givesMedals = true,
    this.podiumsByCategory = false,
    this.blocked = false,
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
    place: json['place'] as String?,
    plannedPhases: json['plannedPhases'] as int?,
    leagueClosed: json['leagueClosed'] as bool? ?? false,
    phasesAhead: [
      for (final p in json['phasesAhead'] as List? ?? const [])
        PlannedPhase.fromJson(p as Map<String, dynamic>),
    ],
    givesMedals: json['givesMedals'] as bool? ?? true,
    podiumsByCategory: json['podiumsByCategory'] as bool? ?? false,
    blocked: json['blocked'] as bool? ?? false,
  );

  final String id;
  final String name;
  final DateTime date;
  final Set<EventRole> roles;
  final Set<EventPermission> permissions;

  /// What they have access to; blocked, only to look at it.
  bool can(EventPermission permission) => permissions.contains(permission);

  /// What they may change now.
  bool changes(EventPermission permission) => !blocked && can(permission);

  bool get isClub => roles.contains(EventRole.club);

  /// The club's own changes, now.
  bool get clubChanges => isClub && !blocked;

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

  /// A helper with something in the event's panel: its mats or its participants.
  bool get opensPanel => watchesMats || can(EventPermission.participants);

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

  /// False with «Sin premios»: no medals to hand out, no Podios.
  final bool givesMedals;

  /// The club lists the Podios by category instead of the latest first.
  final bool podiumsByCategory;

  /// The superadmin blocked it: everybody only looks (docs/modulos/superadmin-reportes.md).
  final bool blocked;

  /// Where it is held; null: not said.
  final String? place;

  /// How many phases its league will have; null: the club never said (older leagues).
  final int? plannedPhases;

  /// The club closed the league: it is over, whatever its plan said.
  final bool leagueClosed;

  /// The league's phases still to prepare, for its club (docs/producto/asistente-eventos.md).
  final List<PlannedPhase> phasesAhead;
}

/// A phase of the league still to prepare: what the club already knows of it.
class PlannedPhase {
  const PlannedPhase({
    required this.number,
    required this.name,
    this.date,
    this.place,
    this.discipline,
    this.mats,
  });

  factory PlannedPhase.fromJson(Map<String, dynamic> json) => PlannedPhase(
    number: json['number'] as int,
    name: json['name'] as String,
    date: switch (json['date']) {
      final String d => DateTime.parse(d),
      _ => null,
    },
    place: json['place'] as String?,
    discipline: json['discipline'] as String?,
    mats: json['mats'] as int?,
  );

  final int number;
  final String name;
  final DateTime? date;
  final String? place;
  final String? discipline;
  final int? mats;

  Map<String, dynamic> toJson() => {
    'number': number,
    'name': name,
    'date': ?date?.toIso8601String().substring(0, 10),
    'place': ?place,
    'discipline': ?discipline,
    'mats': ?mats,
  };
}
