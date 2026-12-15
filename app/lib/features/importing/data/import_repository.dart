import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/state/session_controller.dart';
import 'import_models.dart';

final importRepositoryProvider = Provider<ImportRepository>(
  (ref) => ImportRepository(ref.watch(apiProvider)),
);

/// The consent text shown in the app; the server only takes this version.
const importConsentVersion = 'v2';

/// All registered ([registered] > 0), or none with the rows that stopped it.
typedef RegisterResult = ({int registered, List<CheckedRow> rows});

class ImportRepository {
  ImportRepository(this._dio);

  final Dio _dio;

  String _path(String eventId) => '/api/v1/events/$eventId/participants/import';

  Future<List<CheckedRow>> check(String eventId, List<ImportRow> rows) async {
    final response = await _dio.post<List<dynamic>>(
      '${_path(eventId)}/check',
      data: _body(rows),
    );
    return _rows(response.data!);
  }

  Future<RegisterResult> register(String eventId, List<ImportRow> rows) async {
    final response = await _dio.post<Map<String, dynamic>>(
      _path(eventId),
      data: _body(rows),
      // A 422 is an answer here: the rows that stopped the registration.
      options: Options(validateStatus: (s) => s == 201 || s == 422),
    );
    final data = response.data!;
    return (
      registered: data['registered'] as int,
      rows: _rows(data['rows'] as List),
    );
  }

  static Map<String, dynamic> _body(List<ImportRow> rows) => {
    'rows': [for (final r in rows) r.toJson()],
    'consentVersion': importConsentVersion,
  };

  static List<CheckedRow> _rows(List<dynamic> json) => [
    for (final r in json) CheckedRow.fromJson(r as Map<String, dynamic>),
  ];
}
