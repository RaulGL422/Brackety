import 'event_category.dart';
import 'event_test.dart';
import 'measure_rules.dart';
import 'participant.dart';
import 'podium_rules.dart';
import 'staff_member.dart';

class EventSettings {
  const EventSettings({
    required this.name,
    required this.date,
    required this.managersByMat,
    required this.matManagers,
    this.staff = const [],
    required this.categories,
    required this.matchLength,
    required this.pointsLimit,
    required this.attendancePoints,
    this.organizations = const [],
    this.teamMatchLength = const Duration(minutes: 3),
    this.teamPointsLimit = 0,
    this.minRest = const Duration(seconds: 30),
    this.superiorityGap = 0,
    this.weightChoice,
    this.heightChoice,
    this.sportWeight = MeasureRequirement.optional,
    this.sportHeight = MeasureRequirement.optional,
    this.ownWarningReasons,
    this.sportWarningReasons = const [],
    this.tests = const [],
    this.variants = const [],
    this.place,
    this.discipline,
    this.scoring = const {},
    this.multipleTests = false,
    this.teamCategories = false,
    this.wildcards = true,
    this.sharedMats = false,
    this.severalSports = false,
    this.podium = PodiumRules.standard,
  });

  factory EventSettings.fromJson(Map<String, dynamic> json) {
    final mats = [
      for (final m in json['mats'] as List) m as Map<String, dynamic>,
    ]..sort((a, b) => (a['number'] as int).compareTo(b['number'] as int));
    final measures = json['measures'] as Map<String, dynamic>?;
    final reasons = json['warningReasons'] as Map<String, dynamic>?;
    return EventSettings(
      discipline: json['discipline'] as String?,
      name: json['name'] as String,
      date: DateTime.parse(json['date'] as String),
      managersByMat: [for (final m in mats) m['matManagerId'] as String?],
      matManagers: [
        for (final r in json['matManagers'] as List)
          StaffMember.fromJson(r as Map<String, dynamic>),
      ],
      staff: [
        for (final s in json['staff'] as List? ?? const [])
          StaffMember.fromJson(s as Map<String, dynamic>),
      ],
      categories: [
        for (final c in json['categories'] as List)
          EventCategory.fromJson(c as Map<String, dynamic>),
      ],
      matchLength: Duration(seconds: json['matchSeconds'] as int),
      pointsLimit: json['pointsLimit'] as int,
      attendancePoints: json['attendancePoints'] as int,
      organizations: [
        for (final o in json['organizations'] as List? ?? [])
          Organization.fromJson(o as Map<String, dynamic>),
      ],
      teamMatchLength: Duration(
        seconds: json['teamMatchSeconds'] as int? ?? 180,
      ),
      teamPointsLimit: json['teamPointsLimit'] as int? ?? 0,
      minRest: Duration(seconds: json['minRestSeconds'] as int? ?? 30),
      superiorityGap:
          (json['scoring'] as Map<String, dynamic>?)?['superiorityGap']
              as int? ??
          0,
      weightChoice: MeasureRequirement.fromJson(measures?['weight']),
      heightChoice: MeasureRequirement.fromJson(measures?['height']),
      sportWeight:
          MeasureRequirement.fromJson(measures?['sportWeight']) ??
          MeasureRequirement.optional,
      sportHeight:
          MeasureRequirement.fromJson(measures?['sportHeight']) ??
          MeasureRequirement.optional,
      ownWarningReasons: switch (reasons?['own']) {
        final List<dynamic> own => [for (final r in own) r as String],
        _ => null,
      },
      sportWarningReasons: [
        for (final r in reasons?['sport'] as List? ?? const []) r as String,
      ],
      tests: [
        for (final t in _tests(json['tests'] as List?))
          if (t.variantOf == null) t,
      ],
      variants: [
        for (final t in _tests(json['tests'] as List?))
          if (t.variantOf != null) t,
      ],
      place: json['place'] as String?,
      scoring: json['scoring'] as Map<String, dynamic>? ?? const {},
      multipleTests: json['multipleTests'] as bool? ?? false,
      teamCategories: json['teamCategories'] as bool? ?? false,
      wildcards: json['wildcards'] as bool? ?? true,
      sharedMats: json['sharedMats'] as bool? ?? false,
      severalSports: json['severalSports'] as bool? ?? false,
      podium: PodiumRules.maybeFromJson(json['podium']) ?? PodiumRules.standard,
    );
  }

  static List<EventTest> _tests(List<dynamic>? json) => [
    for (final t in json ?? const [])
      EventTest.fromJson(t as Map<String, dynamic>),
  ];

  final String name;

  /// The sport's name, when the event has one.
  final String? discipline;
  final DateTime date;

  /// One entry per mat, mat 1 first: the mat manager's account id, or null.
  final List<String?> managersByMat;

  /// Accounts that can run a mat in this event.
  final List<StaffMember> matManagers;

  /// Every helper and mat manager, with the person behind each account.
  final List<StaffMember> staff;
  final List<EventCategory> categories;
  final Duration matchLength;

  /// Points that end a match (0 = no limit); a disqualification gives them to the rival.
  final int pointsLimit;

  /// Points everyone in a group of this phase adds to the standings.
  final int attendancePoints;

  /// Team matches have their own length and points limit (0 = no limit).
  final Duration teamMatchLength;
  final int teamPointsLimit;

  /// The least rest of a fighter between two matches, on any mat.
  final Duration minRest;

  /// The points difference that ends a match (grappling: 15); 0 = none.
  final int superiorityGap;

  /// The clubs taking part, in the order the club entered them.
  final List<Organization> organizations;

  /// The event's own choice for weight and height; null follows the sport ([sportWeight], [sportHeight]).
  final MeasureRequirement? weightChoice;
  final MeasureRequirement? heightChoice;
  final MeasureRequirement sportWeight;
  final MeasureRequirement sportHeight;

  /// The event's own warning reasons; null follows the sport ([sportWarningReasons]).
  final List<String>? ownWarningReasons;
  final List<String> sportWarningReasons;

  /// The event's tests (Trofeo de Navidad); empty: every match on the event's own rules.
  final List<EventTest> tests;

  /// Each category's own version of a test, when it has one (docs/producto/asistente-eventos.md).
  final List<EventTest> variants;

  /// Where it is held; null: not said.
  final String? place;

  /// The event's own scoring rules, as the server sent them: a new test starts from them.
  final Map<String, dynamic> scoring;

  /// The advanced options (docs/producto/montar-evento.md): off, the Tests section and everything
  /// about teams stay hidden.
  final bool multipleTests;
  final bool teamCategories;

  /// Off, the helper never sees «Comodín»; an older server always had them.
  final bool wildcards;

  /// Each category chooses whether its matches go to the free mats; off, every group gets a mat.
  final bool sharedMats;

  /// Each test may be of its own sport; off, all are of the event's.
  final bool severalSports;

  /// The event's medals and ties; a category may have its own.
  final PodiumRules podium;

  /// A category's own podium, else the event's.
  PodiumRules podiumOf(String categoryId) =>
      categories.where((c) => c.id == categoryId).firstOrNull?.podium ?? podium;
}

/// As the server allows (WarningReasonsRequest).
const maxWarningReasons = 20;
