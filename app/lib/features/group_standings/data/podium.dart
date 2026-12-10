/// A finished group and who gets each medal, for the helper at the medal table.
/// [awaitsMatManager]: a tie for first or second still waits for the mat manager, so the places may change.
/// [deliveredAt], [deliveredBy]: medals handed out, when and by whom; null while not.
class Podium {
  const Podium({
    required this.groupId,
    required this.groupNumber,
    required this.awaitsMatManager,
    required this.places,
    this.categoryName,
    this.matNumber,
    this.finishedAt,
    this.deliveredAt,
    this.deliveredBy,
  });

  factory Podium.fromJson(Map<String, dynamic> json) => Podium(
    groupId: json['groupId'] as String,
    groupNumber: json['groupNumber'] as int,
    categoryName: json['categoryName'] as String?,
    matNumber: json['matNumber'] as int?,
    finishedAt: switch (json['finishedAt']) {
      final String at => DateTime.parse(at).toLocal(),
      _ => null,
    },
    awaitsMatManager: json['awaitsMatManager'] as bool,
    deliveredAt: switch (json['deliveredAt']) {
      final String at => DateTime.parse(at).toLocal(),
      _ => null,
    },
    deliveredBy: json['deliveredBy'] as String?,
    places: [
      for (final p in json['places'] as List)
        PodiumPlace.fromJson(p as Map<String, dynamic>),
    ],
  );

  final String groupId;
  final int groupNumber;
  final String? categoryName;
  final int? matNumber;
  final DateTime? finishedAt;
  final bool awaitsMatManager;
  final DateTime? deliveredAt;
  final String? deliveredBy;

  /// Best first: one first, one second and the rest third.
  final List<PodiumPlace> places;
}

/// [members]: a team's people, so each gets a medal; empty for a single fighter.
class PodiumPlace {
  const PodiumPlace({
    required this.place,
    required this.name,
    required this.tied,
    this.teamNumber,
    this.members = const [],
    this.club,
  });

  factory PodiumPlace.fromJson(Map<String, dynamic> json) => PodiumPlace(
    place: json['place'] as int,
    name: json['name'] as String,
    teamNumber: json['teamNumber'] as int?,
    members: [
      for (final m in json['members'] as List? ?? const []) m as String,
    ],
    club: json['club'] as String?,
    tied: json['tied'] as bool,
  );

  final int place;
  final String name;
  final int? teamNumber;
  final List<String> members;
  final String? club;
  final bool tied;
}
