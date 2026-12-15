import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/polling.dart';
import '../auth/data/api_error.dart';
import '../auth/state/session_controller.dart';
import '../events/state/club_providers.dart';

/// The phase's full rulebook (a PDF the club uploads; docs/modulos/prototipo-f1.md).
typedef TestRulebook = ({
  String testId,
  String testName,
  String fileName,
  int sizeBytes,
});

/// What tells one upload from the next: another file, or the same name with other contents.
typedef RulebookFile = ({String fileName, int sizeBytes});

class RulebookRepository {
  RulebookRepository(this._dio);

  final Dio _dio;

  /// The event's rulebook or, with [testId], that test's own.
  static String path(String eventId, [String? testId]) => testId == null
      ? '/api/v1/events/$eventId/rulebook'
      : '/api/v1/events/$eventId/rulebook/tests/$testId';

  /// The tests with a rulebook of their own, in the event's order.
  Future<List<TestRulebook>> tests(String eventId) async {
    final response = await _dio.get<List<dynamic>>('${path(eventId)}/tests');
    return [
      for (final t in response.data!.cast<Map<String, dynamic>>())
        (
          testId: t['testId'] as String,
          testName: t['testName'] as String,
          fileName: t['fileName'] as String,
          sizeBytes: t['sizeBytes'] as int,
        ),
    ];
  }

  /// Null when the phase has none.
  Future<RulebookFile?> info(String eventId) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '${path(eventId)}/info',
    );
    return switch (response.data!) {
      {'fileName': final String name, 'sizeBytes': final int size} => (
        fileName: name,
        sizeBytes: size,
      ),
      _ => null,
    };
  }

  /// Null when the phase has none.
  Future<List<int>?> pdf(String eventId, [String? testId]) async {
    try {
      final response = await _dio.get<List<int>>(
        path(eventId, testId),
        options: Options(responseType: ResponseType.bytes),
      );
      return response.data;
    } on DioException catch (e) {
      if (ApiError.from(e).status == 404) return null;
      rethrow;
    }
  }

  Future<void> upload(
    String eventId,
    String name,
    List<int> bytes, [
    String? testId,
  ]) => _dio.put<void>(
    path(eventId, testId),
    data: FormData.fromMap({
      'file': MultipartFile.fromBytes(bytes, filename: name),
    }),
  );

  Future<void> delete(String eventId, [String? testId]) =>
      _dio.delete<void>(path(eventId, testId));
}

final rulebookRepositoryProvider = Provider<RulebookRepository>(
  (ref) => RulebookRepository(ref.watch(apiProvider)),
);

/// Live: another device uploads, replaces or removes it during the event.
final rulebookInfoProvider = FutureProvider.autoDispose
    .family<RulebookFile?, String>(
      (ref, eventId) => liveReload(
        ref,
        configTopics(eventId),
        () => ref.watch(rulebookRepositoryProvider).info(eventId),
      ),
    );

/// Loaded when the mat screen opens and kept: if the network drops later, the mat manager still
/// has it.
final rulebookPdfProvider = FutureProvider.family<List<int>?, String>(
  (ref, eventId) => ref.watch(rulebookRepositoryProvider).pdf(eventId),
);

final testRulebooksProvider = FutureProvider.autoDispose
    .family<List<TestRulebook>, String>(
      (ref, eventId) => liveReload(
        ref,
        configTopics(eventId),
        () => ref.watch(rulebookRepositoryProvider).tests(eventId),
      ),
    );

/// A test's own rulebook, kept once loaded like the event's.
final testRulebookPdfProvider =
    FutureProvider.family<List<int>?, ({String eventId, String testId})>(
      (ref, key) =>
          ref.watch(rulebookRepositoryProvider).pdf(key.eventId, key.testId),
    );
