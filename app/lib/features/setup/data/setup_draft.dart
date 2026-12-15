import '../../events/data/category_division.dart';
import '../../events/data/event_test.dart';
import '../../events/data/measure_rules.dart';
import '../../events/data/my_event.dart';
import '../../events/data/podium_rules.dart';

/// What the assistant sets up (docs/producto/asistente-eventos.md): a league, a tournament or a
/// league's next phase.
enum SetupMode { league, tournament, phase }

/// The steps of each mode, in order; the canvas names them.
enum SetupStep {
  kind,
  event,
  phases,
  categories,
  tests,
  team,
  mats,
  carry,
  entries,
  review;

  /// Without [withTests], one sport's rules for everyone: no «Pruebas» step (Raul, 2026-12-14).
  static List<SetupStep> of(SetupMode mode, {bool withTests = true}) => [
    for (final s in switch (mode) {
      SetupMode.league => [
        kind,
        event,
        phases,
        categories,
        tests,
        team,
        review,
      ],
      SetupMode.tournament => [kind, event, categories, tests, team, review],
      SetupMode.phase => [event, tests, carry, mats, entries, review],
    })
      if (withTests || s != SetupStep.tests) s,
  ];
}

/// A category: its name, ages and, if any, its weight or height class; each test says how it
/// plays (Raul, 2026-12-12).
class SetupCategory {
  SetupCategory({
    required this.name,
    required this.minAge,
    required this.maxAge,
    this.division,
  });

  factory SetupCategory.fromJson(Map<String, dynamic> json) => SetupCategory(
    name: json['name'] as String,
    minAge: json['minAge'] as int,
    maxAge: json['maxAge'] as int,
    division: CategoryDivision.maybeFromJson(json['division']),
  );

  String name;
  int minAge;
  int maxAge;
  CategoryDivision? division;

  Map<String, dynamic> toJson() => {
    'name': name,
    'minAge': minAge,
    'maxAge': maxAge,
    'division': division?.toJson(),
  };
}

/// Someone of the team: by [email], or by QR with [name]. No role: what they do is their
/// permissions. [thisPhaseOnly]: a new phase does not bring them (a QR always so).
class SetupPerson {
  SetupPerson({
    this.email,
    this.name,
    this.qr = false,
    required this.permissions,
    this.thisPhaseOnly = false,
  });

  factory SetupPerson.fromJson(Map<String, dynamic> json) => SetupPerson(
    email: json['email'] as String?,
    name: json['name'] as String?,
    qr: json['qr'] as bool? ?? false,
    permissions: EventPermission.fromJson(json['permissions']),
    thisPhaseOnly: json['thisPhaseOnly'] as bool? ?? false,
  );

  String? email;
  String? name;
  bool qr;
  Set<EventPermission> permissions;
  bool thisPhaseOnly;

  String get label => qr ? (name ?? '') : (name ?? email ?? '');

  Map<String, dynamic> toJson() => {
    'email': email,
    'name': name,
    'qr': qr,
    'permissions': [for (final p in permissions) p.wire],
    'thisPhaseOnly': qr || thisPhaseOnly,
  };
}

/// Who comes into the next phase: everyone of the others, some, or nobody yet.
enum EntriesChoice { all, some, none }

/// The assistant's whole state; saved as a draft as it is, and sent at the end.
class SetupDraft {
  SetupDraft({required this.mode, this.fromEventId});

  /// The same work as another kind of event (the first step changes it).
  SetupDraft as(SetupMode other) =>
      SetupDraft.fromJson({...toJson(), 'mode': other.name});

