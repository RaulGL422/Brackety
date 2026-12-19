import 'sex.dart';

enum DivisionMeasure { weight, height, sex }

/// One level of a category's divisions: a weight or height class, as in any sport (over [over]
/// and up to [upTo], kg or cm, either open: «-40 kg» is [upTo] 40, «+40 kg» [over] 40) or a [sex].
class CategoryDivision {
  const CategoryDivision({
    required this.measure,
    this.over,
    this.upTo,
    this.sex,
  });

  static CategoryDivision? maybeFromJson(Object? json) => switch (json) {
    final Map<String, dynamic> j => CategoryDivision(
      measure: switch (j['measure']) {
        'HEIGHT' => DivisionMeasure.height,
        'SEX' => DivisionMeasure.sex,
        _ => DivisionMeasure.weight,
      },
      over: j['over'] as int?,
      upTo: j['upTo'] as int?,
      sex: Sex.fromJson(j['sex']),
    ),
    _ => null,
  };

  static List<CategoryDivision> listFromJson(Object? json) => [
    for (final d in json as List? ?? const []) ?maybeFromJson(d),
  ];

  /// [limits] (30, 40) as classes: -30, -40 and +40.
  static List<CategoryDivision> fromLimits(
    DivisionMeasure measure,
    List<int> limits,
  ) {
    final sorted = limits.toSet().toList()..sort();
    return [
      for (final (i, l) in sorted.indexed)
        CategoryDivision(
          measure: measure,
          over: i == 0 ? null : sorted[i - 1],
          upTo: l,
        ),
      if (sorted.isNotEmpty)
        CategoryDivision(measure: measure, over: sorted.last),
    ];
  }

  final DivisionMeasure measure;
  final int? over;
  final int? upTo;
  final Sex? sex;

  String get unit => measure == DivisionMeasure.weight ? 'kg' : 'cm';

  /// As a class is named: «-40 kg», «+40 kg». A sex has its own words, in the screens.
  String get label => upTo != null ? '-$upTo $unit' : '+$over $unit';

  bool get empty => measure == DivisionMeasure.sex
      ? sex == null
      : over != null && upTo != null && over! >= upTo!;

  /// Two levels of the same measure that leave no one in both.
  static bool apart(CategoryDivision? a, CategoryDivision? b) {
    if (a == null || b == null || a.measure != b.measure) return false;
    if (a.measure == DivisionMeasure.sex) return a.sex != b.sex;
    return (a.upTo != null && b.over != null && a.upTo! <= b.over!) ||
        (b.upTo != null && a.over != null && b.upTo! <= a.over!);
  }

  Map<String, dynamic> toJson() => {
    'measure': measure.name.toUpperCase(),
    'over': over,
    'upTo': upTo,
    'sex': sex?.toJson(),
  };

  @override
  bool operator ==(Object other) =>
      other is CategoryDivision &&
      other.measure == measure &&
      other.over == over &&
      other.upTo == upTo &&
      other.sex == sex;

  @override
  int get hashCode => Object.hash(measure, over, upTo, sex);
}

/// Two categories of the same ages leave no one in both when any pair of their levels is apart.
bool divisionsApart(List<CategoryDivision> a, List<CategoryDivision> b) =>
    a.any((x) => b.any((y) => CategoryDivision.apart(x, y)));

/// Someone could fall in both: their ages meet and their levels do not keep them apart.
bool categoriesClash(
  ({int minAge, int maxAge, List<CategoryDivision> divisions}) a,
  ({int minAge, int maxAge, List<CategoryDivision> divisions}) b,
) =>
    a.minAge <= b.maxAge &&
    b.minAge <= a.maxAge &&
    !divisionsApart(a.divisions, b.divisions);

/// The levels of every way to split a category: each sex, then each weight class, then each height
/// class, outer first (sex › weight › height). A measure left empty does not split.
List<List<CategoryDivision>> divide({
  List<Sex> sexes = const [],
  List<int> weightLimits = const [],
  List<int> heightLimits = const [],
}) {
  final levels = [
    if (sexes.isNotEmpty)
      [
        for (final s in sexes)
          CategoryDivision(measure: DivisionMeasure.sex, sex: s),
      ],
    if (weightLimits.isNotEmpty)
      CategoryDivision.fromLimits(DivisionMeasure.weight, weightLimits),
    if (heightLimits.isNotEmpty)
      CategoryDivision.fromLimits(DivisionMeasure.height, heightLimits),
  ];
  return levels.fold<List<List<CategoryDivision>>>(
    [[]],
    (paths, level) => [
      for (final path in paths)
        for (final d in level) [...path, d],
    ],
  );
}
