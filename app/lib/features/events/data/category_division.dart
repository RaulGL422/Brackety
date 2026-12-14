enum DivisionMeasure { weight, height }

/// A weight or height class inside a category's ages, as in any martial art: over [over] and
/// up to [upTo] (kg or cm), either open. «-40 kg» is [upTo] 40; «+40 kg», [over] 40.
class CategoryDivision {
  const CategoryDivision({required this.measure, this.over, this.upTo});

  static CategoryDivision? maybeFromJson(Object? json) => switch (json) {
    final Map<String, dynamic> j => CategoryDivision(
      measure: j['measure'] == 'HEIGHT'
          ? DivisionMeasure.height
          : DivisionMeasure.weight,
      over: j['over'] as int?,
      upTo: j['upTo'] as int?,
    ),
    _ => null,
  };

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

  String get unit => measure == DivisionMeasure.weight ? 'kg' : 'cm';

  /// As a class is named: «-40 kg», «+40 kg».
  String get label => upTo != null ? '-$upTo $unit' : '+$over $unit';

  bool get empty => over != null && upTo != null && over! >= upTo!;

  /// Two classes of the same ages leave no one in both.
  static bool apart(CategoryDivision? a, CategoryDivision? b) {
    if (a == null || b == null || a.measure != b.measure) return false;
    return (a.upTo != null && b.over != null && a.upTo! <= b.over!) ||
        (b.upTo != null && a.over != null && b.upTo! <= a.over!);
  }

  Map<String, dynamic> toJson() => {
    'measure': measure == DivisionMeasure.weight ? 'WEIGHT' : 'HEIGHT',
    'over': over,
    'upTo': upTo,
  };

  @override
  bool operator ==(Object other) =>
      other is CategoryDivision &&
      other.measure == measure &&
      other.over == over &&
      other.upTo == upTo;

  @override
  int get hashCode => Object.hash(measure, over, upTo);
}

/// Someone could fall in both: their ages meet and their classes do not keep them apart.
bool categoriesClash(
  ({int minAge, int maxAge, CategoryDivision? division}) a,
  ({int minAge, int maxAge, CategoryDivision? division}) b,
) =>
    a.minAge <= b.maxAge &&
    b.minAge <= a.maxAge &&
    !CategoryDivision.apart(a.division, b.division);
