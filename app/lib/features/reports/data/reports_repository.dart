import 'package:brackety_core/brackety_core.dart';
import 'package:dio/dio.dart';

/// A problem the account told the superadmin about, and how it is going.
class MyReport {
  const MyReport({
    required this.id,
    required this.reason,
    required this.status,
    required this.createdAt,
  });

  factory MyReport.fromJson(Map<String, dynamic> json) => MyReport(
    id: json['id'] as String,
    reason: json['reason'] as String,
    status: ReportStatus.fromWire(json['status'] as String),
    createdAt: DateTime.parse(json['createdAt'] as String).toLocal(),
  );

  final String id;
  final String reason;
  final ReportStatus status;
  final DateTime createdAt;
}

class ReportsRepository {
  ReportsRepository(this._dio);

  final Dio _dio;

  static const reasonMaxLength = 120;
  static const descriptionMaxLength = 2000;
  static const _path = '/api/v1/reports';

  /// The latest ones, newest first.
  Future<List<MyReport>> mine() async {
    final response = await _dio.get<List<dynamic>>(_path);
    return [
      for (final json in response.data!)
        MyReport.fromJson(json as Map<String, dynamic>),
    ];
  }

  /// [eventId]: only and always with [ReportType.event]. 409 TOO_MANY_REPORTS past the day's limit.
  Future<void> send({
    required ReportType type,
    required String reason,
    required String description,
    String? eventId,
  }) => _dio.post<void>(
    _path,
    data: {
      'type': type.wire,
      'reason': reason,
      'description': description,
      'eventId': eventId,
    },
  );
}
