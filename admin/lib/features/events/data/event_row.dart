import 'event_hold.dart';

class AdminEventRow {
  const AdminEventRow({
    required this.id,
    required this.name,
    required this.date,
    required this.ownerEmail,
    required this.mats,
    required this.entries,
    required this.groups,
    required this.matchesFinished,
    required this.matches,
    this.phase = EventPhase.notStarted,
    this.blocked = false,
    this.deletesOn,
  });

  factory AdminEventRow.fromJson(Map<String, dynamic> json) => AdminEventRow(
    id: json['id'] as String,
    name: json['name'] as String,
    date: DateTime.parse(json['date'] as String),
    ownerEmail: json['ownerEmail'] as String,
    mats: json['mats'] as int,
    entries: json['entries'] as int,
    groups: json['groups'] as int,
    matchesFinished: json['matchesFinished'] as int,
    matches: json['matches'] as int,
    phase: EventPhase.fromWire(json['phaseState']),
    blocked: json['blocked'] as bool,
    deletesOn: dateOrNull(json['deletesOn']),
  );

  final String id;
  final String name;
  final DateTime date;
  final String ownerEmail;
  final int mats;
  final int entries;
  final int groups;
  final int matchesFinished;
  final int matches;
  final EventPhase phase;
  final bool blocked;

  /// Deleted: the day it goes for good.
  final DateTime? deletesOn;
}

class AdminEventPage {
  const AdminEventPage({
    required this.items,
    required this.page,
    required this.size,
    required this.total,
  });

  factory AdminEventPage.fromJson(Map<String, dynamic> json) => AdminEventPage(
    items: [
      for (final e in json['items'] as List)
        AdminEventRow.fromJson(e as Map<String, dynamic>),
    ],
    page: json['page'] as int,
    size: json['size'] as int,
    total: json['total'] as int,
  );

  final List<AdminEventRow> items;
  final int page;
  final int size;
  final int total;

  int get pageCount => total == 0 ? 1 : (total + size - 1) ~/ size;
}
