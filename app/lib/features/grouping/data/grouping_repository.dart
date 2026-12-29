import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/state/session_controller.dart';
import '../state/group_draft.dart';
import 'grouping_models.dart';

final groupingRepositoryProvider = Provider<GroupingRepository>(
  (ref) => GroupingRepository(ref.watch(apiProvider)),
);

class GroupingRepository {
  GroupingRepository(this._dio);

  final Dio _dio;

  Future<List<CategorySummary>> categories(String eventId) async {
    final response = await _dio.get<List<dynamic>>(
      '/api/v1/events/$eventId/categories',
    );
    return [
      for (final json in response.data!)
        CategorySummary.fromJson(json as Map<String, dynamic>),
    ];
  }

  /// The weight and height measured on the day.
  Future<void> measure(
    String eventId,
    String participantId, {
    required int? heightCm,
    required double? weightKg,
  }) => _dio.put<void>(
    '/api/v1/events/$eventId/participants/$participantId/measures',
    data: {'heightCm': heightCm, 'weightKg': weightKg},
  );

  Future<List<CategoryParticipant>> participants(
    String eventId,
    String categoryId,
  ) async {
    final response = await _dio.get<List<dynamic>>(
      '/api/v1/events/$eventId/categories/$categoryId/participants',
    );
    return [
      for (final json in response.data!)
        CategoryParticipant.fromJson(json as Map<String, dynamic>),
    ];
  }

  /// The group waits, with no mat, until it is sent ([sendGroups]).
  Future<CreatedGroups> create(
    String eventId,
    String categoryId,
    DraftGroup group,
  ) async {
    final response = await _dio.post<Map<String, dynamic>>(
      groupsPath(eventId),
      data: groupBody(categoryId, group),
    );
    return CreatedGroups.fromJson(response.data!);
  }

  static String groupsPath(String eventId) => '/api/v1/events/$eventId/groups';

  Future<List<WaitingGroup>> waitingGroups(String eventId) async {
    final response = await _dio.get<List<dynamic>>(
      '/api/v1/events/$eventId/waiting-groups',
    );
    return [
      for (final json in response.data!)
        WaitingGroup.fromJson(json as Map<String, dynamic>),
    ];
  }

  /// All to [matId], or each to the mat that will be free first if null. All or none: 409 if one was
  /// already sent.
  Future<List<SentGroup>> sendGroups(
    String eventId,
    List<String> groupIds, {
    String? matId,
  }) async {
    final response = await _dio.post<List<dynamic>>(
      '/api/v1/events/$eventId/waiting-groups/send',
      data: {'groupIds': groupIds, 'matId': matId},
    );
    return [
      for (final json in response.data!)
        (
          number: (json as Map<String, dynamic>)['number'] as int,
          matNumber: json['matNumber'] as int?,
        ),
    ];
  }

  static Map<String, dynamic> groupBody(String categoryId, DraftGroup group) =>
      {
        'categoryId': categoryId,
        'hold': true,
        'groups': [
          group.ofTeams
              ? {
                  'teamIds': group.members,
                  if (group.ghostMode) 'ghostTeams': group.ghostTeams,
                }
              : {'participantIds': group.members, 'ghostIds': group.ghosts},
        ],
      };

  static String teamsPath(String eventId, String categoryId) =>
      '/api/v1/events/$eventId/categories/$categoryId/teams';

  Future<List<Team>> teams(String eventId, String categoryId) async {
    final response = await _dio.get<List<dynamic>>(
      '/api/v1/events/$eventId/categories/$categoryId/teams',
    );
    return [
      for (final json in response.data!)
        Team.fromJson(json as Map<String, dynamic>),
    ];
  }

  /// [ghostIds]: those of [participantIds] who fill the team in without scoring for it.
  Future<Team> createTeam(
    String eventId,
    String categoryId,
    List<String> participantIds, {
    List<String> ghostIds = const [],
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      teamsPath(eventId, categoryId),
      data: {'participantIds': participantIds, 'ghostIds': ghostIds},
    );
    return Team.fromJson(response.data!);
  }

  /// 409 once a match of the group has started.
  Future<void> undoGroup(String eventId, String groupId) =>
      _dio.delete<void>('/api/v1/events/$eventId/groups/$groupId');

  Future<void> deleteTeam(String eventId, String teamId) =>
      _dio.delete<void>('/api/v1/events/$eventId/teams/$teamId');
}