  factory SetupDraft.fromJson(Map<String, dynamic> j) {
    final d = SetupDraft(
      mode: SetupMode.values.byName(j['mode'] as String),
      fromEventId: j['fromEventId'] as String?,
    );
    d
      ..step = j['step'] as int? ?? 0
      ..name = j['name'] as String? ?? ''
      ..date = _date(j['date'])
      ..place = j['place'] as String? ?? ''
      ..discipline = j['discipline'] as String?
      ..mats = j['mats'] as int?
      ..globalStandings = j['globalStandings'] as bool? ?? false
      ..podium = PodiumRules.maybeFromJson(j['podium']) ?? PodiumRules.standard
      ..categoryPodiums = {
        for (final e in (j['categoryPodiums'] as Map? ?? const {}).entries)
          e.key as String: PodiumRules.maybeFromJson(e.value)!,
      }
      ..weight =
          MeasureRequirement.fromJson(j['weight']) ??
          MeasureRequirement.optional
      ..height =
          MeasureRequirement.fromJson(j['height']) ??
          MeasureRequirement.optional
      ..sameSport = j['sameSport'] as bool? ?? true
      ..plannedPhases = j['plannedPhases'] as int? ?? 4
      ..phases = [
        for (final p in j['phases'] as List? ?? const [])
          PlannedPhase.fromJson(p as Map<String, dynamic>),
      ]
      ..categories = [
        for (final c in j['categories'] as List? ?? const [])
          SetupCategory.fromJson(c as Map<String, dynamic>),
      ]
      ..tests = [
        for (final t in j['tests'] as List? ?? const [])
          EventTest.fromJson(t as Map<String, dynamic>),
      ]
      ..order = {
        for (final e in (j['order'] as Map? ?? const {}).entries)
          e.key as String: (e.value as List).cast<String>(),
      }
      ..wildcards = j['wildcards'] as bool? ?? false
      ..severalTests = j['severalTests'] as bool? ?? false
      ..staff = [
        for (final p in j['staff'] as List? ?? const [])
          SetupPerson.fromJson(p as Map<String, dynamic>),
      ]
      ..matManagers = (j['matManagers'] as List?)?.cast<String?>()
      ..carry = {
        for (final e in (j['carry'] as Map? ?? const {}).entries)
          e.key as String: e.value as bool,
      }
      ..entries = EntriesChoice.values.byName(j['entries'] as String? ?? 'all')
      ..chosen = (j['chosen'] as List? ?? const []).cast<String>()
      ..guardianConsent = j['guardianConsent'] as bool? ?? false;
    return d;
  }

  final SetupMode mode;

  /// Preparing a phase: the league's phase it is asked from.
  final String? fromEventId;
  int step = 0;

  String name = '';
  DateTime? date;
  String place = '';

  /// The sport's code; in a league with the same sport in every phase, theirs too.
  String? discipline;

  /// Null: as the phase before (preparing a phase) or decided on the day.
  int? mats;
  bool globalStandings = false;
  PodiumRules podium = PodiumRules.standard;

  /// Categories with medals of their own, by name.
  Map<String, PodiumRules> categoryPodiums = {};
  MeasureRequirement weight = MeasureRequirement.optional;
  MeasureRequirement height = MeasureRequirement.optional;

  /// «¿Todas las fases del mismo deporte?» (Raul, 2026-12-12: yes unless said).
  bool sameSport = true;
  int plannedPhases = 4;

  /// The phases after the first: what the club knows of each.
  List<PlannedPhase> phases = [];
  List<SetupCategory> categories = [];

  /// Each with its plays by category name.
  List<EventTest> tests = [];

  /// Each category's tests by name, in the order it plays them; a category left out, as listed.
  Map<String, List<String>> order = {};
  bool wildcards = false;

  /// «Varias pruebas en el evento»; off, a sport with rules is the only test.
  bool severalTests = false;
  List<SetupPerson> staff = [];

  /// «Qué se trae»: staff, categories, organizations, measures, tests.
  Map<String, bool> carry = {};

  /// Each mat's manager the club picked; null: as in the phase before.
  List<String?>? matManagers;
  EntriesChoice entries = EntriesChoice.all;

  /// Person ids chosen to enter again, with [EntriesChoice.some].
  List<String> chosen = [];
  bool guardianConsent = false;

  static const carryDefaults = {
    'staff': true,
    'categories': true,
    'organizations': true,
    'measures': true,
    'tests': false,
  };

  bool carries(String part) => carry[part] ?? carryDefaults[part]!;

  /// Who leads each mat: the club's pick or the phase before's, only among
  /// [coming] (the team that comes and may run a mat), each on one mat.
  List<String?> managersFor(List<String?> before, Set<String> coming) {
    final picked = matManagers ?? before;
    final taken = <String>{};
    return [
      for (var i = 0; i < (mats ?? before.length); i++)
        switch (picked.elementAtOrNull(i)) {
          final String id
              when carries('staff') && coming.contains(id) && taken.add(id) =>
            id,
          _ => null,
        },
    ];
  }

  /// The categories a test can name: the assistant's, or those the phase brings.
  List<String> categoryNames(List<String> fromPhase) => mode == SetupMode.phase
      ? (carries('categories') ? fromPhase : const [allAgesName])
      : [for (final c in categories) c.name];

