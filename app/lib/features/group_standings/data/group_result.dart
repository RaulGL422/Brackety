import 'group_standings.dart';

enum GroupState { todo, live, done }

/// A group in the club's «Resultados»: its places so far and how far it is. [played] of its
/// [matches], tiebreak ones included.
class GroupResult {
  const GroupResult({
    required this.groupId,
    required this.categoryId,
    required this.groupNumber,
    required this.state,
    required this.played,
    required this.matches,
    required this.rows,
    this.categoryName,
    this.matNumber,
    this.finishedAt,
    this.pendingTie,
  });

  factory GroupResult.fromJson(Map<String, dynamic> json) => GroupResult(
    groupId: json['groupId'] as String,
    categoryId: json['categoryId'] as String,
    categoryName: json['categoryName'] as String?,
    groupNumber: json['groupNumber'] as int,
    matNumber: json['matNumber'] as int?,
    state: switch (json['state']) {
      'DONE' => GroupState.done,
      'LIVE' => GroupState.live,
      _ => GroupState.todo,
    },
    played: json['played'] as int,
    matches: json['matches'] as int,
    finishedAt: switch (json['finishedAt']) {
      final String at => DateTime.parse(at).toLocal(),
      _ => null,
    },
    pendingTie: PendingTie.fromJson(json['pendingTie']),
    rows: [
      for (final r in json['rows'] as List)
        ResultRow.fromJson(r as Map<String, dynamic>),
    ],
  );

  final String groupId;
  final String categoryId;
  final String? categoryName;
  final int groupNumber;
  final int? matNumber;
  final GroupState state;
  final int played;
  final int matches;
  final DateTime? finishedAt;
  final PendingTie? pendingTie;

  /// Best first.
  final List<ResultRow> rows;

  List<ResultRow> get tied => [
    for (final r in rows)
      if (r.tied) r,
  ];
}

/// [position]: 1 for the best, shared by those level; [place]: the medal, 1 to 3, or 0.
/// [members]: a team's people; empty for a single fighter. [wins], [points] and [warnings]: as in
/// the group's table.
class ResultRow {
  const ResultRow({
    required this.competitorId,
    required this.name,
    required this.position,
    required this.place,
    required this.tied,
    this.teamNumber,
    this.members = const [],
    this.club,
    this.wins = 0,
    this.points = 0,
    this.warnings = 0,
  });

  factory ResultRow.fromJson(Map<String, dynamic> json) => ResultRow(
    competitorId: json['competitorId'] as String,
    name: json['name'] as String,
    teamNumber: json['teamNumber'] as int?,
    members: [
      for (final m in json['members'] as List? ?? const []) m as String,
    ],
    club: json['club'] as String?,
    position: json['position'] as int,
    place: json['place'] as int,
    tied: json['tied'] as bool,
    // A copy saved on the device before they came has none.
    wins: json['wins'] as int? ?? 0,
    points: json['points'] as int? ?? 0,
    warnings: json['warnings'] as int? ?? 0,
  );

  final String competitorId;
  final String name;
  final int? teamNumber;
  final List<String> members;
  final String? club;
  final int position;
  final int place;
  final bool tied;
  final int wins;
  final int points;
  final int warnings;
}
