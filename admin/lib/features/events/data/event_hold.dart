import 'package:dio/dio.dart';

/// Whether the club has started or finished the event.
enum EventPhase {
  notStarted,
  inProgress,
  finished;

  static EventPhase fromWire(Object? wire) => switch (wire) {
    'IN_PROGRESS' => inProgress,
    'FINISHED' => finished,
    _ => notStarted,
  };
}

DateTime? dateOrNull(Object? json) =>
    json is String ? DateTime.parse(json).toLocal() : null;

/// What the superadmin can do to the event as a whole, and what is already done.
class EventHold {
  const EventHold({
    required this.ownerAccountId,
    this.league,
    this.dateLocked = false,
    this.blockedAt,
    this.deletesOn,
  });

  factory EventHold.fromJson(Map<String, dynamic> json) => EventHold(
    ownerAccountId: json['ownerAccountId'] as String,
    league: json['league'] as String?,
    dateLocked: json['dateLocked'] as bool,
    blockedAt: dateOrNull(json['blockedAt']),
    deletesOn: dateOrNull(json['deletesOn']),
  );

  final String ownerAccountId;

  /// Its league's name when it has more phases: they all change owner together. Null otherwise.
  final String? league;

  /// It has groups or teams, made for the ages people have on this date.
  final bool dateLocked;
  final DateTime? blockedAt;

  /// Deleted: the day it goes for good. Null otherwise.
  final DateTime? deletesOn;

  bool get blocked => blockedAt != null;
  bool get deleted => deletesOn != null;
}

/// The name, date and owner the superadmin corrects, with the reason for the audit.
typedef EventChange = ({
  String name,
  DateTime date,
  String ownerAccountId,
  String reason,
});

/// Holding, deleting and correcting an event (every call is audited with its reason).
class EventHoldApi {
  EventHoldApi(this._dio);

  final Dio _dio;

  Future<void> block(String eventId, String reason) =>
      _post(eventId, 'block', reason);

  Future<void> unblock(String eventId, String reason) =>
      _post(eventId, 'unblock', reason);

  Future<void> delete(String eventId, String reason) =>
      _post(eventId, 'delete', reason);

  Future<void> restore(String eventId, String reason) =>
      _post(eventId, 'restore', reason);

  Future<void> change(String eventId, EventChange change) => _dio.put<void>(
    '/api/v1/admin/events/$eventId',
    data: {
      'name': change.name,
      'date': change.date.toIso8601String().substring(0, 10),
      'ownerAccountId': change.ownerAccountId,
      'reason': change.reason,
    },
  );

  Future<void> _post(String eventId, String action, String reason) =>
      _dio.post<void>(
        '/api/v1/admin/events/$eventId/$action',
        data: {'reason': reason},
      );
}
