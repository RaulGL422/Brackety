import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/state/session_controller.dart';
import 'podium.dart';

/// A group's places counting every test (Trofeo de Navidad). [complete]: every match is
/// over. [awaitsReferee]: over, and a tie for first or second waits for the referee.
class GroupStandings {
  const GroupStandings({
    required this.groupNumber,
    required this.complete,
    required this.awaitsReferee,
    required this.rows,
  });

  factory GroupStandings.fromJson(Map<String, dynamic> json) => GroupStandings(
    groupNumber: json['groupNumber'] as int,
    complete: json['complete'] as bool,
    awaitsReferee: json['awaitsReferee'] as bool,
    rows: [
      for (final r in json['rows'] as List)
        StandingsRow.fromJson(r as Map<String, dynamic>),
    ],
  );

  final int groupNumber;
  final bool complete;
  final bool awaitsReferee;

  /// Best first; the tied ones next to each other.
  final List<StandingsRow> rows;

  List<StandingsRow> get tied => [
    for (final r in rows)
      if (r.tied) r,
  ];
}

/// [place]: 1, 2 or 3 (every place below is third); tied ones share it. [tied]: in a tie for
/// first or second that the referee breaks once the group is over.
class StandingsRow {
  const StandingsRow({
    required this.competitorId,
    required this.name,
    required this.wins,
    required this.points,
    required this.warnings,
    required this.place,
    required this.tied,
    this.teamNumber,
  });

  factory StandingsRow.fromJson(Map<String, dynamic> json) => StandingsRow(
    competitorId: json['competitorId'] as String,
    name: json['name'] as String,
    teamNumber: json['teamNumber'] as int?,
    wins: json['wins'] as int,
    points: json['points'] as int,
    warnings: json['warnings'] as int,
    place: json['place'] as int,
    tied: json['tied'] as bool,
  );

  final String competitorId;
  final String name;
  final int? teamNumber;
  final int wins;
  final int points;
  final int warnings;
  final int place;
  final bool tied;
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

  /// The referee's order for the tied ones, best first.
  Future<GroupStandings> decide(GroupRef group, List<String> order) async {
    final response = await _dio.put<Map<String, dynamic>>(
      '${_path(group)}/tiebreak',
      data: {'order': order},
    );
    return GroupStandings.fromJson(response.data!);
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
}