  /// The category a new event is born with when the club brings none (montar-evento.md).
  static const allAgesName = 'Todas las edades';

  /// The tests [category] plays, in its order.
  List<String> testsOf(String category) {
    final playing = [
      for (final t in tests)
        if (t.plays?.any((p) => p.category == category) ?? false) t.name,
    ];
    final own = order[category];
    if (own == null ||
        own.toSet().length != playing.toSet().length ||
        !own.toSet().containsAll(playing)) {
      return playing;
    }
    return own;
  }

  Map<String, dynamic> toJson() => {
    'mode': mode.name,
    'fromEventId': fromEventId,
    'step': step,
    'name': name,
    'date': _day(date),
    'place': place,
    'discipline': discipline,
    'mats': mats,
    'globalStandings': globalStandings,
    'podium': podium.toJson(),
    'categoryPodiums': {
      for (final e in categoryPodiums.entries) e.key: e.value.toJson(),
    },
    'weight': weight.toJson(),
    'height': height.toJson(),
    'sameSport': sameSport,
    'plannedPhases': plannedPhases,
    'phases': [for (final p in phases) p.toJson()],
    'categories': [for (final c in categories) c.toJson()],
    'tests': [for (final t in tests) t.toJson(byName: true)],
    'order': order,
    'wildcards': wildcards,
    'severalTests': severalTests,
    'staff': [for (final p in staff) p.toJson()],
    'carry': carry,
    'matManagers': matManagers,
    'entries': entries.name,
    'chosen': chosen,
    'guardianConsent': guardianConsent,
  };

  /// One test, [sport]'s (null: it has no rules or the event needs several): every category
  /// plays it and «Pruebas» is skipped. Not when preparing a phase: it brings its own.
  bool oneSportTest(Map<String, dynamic>? sportRules) =>
      mode != SetupMode.phase && !severalTests && sportRules != null;

  /// With [oneSportTest], [test] played by every category, as the only test.
  void useOnly(EventTest test) => tests = [
    test.withPlays(const TestFormat(), [
      for (final c in categories) TestPlay(category: c.name),
    ]),
  ];

  Map<String, List<String>> _orders(List<String> names) => {
    for (final c in names)
      if (testsOf(c).length > 1) c: testsOf(c),
  };

  /// POST /api/v1/events/setup.
  Map<String, dynamic> toSetupRequest(String? draftId) => {
    'kind': mode == SetupMode.league ? 'LEAGUE' : 'COMPETITION',
    'name': name.trim(),
    'date': _day(date),
    'place': place.trim(),
    'discipline': discipline,
    'mats': mats ?? 1,
    'globalStandings': globalStandings,
    if (mode == SetupMode.league) ...{
      'plannedPhases': plannedPhases,
      'phases': [
        for (final p in phases)
          if (p.number <= plannedPhases) p.toJson(),
      ],
    },
    'weight': weight.toJson(),
    'height': height.toJson(),
    'podium': podium.sendable.toJson(),
    'categories': [
      for (final c in categories)
        {...c.toJson(), 'podium': categoryPodiums[c.name]?.sendable.toJson()},
    ],
    'tests': [for (final t in tests) t.toJson(byName: true)],
    'order': _orders([for (final c in categories) c.name]),
    'wildcards': wildcards,
    'staff': [for (final p in staff) p.toJson()],
    'draftId': draftId,
  };

  /// POST /api/v1/events/{fromEventId}/league/phases.
  Map<String, dynamic> toPrepareRequest(
    String? draftId,
    List<String> fromPhase,
    List<String?> managers,
  ) => {
    'name': name.trim(),
    'date': _day(date),
    'place': place.trim(),
    'discipline': discipline,
    'mats': mats,
    'matManagers': managers,
    'carry': {...carryDefaults, ...carry},
    if (tests.isNotEmpty) ...{
      'tests': [for (final t in tests) t.toJson(byName: true)],
      'order': _orders(categoryNames(fromPhase)),
    },
    if (entries == EntriesChoice.some) 'reenrol': chosen,
    'guardianConsent': guardianConsent,
    'draftId': draftId,
  };

  static String? _day(DateTime? d) => d?.toIso8601String().substring(0, 10);

  static DateTime? _date(Object? json) => switch (json) {
    final String d => DateTime.parse(d),
    _ => null,
  };
}
