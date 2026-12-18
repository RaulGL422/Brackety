import '../../events/data/my_event.dart';

/// A sport to pick (docs/producto/plantillas-deporte.md): its [code] in the API, its names by
/// language, and whether it has a scoreboard yet ([available]); the others are listed for later.
class Sport {
  const Sport({
    required this.code,
    required this.names,
    required this.available,
    this.template,
  });

  factory Sport.fromJson(Map<String, dynamic> json) => Sport(
    code: json['discipline'] as String,
    names: (json['names'] as Map<String, dynamic>).cast<String, String>(),
    available: json['available'] as bool,
    template: json['template'] as Map<String, dynamic>?,
  );

  final String code;
  final Map<String, String> names;
  final bool available;

  /// The rules a test of this sport starts from (docs/producto/asistente-eventos.md): lengths,
  /// limits, rest, warning reasons and scoring. Null without a scoreboard yet.
  final Map<String, dynamic>? template;

  /// In the app's language; otherwise in Spanish, the language the sports are written in first.
  String name(String languageCode) =>
      names[languageCode] ?? names['es'] ?? names.values.firstOrNull ?? code;
}

/// The sport of an event whose own is not listed (the server's SportCatalog.OTHER): each test
/// brings its rules.
const otherSport = 'OTHER';

List<Sport> sportsFromJson(List<dynamic> json) => [
  for (final s in json.cast<Map<String, dynamic>>()) Sport.fromJson(s),
];

/// [code]'s name among [sports] in [localeTag]'s language (`es`, `es-ES`); the code itself for
/// one no longer listed.
String sportName(List<Sport> sports, String code, String localeTag) =>
    sports
        .where((s) => s.code == code)
        .firstOrNull
        ?.name(localeTag.split('-').first) ??
    code;

/// How many golds, silvers and bronzes a category gives on the final league standings.
class Podium {
  const Podium({
    required this.firsts,
    required this.seconds,
    required this.thirds,
  });

  factory Podium.fromJson(Map<String, dynamic> json) => Podium(
    firsts: json['firsts'] as int,
    seconds: json['seconds'] as int,
    thirds: json['thirds'] as int,
  );

  final int firsts;
  final int seconds;
  final int thirds;

  Map<String, dynamic> toJson() => {
    'firsts': firsts,
    'seconds': seconds,
    'thirds': thirds,
  };
}

class CategoryPodium {
  const CategoryPodium({required this.categoryName, required this.podium});

  factory CategoryPodium.fromJson(Map<String, dynamic> json) => CategoryPodium(
    categoryName: json['categoryName'] as String,
    podium: Podium.fromJson(json['podium'] as Map<String, dynamic>),
  );

  final String categoryName;
  final Podium podium;

  Map<String, dynamic> toJson() => {
    'categoryName': categoryName,
    'podium': podium.toJson(),
  };
}

/// A phase of the league: an event of its own, with its entries, mats, scores and settings.
class LeaguePhase {
  const LeaguePhase({
    required this.eventId,
    required this.number,
    required this.name,
    required this.date,
    required this.sport,
    required this.participants,
    this.state = PhaseState.notStarted,
    this.place,
    this.attendancePoints = 0,
  });

  factory LeaguePhase.fromJson(Map<String, dynamic> json) => LeaguePhase(
    state: PhaseState.fromWire(json['state']),
    place: json['place'] as String?,
    eventId: json['eventId'] as String,
    number: json['number'] as int,
    name: json['name'] as String,
    date: DateTime.parse(json['date'] as String),
    sport: json['discipline'] as String,
    participants: json['participants'] as int,
    attendancePoints: json['attendancePoints'] as int? ?? 0,
  );

  final String eventId;
  final int number;
  final String name;
  final DateTime date;

  /// Its sport's code ([Sport.code]).
  final String sport;
  final int participants;
  final PhaseState state;
  final String? place;
  final int attendancePoints;
}

class League {
  const League({
    required this.name,
    required this.podium,
    required this.categoryPodiums,
    required this.phases,
    required this.categoryNames,
    required this.sports,
    this.globalStandings = false,
    this.plannedPhases,
    this.closed = false,
    this.plan = const [],
    this.attendancePoints = 0,
  });

  factory League.fromJson(Map<String, dynamic> json) => League(
    name: json['name'] as String,
    podium: Podium.fromJson(json['podium'] as Map<String, dynamic>),
    globalStandings: json['globalStandings'] as bool? ?? false,
    categoryPodiums: [
      for (final c in json['categoryPodiums'] as List)
        CategoryPodium.fromJson(c as Map<String, dynamic>),
    ],
    phases: [
      for (final p in (json['phases'] as List).cast<Map<String, dynamic>?>())
        LeaguePhase.fromJson(p as Map<String, dynamic>),
    ],
    categoryNames: [for (final n in json['categoryNames'] as List) n as String],
    sports: sportsFromJson(json['disciplines'] as List),
    plannedPhases: json['plannedPhases'] as int?,
    closed: json['closed'] as bool? ?? false,
    plan: [
      for (final p in json['plan'] as List? ?? const [])
        PlannedPhase.fromJson(p as Map<String, dynamic>),
    ],
    attendancePoints: json['attendancePoints'] as int? ?? 0,
  );

  final String name;
  final Podium podium;
  final List<CategoryPodium> categoryPodiums;
  final List<LeaguePhase> phases;

  /// Every category of every phase, youngest first.
  final List<String> categoryNames;

  /// Every sport, with or without a scoreboard yet.
  final List<Sport> sports;

  /// Also every category together (F2-4); off, the standings are only per category.
  final bool globalStandings;

  /// How many phases it will have; null: the club never said, so the app asks.
  final int? plannedPhases;

  /// The club closed it: it is over («Finalizados»); results can still be corrected.
  final bool closed;

