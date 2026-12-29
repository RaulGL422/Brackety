import 'package:brackety_core/brackety_core.dart';
import 'package:dio/dio.dart';

/// A problem a user told about, as the superadmin sees it.
class AdminReport {
  const AdminReport({
    required this.id,
    required this.type,
    required this.reason,
    required this.description,
    required this.author,
    required this.eventName,
    required this.status,
    required this.notes,
    required this.createdAt,
  });

  factory AdminReport.fromJson(Map<String, dynamic> json) => AdminReport(
    id: json['id'] as String,
    type: ReportType.fromWire(json['type'] as String),
    reason: json['reason'] as String,
    description: json['description'] as String,
    author: json['author'] as String?,
    eventName: json['eventName'] as String?,
    status: ReportStatus.fromWire(json['status'] as String),
    notes: json['notes'] as String,
    createdAt: DateTime.parse(json['createdAt'] as String).toLocal(),
  );

  final String id;
  final ReportType type;
  final String reason;
  final String description;

  /// The email, or the name given to someone let in by QR; null once the account is gone.
  final String? author;

  /// Null without an event, or once it is gone.
  final String? eventName;
  final ReportStatus status;
  final String notes;
  final DateTime createdAt;

  AdminReport reviewed(ReportStatus status, String notes) => AdminReport(
    id: id,
    type: type,
    reason: reason,
    description: description,
    author: author,
    eventName: eventName,
    status: status,
    notes: notes,
    createdAt: createdAt,
  );
}

class AdminReportPage {
  const AdminReportPage({
    required this.items,
    required this.page,
    required this.pageCount,
  });

  final List<AdminReport> items;
  final int page;
  final int pageCount;
}

class ReportsApi {
  ReportsApi(this._dio);

  final Dio _dio;

  static const notesMaxLength = 1000;
  static const _base = '/api/v1/admin/reports';
  static const _pageSize = 20;

  /// [status]: null for all of them.
  Future<AdminReportPage> list({
    ReportStatus? status,
    required int page,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      _base,
      queryParameters: {
        'status': ?status?.wire,
        'page': page,
        'size': _pageSize,
      },
    );
    final json = response.data!;
    return AdminReportPage(
      items: [
        for (final item in json['items'] as List)
          AdminReport.fromJson(item as Map<String, dynamic>),
      ],
      page: page,
      pageCount: ((json['total'] as int) / _pageSize).ceil(),
    );
  }

  Future<void> review(String id, ReportStatus status, String notes) => _dio
      .put<void>('$_base/$id', data: {'status': status.wire, 'notes': notes});
}
