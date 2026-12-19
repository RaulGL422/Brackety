import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/polling.dart';
import '../auth/state/session_controller.dart';
import '../events/data/my_event.dart';
import '../events/state/club_providers.dart';

/// A PDF of interest the club shares with its staff. [audience] empty: all the staff.
typedef EventDocument = ({
  String id,
  String name,
  String description,
  Set<EventRole> audience,
  String fileName,
  int sizeBytes,
});

class DocumentsRepository {
  DocumentsRepository(this._dio);

  final Dio _dio;

  static String path(String eventId) => '/api/v1/events/$eventId/documents';

  Future<List<EventDocument>> list(String eventId) async {
    final response = await _dio.get<List<dynamic>>(path(eventId));
    return [
      for (final d in response.data!.cast<Map<String, dynamic>>())
        (
          id: d['id'] as String,
          name: d['name'] as String,
          description: d['description'] as String,
          audience: {
            for (final r in d['audience'] as List)
              ?EventRole.fromWire(r as String),
          },
          fileName: d['fileName'] as String,
          sizeBytes: d['sizeBytes'] as int,
        ),
    ];
  }

  Future<List<int>?> pdf(String eventId, String id) async {
    final response = await _dio.get<List<int>>(
      '${path(eventId)}/$id',
      options: Options(responseType: ResponseType.bytes),
    );
    return response.data;
  }

  Future<void> add(
    String eventId, {
    required String name,
    required String description,
    required Set<EventRole> audience,
    required String fileName,
    required List<int> bytes,
  }) => _dio.post<void>(
    path(eventId),
    data: FormData.fromMap({
      'name': name,
      'description': description,
      'audience': [for (final r in audience) r.wire],
      'file': MultipartFile.fromBytes(bytes, filename: fileName),
    }),
  );

  Future<void> edit(
    String eventId,
    String id, {
    required String name,
    required String description,
    required Set<EventRole> audience,
  }) => _dio.patch<void>(
    '${path(eventId)}/$id',
    data: {
      'name': name,
      'description': description,
      'audience': [for (final r in audience) r.wire],
    },
  );

  Future<void> delete(String eventId, String id) =>
      _dio.delete<void>('${path(eventId)}/$id');
}

final documentsRepositoryProvider = Provider<DocumentsRepository>(
  (ref) => DocumentsRepository(ref.watch(apiProvider)),
);

/// Live: the club adds or removes them during the event.
final documentsProvider = FutureProvider.autoDispose
    .family<List<EventDocument>, String>(
      (ref, eventId) => liveReload(
        ref,
        configTopics(eventId),
        () => ref.watch(documentsRepositoryProvider).list(eventId),
      ),
    );

final documentPdfProvider =
    FutureProvider.family<List<int>?, ({String eventId, String id})>(
      (ref, key) =>
          ref.watch(documentsRepositoryProvider).pdf(key.eventId, key.id),
    );
