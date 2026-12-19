/// A warning or a note put on a group's competitor away from any match, or a warning or the
/// disqualification of one of the group's matches (removed only from that match).
enum RemarkKind {
  warning,
  note,
  matchWarning,
  matchDisqualification;

  static RemarkKind fromJson(Object? json) => switch (json) {
    'WARNING' => warning,
    'NOTE' => note,
    'MATCH_DISQUALIFICATION' => matchDisqualification,
    _ => matchWarning,
  };

  String get wire => switch (this) {
    warning => 'WARNING',
    note => 'NOTE',
    matchWarning => 'MATCH_WARNING',
    matchDisqualification => 'MATCH_DISQUALIFICATION',
  };

  bool get fromMatch => this == matchWarning || this == matchDisqualification;
}

/// [id] and [at]: null for a match's. [text]: null for a one-hand warning. For a match's: [match],
/// its number among the group's matches, its [test], [matchId], the [rival]'s name and [clock].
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
    this.matchId,
    this.rival,
    this.clock,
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
    matchId: json['matchId'] as String?,
    rival: json['rival'] as String?,
    clock: switch (json['clockMs']) {
      final int ms => Duration(milliseconds: ms),
      _ => null,
    },
  );

  final String? id;
  final String competitorId;
  final RemarkKind kind;
  final String? text;
  final String? by;
  final DateTime? at;
  final int? match;
  final String? test;
  final String? matchId;
  final String? rival;
  final Duration? clock;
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
