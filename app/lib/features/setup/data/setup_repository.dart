import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/state/session_controller.dart';
import '../../league/data/league_models.dart';
import '../../staff/data/temporary_access.dart';
import 'setup_draft.dart';

final setupRepositoryProvider = Provider<SetupRepository>(
  (ref) => SetupRepository(ref.watch(apiProvider)),
);

/// The account's saved drafts, newest first.
final draftsProvider = FutureProvider.autoDispose<List<DraftSummary>>(
  (ref) => ref.watch(setupRepositoryProvider).drafts(),
);

/// Every sport, with the rules a test starts from.
final setupSportsProvider = FutureProvider.autoDispose<List<Sport>>(
  (ref) => ref.watch(setupRepositoryProvider).sports(),
);

/// A draft as «Mis eventos» lists it.
class DraftSummary {
  const DraftSummary({
    required this.id,
    required this.title,
    required this.updatedAt,
    this.eventId,
  });

  factory DraftSummary.fromJson(Map<String, dynamic> json) => DraftSummary(
    id: json['id'] as String,
    title: json['title'] as String,
    updatedAt: DateTime.parse(json['updatedAt'] as String),
    eventId: json['eventId'] as String?,
  );

  final String id;
  final String title;
  final DateTime updatedAt;

  /// Preparing a phase of this event's league; null: a new event.
  final String? eventId;
}

/// The creation assistant's server side (docs/producto/asistente-eventos.md).
class SetupRepository {
  SetupRepository(this._dio);

  final Dio _dio;

  Future<List<DraftSummary>> drafts() async {
    final response = await _dio.get<List<dynamic>>('/api/v1/drafts');
    return [
      for (final d in response.data!)
        DraftSummary.fromJson(d as Map<String, dynamic>),
    ];
  }

  Future<SetupDraft> draft(String id) async {
    final response = await _dio.get<Map<String, dynamic>>('/api/v1/drafts/$id');
    return SetupDraft.fromJson(
      response.data!['content'] as Map<String, dynamic>,
    );
  }

  /// Creates it when [id] is null; returns its id.
  Future<String> saveDraft(String? id, String title, SetupDraft draft) async {
    final data = {
      'eventId': draft.fromEventId,
      'title': title,
      'content': draft.toJson(),
    };
    final response = id == null
        ? await _dio.post<Map<String, dynamic>>('/api/v1/drafts', data: data)
        : await _dio.put<Map<String, dynamic>>(
            '/api/v1/drafts/$id',
            data: data,
          );
    return response.data!['id'] as String;
  }

  Future<void> deleteDraft(String id) =>
      _dio.delete<void>('/api/v1/drafts/$id');

  /// Everything at once; returns the new event and the QR accesses made, to show them once.
  Future<({String eventId, List<TemporaryAccess> accesses})> create(
    Map<String, dynamic> request,
  ) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/v1/events/setup',
      data: request,
    );
    return (
      eventId: response.data!['eventId'] as String,
      accesses: [
        for (final a in response.data!['accesses'] as List? ?? const [])
          TemporaryAccess.fromJson(a as Map<String, dynamic>),
      ],
    );
  }

  /// The league's next phase from [eventId]; returns its event id.
  Future<String> prepare(String eventId, Map<String, dynamic> request) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/v1/events/$eventId/league/phases',
      data: request,
    );
    return response.data!['eventId'] as String;
  }

  /// «Crear deporte»: a sport only this club sees.
  Future<Sport> createSport(String name) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/v1/events/disciplines',
      data: {'name': name},
    );
    return Sport.fromJson(response.data!);
  }

  Future<List<Sport>> sports() async {
    final response = await _dio.get<List<dynamic>>(
      '/api/v1/events/disciplines',
    );
    return sportsFromJson(response.data!);
  }
}
