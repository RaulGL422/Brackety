import '../../match/data/match_view.dart' show EndReason, endReasonFromJson;

class MatOverview {
  const MatOverview({
    required this.id,
    required this.number,
    required this.groups,
    required this.pendingMatches,
    required this.matchInProgress,
    required this.remaining,
    required this.estimatedEnd,
    this.matManager,
    this.matchesInReview = 0,
    this.disabledAt,
    this.disabledMatManager,
    this.current,
    this.next,
    this.played = 0,
    this.total = 0,
    this.timeline = const [],
    this.recent = const [],
  });

  factory MatOverview.fromJson(Map<String, dynamic> json) => MatOverview(
    id: json['id'] as String,
    number: json['number'] as int,
    matManager: json['matManager'] as String?,
    groups: json['groups'] as int,
    pendingMatches: json['pendingMatches'] as int,
    matchInProgress: json['matchInProgress'] as bool,
    remaining: Duration(seconds: json['remainingSeconds'] as int),
    estimatedEnd: DateTime.parse(json['estimatedEnd'] as String).toLocal(),
    matchesInReview: json['matchesInReview'] as int? ?? 0,
    disabledAt: switch (json['disabledAt']) {
      final String at => DateTime.parse(at).toLocal(),
      _ => null,
    },
    disabledMatManager: json['disabledMatManager'] as String?,
    current: MatMatch.maybe(json['current']),
    next: MatMatch.maybe(json['next']),
    played: json['played'] as int? ?? 0,
    total: json['total'] as int? ?? 0,
    timeline: [
      for (final s in json['timeline'] as List<dynamic>? ?? const [])
        Stretch.fromJson(s as Map<String, dynamic>),
    ],
    recent: [
      for (final r in json['recent'] as List<dynamic>? ?? const [])
        MatResult.fromJson(r as Map<String, dynamic>),
    ],
  );

  final String id;
  final int number;
  final String? matManager;
  final int groups;
  final int pendingMatches;
  final bool matchInProgress;
  final Duration remaining;
  final DateTime estimatedEnd;

  /// Matches waiting for the club to apply or discard what a phone sent.
  final int matchesInReview;

  /// Out of use since then (F1-1); null while in use.
  final DateTime? disabledAt;

  /// The mat manager it had, who gets it back on enabling it.
  final String? disabledMatManager;

  /// The match on it now and the one expected after.
  final MatMatch? current;
  final MatMatch? next;

  /// Matches played of all it has, the pool's team matches it would take included.
  final int played;
  final int total;

  /// Its day, a stretch per group, in order.
  final List<Stretch> timeline;

  /// Its last finished matches, the latest first.
  final List<MatResult> recent;

  bool get isDisabled => disabledAt != null;
}

class MatMatch {
  const MatMatch({
    required this.red,
    required this.blue,
    required this.redScore,
    required this.blueScore,
    required this.group,
    this.category,
    this.test,
    this.testNumber,
    this.tests,
    this.startedAt,
  });

  static MatMatch? maybe(Object? json) => json is Map<String, dynamic>
      ? MatMatch(
          red: json['red'] as String,
          blue: json['blue'] as String,
          redScore: json['redScore'] as int,
          blueScore: json['blueScore'] as int,
          group: json['group'] as int,
          category: json['category'] as String?,
          test: json['test'] as String?,
          testNumber: json['testNumber'] as int?,
          tests: json['tests'] as int?,
          startedAt: switch (json['startedAt']) {
            final String at => DateTime.parse(at).toLocal(),
            _ => null,
          },
        )
      : null;

  final String red;
  final String blue;
  final int redScore;
  final int blueScore;
  final int group;
  final String? category;

  /// Only in an event with tests: its name and place, «Lucha pie», 3 of 3.
  final String? test;
  final int? testNumber;
  final int? tests;

  /// Only on the match under way.
  final DateTime? startedAt;
}

/// A finished match: [winner] null on a draw; [length] the time its clock ran.
class MatResult {
  const MatResult({
    required this.match,
    required this.finishedAt,
    required this.length,
    this.winner,
    this.matchId,
    this.endReason,
    this.disqualified,
  });

  factory MatResult.fromJson(Map<String, dynamic> json) => MatResult(
    matchId: json['matchId'] as String?,
    match: MatMatch.maybe(json['match'])!,
    winner: switch (json['winner']) {
      'RED' => CompetitorSide.red,
      'BLUE' => CompetitorSide.blue,
      _ => null,
    },
    finishedAt: DateTime.parse(json['finishedAt'] as String).toLocal(),
    length: Duration(seconds: json['seconds'] as int),
    endReason: endReasonFromJson(json['endReason']),
    disqualified: switch (json['disqualified']) {
      'RED' => CompetitorSide.red,
      'BLUE' => CompetitorSide.blue,
      _ => null,
    },
  );

  final String? matchId;
  final MatMatch match;
  final CompetitorSide? winner;
  final DateTime finishedAt;
  final Duration length;

  /// Null when the mat manager finished it early by hand.
  final EndReason? endReason;
  final CompetitorSide? disqualified;
}

enum CompetitorSide { red, blue }

enum StretchState { done, live, todo }

/// A group's time on a mat: played, under way or still to play.
class Stretch {
  const Stretch({
    required this.group,
    required this.from,
    required this.to,
    required this.state,
    this.category,
    this.played = 0,
    this.matches = 0,
  });

  factory Stretch.fromJson(Map<String, dynamic> json) => Stretch(
    group: json['group'] as int,
    category: json['category'] as String?,
    from: DateTime.parse(json['from'] as String).toLocal(),
    to: DateTime.parse(json['to'] as String).toLocal(),
    state: switch (json['state']) {
      'DONE' => StretchState.done,
      'LIVE' => StretchState.live,
      _ => StretchState.todo,
    },
    played: json['played'] as int? ?? 0,
    matches: json['matches'] as int? ?? 0,
  );

  final int group;
  final String? category;
  final DateTime from;
  final DateTime to;
  final StretchState state;

  /// Matches of the group played on the mat, of all it has there.
  final int played;
  final int matches;
}