  /// The phases still to prepare.
  final List<PlannedPhase> plan;

  /// For attending each phase; a phase may have other ([LeaguePhase.attendancePoints]).
  final int attendancePoints;

  /// The number of the next phase to prepare.
  int get nextNumber => phases.isEmpty ? 1 : phases.last.number + 1;

  /// How many phases it has in all, those still to prepare included.
  int get phaseCount => [
    plannedPhases ?? 0,
    phases.length,
    if (plan.isNotEmpty) plan.last.number,
  ].reduce((a, b) => a > b ? a : b);

  /// Every phase is played and no more are coming (with no number set, the last one played).
  bool get over =>
      phases.isNotEmpty &&
      phases.last.state == PhaseState.finished &&
      phases.length >= phaseCount;
}

/// A category's prizes on the final league standings (docs/producto/premios.md, A).
class LeaguePrize {
  const LeaguePrize({
    required this.categoryName,
    required this.ready,
    required this.places,
    this.deliveredAt,
    this.deliveredBy,
    this.deliveredPodium,
  });

  factory LeaguePrize.fromJson(Map<String, dynamic> json) => LeaguePrize(
    categoryName: json['categoryName'] as String,
    ready: json['ready'] as bool,
    places: [
      for (final p in (json['places'] as List).cast<Map<String, dynamic>>())
        (
          medal: p['medal'] as int,
          position: p['position'] as int,
          name: '${p['firstName']} ${p['lastName']}',
          organizationName: p['organizationName'] as String?,
          total: p['total'] as int,
        ),
    ],
    deliveredAt: switch (json['deliveredAt']) {
      final String at => DateTime.parse(at).toLocal(),
      _ => null,
    },
    deliveredBy: json['deliveredBy'] as String?,
    deliveredPodium: (json['deliveredPodium'] as List?)?.cast<String>(),
  );

  final String categoryName;

  /// Its matches in the last phase are over: it can be handed out.
  final bool ready;
  final List<
    ({
      int medal,
      int position,
      String name,
      String? organizationName,
      int total,
    })
  >
  places;
  final DateTime? deliveredAt;
  final String? deliveredBy;

  /// Who had a medal when handed out ("1 Ana García"), only when the podium changed since.
  final List<String>? deliveredPodium;

  bool get delivered => deliveredAt != null;
}

/// Someone entered in another phase and not in this one, with their latest entry.
class LeagueCandidate {
  const LeagueCandidate({
    required this.personId,
    required this.firstName,
    required this.lastName,
    required this.age,
    required this.lastPhase,
    this.organizationName,
    this.categoryName,
  });

  factory LeagueCandidate.fromJson(Map<String, dynamic> json) =>
      LeagueCandidate(
        personId: json['personId'] as String,
        firstName: json['firstName'] as String,
        lastName: json['lastName'] as String,
        age: json['age'] as int,
        lastPhase: json['lastPhase'] as int,
        organizationName: json['organizationName'] as String?,
        categoryName: json['categoryName'] as String?,
      );

  final String personId;
  final String firstName;
  final String lastName;

  /// On this phase's date.
  final int age;
  final int lastPhase;
  final String? organizationName;
  final String? categoryName;
}

typedef PhasePoints = ({int attendance, int matches});

/// One person on the accumulated standings; [phasePoints] follows the league's phases, null where absent.
class LeagueStandingRow {
  const LeagueStandingRow({
    required this.categoryName,
    required this.position,
    required this.firstName,
    required this.lastName,
    required this.phasePoints,
    required this.total,
    this.medal,
    this.organizationName,
    this.warnings = 0,
    this.disqualifications = 0,
    this.eventId,
    this.participantId,
    this.personId,
  });

  factory LeagueStandingRow.fromJson(Map<String, dynamic> json) =>
      LeagueStandingRow(
        categoryName: json['categoryName'] as String?,
        position: json['position'] as int,
        medal: json['medal'] as int?,
        firstName: json['firstName'] as String,
        lastName: json['lastName'] as String,
        organizationName: json['organizationName'] as String?,
        phasePoints: [
          for (final p
              in (json['phases'] as List).cast<Map<String, dynamic>?>())
            p == null
                ? null
                : (
                    attendance: p['attendancePoints'] as int,
                    matches: p['matchPoints'] as int,
                  ),
        ],
        total: json['total'] as int,
        warnings: json['warnings'] as int? ?? 0,
        disqualifications: json['disqualifications'] as int? ?? 0,
        eventId: json['eventId'] as String?,
        participantId: json['participantId'] as String?,
        personId: json['personId'] as String?,
      );

  final String? categoryName;
  final int position;

  /// The person across phases: their warnings in the whole league come by it.
  final String? personId;

  /// 1, 2 or 3 by the category's podium.
  final int? medal;
  final String firstName;
  final String lastName;
  final String? organizationName;
  final List<PhasePoints?> phasePoints;
  final int total;

  /// In every match of the league (both kinds of warning; a team's count for each member).
  final int warnings;
  final int disqualifications;

  /// Their entry in the latest phase they are in: their record opens from there.
  final String? eventId;
  final String? participantId;
}

class LeagueStandings {
  const LeagueStandings({required this.phaseNumbers, required this.rows});

  factory LeagueStandings.fromJson(Map<String, dynamic> json) =>
      LeagueStandings(
        phaseNumbers: [
          for (final p
              in (json['phases'] as List).cast<Map<String, dynamic>?>())
            (p as Map<String, dynamic>)['number'] as int,
        ],
        rows: [
          for (final r in json['rows'] as List)
            LeagueStandingRow.fromJson(r as Map<String, dynamic>),
        ],
      );

  final List<int> phaseNumbers;
  final List<LeagueStandingRow> rows;
}
