/// What equal wins do in a group (Ajustes, «Podios y empates»).
enum TieRule {
  /// They share the place; the next one takes the next medal.
  share,

  /// [PodiumRules.criteria] in order, then [PodiumRules.fallback].
  criteria,

  /// A match between them, which counts for nothing else.
  match,

  /// The club or the mat's mat manager orders them by hand.
  club;

  String get json => name.toUpperCase();

  static TieRule? fromJson(Object? value) => switch (value) {
    final String v => TieRule.values.asNameMap()[v.toLowerCase()],
    _ => null,
  };
}

/// Whether medals are given at all (Ajustes, «Premios»).
enum Prizes {
  none,
  byGroup;

  String get json => this == none ? 'NONE' : 'BY_GROUP';

  static Prizes fromJson(Object? value) => value == 'NONE' ? none : byGroup;
}

/// How the Podios screen lists what is left to hand out.
enum PodiumOrder {
  latestFirst,
  byCategory;

  String get json => this == latestFirst ? 'LATEST_FIRST' : 'BY_CATEGORY';

  static PodiumOrder fromJson(Object? value) =>
      value == 'BY_CATEGORY' ? byCategory : latestFirst;
}

enum TieCriterion {
  headToHead('HEAD_TO_HEAD'),
  points('POINTS'),
  pointDiff('POINT_DIFF'),
  fewerWarnings('FEWER_WARNINGS');

  const TieCriterion(this.json);

  final String json;

  static TieCriterion? fromJson(Object? value) =>
      values.where((c) => c.json == value).firstOrNull;
}

/// Who gets a medal in a group, down its order by wins, and what a tie does: the event's, and a
/// category's own when it has one.
class PodiumRules {
  const PodiumRules({
    required this.firsts,
    required this.seconds,
    required this.thirds,
    required this.tie,
    this.criteria = const [],
    this.fallback,
    this.prizes = Prizes.byGroup,
    this.order = PodiumOrder.latestFirst,
  });

  /// The server's own until the club says otherwise.
  static const standard = PodiumRules(
    firsts: 1,
    seconds: 1,
    thirds: 2,
    tie: TieRule.criteria,
    criteria: [TieCriterion.points, TieCriterion.fewerWarnings],
    fallback: TieRule.club,
  );

  factory PodiumRules.fromJson(Map<String, dynamic> json) => PodiumRules(
    firsts: json['firsts'] as int,
    seconds: json['seconds'] as int,
    thirds: json['thirds'] as int,
    tie: TieRule.fromJson(json['tie']) ?? TieRule.club,
    criteria: [
      for (final c in json['criteria'] as List? ?? const [])
        ?TieCriterion.fromJson(c),
    ],
    fallback: TieRule.fromJson(json['fallback']),
    prizes: Prizes.fromJson(json['prizes']),
    order: PodiumOrder.fromJson(json['order']),
  );

  static PodiumRules? maybeFromJson(Object? json) => switch (json) {
    final Map<String, dynamic> map => PodiumRules.fromJson(map),
    _ => null,
  };

  /// At most, as the server allows.
  static const maxMedals = 16;

  final int firsts;
  final int seconds;
  final int thirds;
  final TieRule tie;
  final List<TieCriterion> criteria;

  /// For those still level after [criteria]: share, match or club.
  final TieRule? fallback;
  final Prizes prizes;
  final PodiumOrder order;

  int get medals => firsts + seconds + thirds;

  /// The medal of the [index]-th in a group's order, counted from 0: 1 gold, 2 silver, 3 bronze, 0 none.
  int medal(int index) => prizes == Prizes.none
      ? 0
      : index < firsts
      ? 1
      : index < firsts + seconds
      ? 2
      : index < medals
      ? 3
      : 0;

  /// What still-level competitors do once the criteria are spent.
  TieRule get last => tie == TieRule.criteria ? fallback ?? TieRule.club : tie;

  PodiumRules copyWith({
    int? firsts,
    int? seconds,
    int? thirds,
    TieRule? tie,
    List<TieCriterion>? criteria,
    TieRule? fallback,
    Prizes? prizes,
    PodiumOrder? order,
  }) => PodiumRules(
    firsts: firsts ?? this.firsts,
    seconds: seconds ?? this.seconds,
    thirds: thirds ?? this.thirds,
    tie: tie ?? this.tie,
    criteria: criteria ?? this.criteria,
    fallback: fallback ?? this.fallback,
    prizes: prizes ?? this.prizes,
    order: order ?? this.order,
  );

  /// Ready to send: with criteria, at least one and what follows them.
  PodiumRules get sendable => tie == TieRule.criteria
      ? copyWith(
          criteria: criteria.isEmpty ? standard.criteria : criteria,
          fallback: fallback ?? TieRule.club,
        )
      : this;

  Map<String, dynamic> toJson() => {
    'firsts': firsts,
    'seconds': seconds,
    'thirds': thirds,
    'tie': tie.json,
    'criteria': [for (final c in criteria) c.json],
    'fallback': fallback?.json,
    'prizes': prizes.json,
    'order': order.json,
  };

  @override
  bool operator ==(Object other) =>
      other is PodiumRules &&
      other.firsts == firsts &&
      other.seconds == seconds &&
      other.thirds == thirds &&
      other.tie == tie &&
      other.fallback == fallback &&
      other.prizes == prizes &&
      other.order == order &&
      other.criteria.length == criteria.length &&
      [
        for (var i = 0; i < criteria.length; i++)
          criteria[i] == other.criteria[i],
      ].every((same) => same);

  @override
  int get hashCode => Object.hash(
    firsts,
    seconds,
    thirds,
    tie,
    fallback,
    prizes,
    order,
    Object.hashAll(criteria),
  );
}
