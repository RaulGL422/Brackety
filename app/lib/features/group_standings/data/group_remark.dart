/// A warning or a note put on a group's competitor away from any match, or a warning of one of
/// the group's matches ([matchWarning]: removed only from that match).
enum RemarkKind {
  warning,
  note,
  matchWarning;

  static RemarkKind fromJson(Object? json) => switch (json) {
    'WARNING' => warning,
    'NOTE' => note,
    _ => matchWarning,
  };

  String get wire => switch (this) {
    warning => 'WARNING',
    note => 'NOTE',
    matchWarning => 'MATCH_WARNING',
  };
}

/// [id] and [at]: null for a match warning. [text]: null for a one-hand warning. [match]: its
/// number among the group's matches, and [test] its test, for a match warning.
class GroupRemark {
  const GroupRemark({
    required this.competitorId,
    required this.kind,
    this.id,
    this.text,
    this.by,
    this.at,
    this.match,
    this.test,
  });

  factory GroupRemark.fromJson(Map<String, dynamic> json) => GroupRemark(
    id: json['id'] as String?,
    competitorId: json['competitorId'] as String,
    kind: RemarkKind.fromJson(json['kind']),
    text: json['text'] as String?,
    by: json['by'] as String?,
    at: switch (json['at']) {
      final String at => DateTime.parse(at),
      _ => null,
    },
    match: json['match'] as int?,
    test: json['test'] as String?,
  );

  final String? id;
  final String competitorId;
  final RemarkKind kind;
  final String? text;
  final String? by;
  final DateTime? at;
  final int? match;
  final String? test;
}

/// The group's remarks, with the event's warning reasons to pick from.
class GroupRemarks {
  const GroupRemarks({required this.reasons, required this.remarks});

  factory GroupRemarks.fromJson(Map<String, dynamic> json) => GroupRemarks(
    reasons: [for (final r in json['reasons'] as List) r as String],
    remarks: [
      for (final r in json['remarks'] as List)
        GroupRemark.fromJson(r as Map<String, dynamic>),
    ],
  );

  final List<String> reasons;
  final List<GroupRemark> remarks;

  List<GroupRemark> of(String competitorId) => [
    for (final r in remarks)
      if (r.competitorId == competitorId) r,
  ];
}

/// A warning or note put on this device and not on the server yet. [id] is chosen here, so
/// sending it again changes nothing.
class PendingRemark {
  const PendingRemark({
    required this.eventId,
    required this.groupId,
    required this.id,
    required this.competitorId,
    required this.kind,
    required this.text,
  });

  factory PendingRemark.fromJson(Map<String, dynamic> json) => PendingRemark(
    eventId: json['eventId'] as String,
    groupId: json['groupId'] as String,
    id: json['id'] as String,
    competitorId: json['competitorId'] as String,
    kind: RemarkKind.fromJson(json['kind']),
    text: json['text'] as String,
  );

  final String eventId;
  final String groupId;
  final String id;
  final String competitorId;
  final RemarkKind kind;
  final String text;

  Map<String, Object?> toJson() => {
    'eventId': eventId,
    'groupId': groupId,
    'id': id,
    'competitorId': competitorId,
    'kind': kind.wire,
    'text': text,
  };
}
