import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/state/session_controller.dart';
import 'group_remark.dart';
import 'group_result.dart';
import 'podium.dart';

/// What a tie for a medal waits for, once the group is over: someone to order it by hand, a
/// tiebreak match to be added, or that match to be fought.
enum PendingTie {
  decide,
  match,
  matchRunning;

  static PendingTie? fromJson(Object? json) => switch (json) {
    'DECIDE' => decide,
    'MATCH' => match,
    'MATCH_RUNNING' => matchRunning,
    _ => null,
  };
}

/// A group's places counting every test (Trofeo de Navidad). [complete]: every match is
/// over. [awaitsMatManager]: over, and a tie for a medal still waits ([pendingTie] says for what).
class GroupStandings {
  const GroupStandings({
    required this.groupNumber,
    required this.complete,
    required this.awaitsMatManager,
    required this.rows,
    this.pendingTie,
  });

  factory GroupStandings.fromJson(Map<String, dynamic> json) => GroupStandings(
    groupNumber: json['groupNumber'] as int,
    complete: json['complete'] as bool,
    awaitsMatManager: json['awaitsMatManager'] as bool,
    pendingTie: PendingTie.fromJson(json['pendingTie']),
    rows: [
      for (final r in json['rows'] as List)
        StandingsRow.fromJson(r as Map<String, dynamic>),
    ],
  );

  final int groupNumber;
  final bool complete;
  final bool awaitsMatManager;
  final PendingTie? pendingTie;

  /// Best first; the tied ones next to each other.
  final List<StandingsRow> rows;

  List<StandingsRow> get tied => [
    for (final r in rows)
      if (r.tied) r,
  ];
}

/// [position]: 1 for the best, shared by those level. [place]: the medal, 1, 2 or 3, or 0 for
/// none; tied ones share it. [tied]: in a tie for a medal that still waits, once the group is over.
/// [decided]: placed by the mat manager's order or a tiebreak match. [warnings] counts those away from
/// any match too ([offMatchWarnings]); [note]: the staff left one.
class StandingsRow {
  const StandingsRow({
    required this.competitorId,
    required this.name,
    required this.wins,
    this.losses = 0,
    required this.points,
    required this.warnings,
    required this.place,
    required this.tied,
    this.decided = false,
    this.teamNumber,
    this.offMatchWarnings = 0,
    this.note = false,
    int? position,
  }) : position = position ?? place;

  factory StandingsRow.fromJson(Map<String, dynamic> json) => StandingsRow(
    competitorId: json['competitorId'] as String,
    name: json['name'] as String,
    teamNumber: json['teamNumber'] as int?,
    wins: json['wins'] as int,
    losses: json['losses'] as int? ?? 0,
    points: json['points'] as int,
    warnings: json['warnings'] as int,
    offMatchWarnings: json['offMatchWarnings'] as int? ?? 0,
    note: json['note'] as bool? ?? false,
    place: json['place'] as int,
    position: json['position'] as int?,
    tied: json['tied'] as bool,
    decided: json['decided'] as bool? ?? false,
  );

  final String competitorId;
  final String name;
  final int? teamNumber;
  final int wins;
  final int losses;
  final int points;
  final int warnings;
  final int offMatchWarnings;
  final bool note;
  final int position;
  final int place;
  final bool tied;
  final bool decided;
}

typedef GroupRef = ({String eventId, String groupId});

final groupStandingsRepositoryProvider = Provider<GroupStandingsRepository>(
  (ref) => GroupStandingsRepository(ref.watch(apiProvider)),
);

class GroupStandingsRepository {
  GroupStandingsRepository(this._dio);

  final Dio _dio;

  String _path(GroupRef group) =>
      '/api/v1/events/${group.eventId}/groups/${group.groupId}';

  Future<GroupStandings> load(GroupRef group) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '${_path(group)}/standings',
    );
    return GroupStandings.fromJson(response.data!);
  }

  /// The mat manager's order for the tied ones, best first.
  Future<GroupStandings> decide(GroupRef group, List<String> order) async {
    final response = await _dio.put<Map<String, dynamic>>(
      '${_path(group)}/tiebreak',
      data: {'order': order},
    );
    return GroupStandings.fromJson(response.data!);
  }

  /// With «Combate de desempate»: the tied ones fight once more on the group's mat.
  Future<GroupStandings> addTiebreak(GroupRef group) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '${_path(group)}/tiebreak-matches',
    );
    return GroupStandings.fromJson(response.data!);
  }

  /// Every group of the event, by category and number, with its places so far.
  Future<List<GroupResult>> results(String eventId) async {
    final response = await _dio.get<List<dynamic>>(
      '/api/v1/events/$eventId/group-results',
    );
    return [
      for (final g in response.data!)
        GroupResult.fromJson(g as Map<String, dynamic>),
    ];
  }

  /// The finished groups of the event, the latest first.
  Future<List<Podium>> podiums(String eventId) async {
    final response = await _dio.get<List<dynamic>>(
      '/api/v1/events/$eventId/podiums',
    );
    return [
      for (final p in response.data!)
        Podium.fromJson(p as Map<String, dynamic>),
    ];
  }

  Future<GroupRemarks> remarks(GroupRef group) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '${_path(group)}/remarks',
    );
    return GroupRemarks.fromJson(response.data!);
  }

  Future<GroupRemarks> addRemark(PendingRemark remark) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/v1/events/${remark.eventId}/groups/${remark.groupId}/remarks',
      data: {
        'id': remark.id,
        'competitorId': remark.competitorId,
        'kind': remark.kind.wire,
        'text': remark.text,
      },
    );
    return GroupRemarks.fromJson(response.data!);
  }

  Future<GroupRemarks> removeRemark(GroupRef group, String remarkId) async {
    final response = await _dio.delete<Map<String, dynamic>>(
      '${_path(group)}/remarks/$remarkId',
    );
    return GroupRemarks.fromJson(response.data!);
  }

  /// «Premios entregados», or undone. The same call twice changes nothing.
  Future<void> deliver(String eventId, String groupId, bool delivered) =>
      _dio.post<void>(
        '/api/v1/events/$eventId/podiums/$groupId/delivered',
        data: {'delivered': delivered},
      );
}
