import '../../events/data/my_event.dart';
import '../../events/state/events_providers.dart';

/// Where a league goes in «Mis eventos»: what is on now, what comes next, what is over. [between]:
/// a league whose phases so far are over but has more to come, or whose club has not said
/// (docs/producto/asistente-eventos.md): it stays with what comes next until the club closes it.
enum LeagueStage { live, upcoming, between, finished }

/// What a helper or mat manager can open in an event; the club opens its panel instead.
enum EventTask { groups, panel, podiums, mat }

/// A league (or a standalone event, a league of one phase) as «Mis eventos» shows it: its phases the
/// account has a role in, and the one that matters now.
class LeagueOverview {
  factory LeagueOverview(List<MyEvent> phases) {
    final sorted = [...phases]
      ..sort((a, b) => a.phaseNumber.compareTo(b.phaseNumber));
    final live = sorted.where((p) => p.phaseState == PhaseState.inProgress);
    final next = sorted.where((p) => p.phaseState == PhaseState.notStarted);
    final (featured, stage) = live.isNotEmpty
        ? (live.last, LeagueStage.live)
        : next.isNotEmpty
        ? (next.first, LeagueStage.upcoming)
        : _goesOn(sorted.last)
        ? (sorted.last, LeagueStage.between)
        : (sorted.last, LeagueStage.finished);
    return LeagueOverview._(sorted, featured, stage);
  }

  const LeagueOverview._(this.phases, this.featured, this.stage);

  // Only its club decides whether a league goes on; the plan says so when it has one.
  static bool _goesOn(MyEvent last) =>
      !last.isCompetition &&
      !last.leagueClosed &&
      last.isClub &&
      (last.plannedPhases == null || last.phaseNumber < last.plannedPhases!);

  /// The league never said how many phases it has: the club is asked whether it goes on.
  bool get asksWhetherItGoesOn =>
      stage == LeagueStage.between && featured.plannedPhases == null;

  /// The next phase to prepare, when the plan knows it.
  PlannedPhase? get nextPlanned => featured.phasesAhead.firstOrNull;

  final List<MyEvent> phases;

  /// The phase in progress, else the next one to start, else the last one played.
  final MyEvent featured;
  final LeagueStage stage;

  String get name => featured.leagueName;

  /// A league, even with only its first phase yet; a competition is a single event.
  bool get isLeague => !featured.isCompetition;

  /// Phases worth drawing: a league with more than one the account can see.
  bool get hasPhases => isLeague && phases.length > 1;
}

/// «Mis eventos» by section: live and upcoming soonest first, finished latest first.
({
  List<LeagueOverview> live,
  List<LeagueOverview> upcoming,
  List<LeagueOverview> finished,
})
overviewOf(List<MyEvent> events) {
  final leagues = [
    for (final phases in byLeague(events)) LeagueOverview(phases),
  ];
  List<LeagueOverview> at(LeagueStage stage, {bool latestFirst = false}) =>
      leagues.where((l) => l.stage == stage).toList()..sort((a, b) {
        final order = a.featured.date.compareTo(b.featured.date);
        return latestFirst ? -order : order;
      });
  return (
    live: at(LeagueStage.live),
    // Between phases first: the club has a phase to prepare.
    upcoming: [...at(LeagueStage.between), ...at(LeagueStage.upcoming)],
    finished: at(LeagueStage.finished, latestFirst: true),
  );
}

/// What a helper or mat manager can open in [event] now. Before the club starts it only what prepares
/// the day: entries, measures and teams (docs/producto/montar-evento.md); a mat manager's mat, once it
/// starts.
List<EventTask> tasksOf(MyEvent event) => [
  for (final task in _tasks(event))
    if (event.phaseState != PhaseState.notStarted || _prepares(event, task))
      task,
];

// Whoever may start it enters where its start bar is: groups or the panel.
bool _prepares(MyEvent event, EventTask task) => switch (task) {
  EventTask.groups ||
  EventTask.panel when event.can(EventPermission.phase) => true,
  EventTask.groups =>
    event.can(EventPermission.teams) || event.can(EventPermission.measures),
  EventTask.panel => event.can(EventPermission.participants),
  EventTask.podiums || EventTask.mat => false,
};

/// A helper or mat manager with something to do once the club starts the event, and nothing before.
bool waitsForStart(MyEvent event) =>
    !event.isClub &&
    event.phaseState == PhaseState.notStarted &&
    event.permissions.isNotEmpty &&
    tasksOf(event).isEmpty;

List<EventTask> _tasks(MyEvent event) => [
  if (event.buildsGroups &&
      (event.roles.contains(EventRole.grouper) || !event.isClub))
    EventTask.groups,
  if (event.opensPanel && !event.isClub) EventTask.panel,
  if (event.givesMedals && event.can(EventPermission.podiums) && !event.isClub)
    EventTask.podiums,
  if (event.can(EventPermission.ownMat) &&
      event.matNumber != null &&
      event.phaseState == PhaseState.inProgress)
    EventTask.mat,
];

/// A mat manager with their mat opens the event with its tabs (TN-3); the mat goes in the route
/// so it opens offline from the device's cache.
String staffEventRoute(MyEvent event) =>
    '/events/${event.id}/mat/${event.matId}?number=${event.matNumber}';

/// Where each task opens.
String taskRoute(MyEvent event, EventTask task) => switch (task) {
  EventTask.groups => '/events/${event.id}/categories',
  EventTask.panel => '/events/${event.id}/club',
  EventTask.podiums => '/events/${event.id}/podiums',
  EventTask.mat => '/mats/${event.matId}?number=${event.matNumber}',
};
