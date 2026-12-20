import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/state/session_controller.dart';
import '../../events/data/my_event.dart';
import 'league_models.dart';

/// The sports a club may pick from.
final sportsProvider = FutureProvider.autoDispose<List<Sport>>(
  (ref) => ref.watch(leagueRepositoryProvider).sports(),
);

final leagueRepositoryProvider = Provider<LeagueRepository>(
  (ref) => LeagueRepository(ref.watch(apiProvider)),
);

/// The league an event is a phase of; every call goes through one of its phases (docs/modulos/liga-fases.md).
class LeagueRepository {
  LeagueRepository(this._dio);

  final Dio _dio;

  String _path(String eventId) => '/api/v1/events/$eventId/league';

  Future<League> league(String eventId) async {
    final response = await _dio.get<Map<String, dynamic>>(_path(eventId));
    return League.fromJson(response.data!);
  }

  Future<League> save(
    String eventId, {
    required String name,
    required Podium podium,
    required List<CategoryPodium> categoryPodiums,
    required bool globalStandings,
    int? plannedPhases,
    List<PlannedPhase>? plan,
    int? attendancePoints,
    Map<int, int>? phaseAttendance,
  }) async {
    final response = await _dio.put<Map<String, dynamic>>(
      _path(eventId),
      data: {
        'name': name,
        'podium': podium.toJson(),
        'categoryPodiums': [for (final c in categoryPodiums) c.toJson()],
        'globalStandings': globalStandings,
        'plannedPhases': ?plannedPhases,
        if (plan != null) 'plan': [for (final p in plan) p.toJson()],
        'attendancePoints': ?attendancePoints,
        if (phaseAttendance != null)
          'phaseAttendance': {
            for (final MapEntry(:key, :value) in phaseAttendance.entries)
              '$key': value,
          },
      },
    );
    return League.fromJson(response.data!);
  }

  /// «Cerrar la liga» (or open it again): only moves it to «Finalizados».
  Future<League> close(String eventId, {required bool closed}) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '${_path(eventId)}/close',
      data: {'closed': closed},
    );
    return League.fromJson(response.data!);
  }

  /// «Crear deporte»: a sport only this club sees.
  Future<Sport> createSport(String name) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/v1/events/disciplines',
      data: {'name': name},
    );
    return Sport.fromJson(response.data!);
  }

  /// Every sport, with or without a scoreboard yet.
  Future<List<Sport>> sports() async {
    final response = await _dio.get<List<dynamic>>(
      '/api/v1/events/disciplines',
    );
    return sportsFromJson(response.data!);
  }

  /// [forNext]: for the phase still to prepare from [eventId], its people too.
  Future<List<LeagueCandidate>> candidates(
    String eventId, {
    bool forNext = false,
  }) async {
    final response = await _dio.get<List<dynamic>>(
      '${_path(eventId)}/candidates',
      queryParameters: {if (forNext) 'forNext': true},
    );
    return [
      for (final c in response.data!)
        LeagueCandidate.fromJson(c as Map<String, dynamic>),
    ];
  }

  /// Returns how many were entered.
  Future<int> reenrol(
    String eventId,
    List<String> personIds, {
    required bool guardianConsent,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '${_path(eventId)}/reenrol',
      data: {'personIds': personIds, 'guardianConsent': guardianConsent},
    );
    return response.data!['added'] as int;
  }

  Future<List<LeaguePrize>> prizes(String eventId) async {
    final response = await _dio.get<List<dynamic>>('${_path(eventId)}/prizes');
    return [
      for (final p in response.data!.cast<Map<String, dynamic>>())
        LeaguePrize.fromJson(p),
    ];
  }

  /// Idempotent: the device without network sends it again.
  Future<void> deliverPrize(
    String eventId,
    String categoryName,
    bool delivered,
  ) => _dio.put<void>(
    '${_path(eventId)}/prizes/${Uri.encodeComponent(categoryName)}',
    data: {'delivered': delivered},
  );

  Future<LeagueStandings> standings(String eventId) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '${_path(eventId)}/standings',
    );
    return LeagueStandings.fromJson(response.data!);
  }
}
