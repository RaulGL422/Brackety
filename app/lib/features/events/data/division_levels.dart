import 'category_division.dart';
import 'event_category.dart';
import 'sex.dart';

/// One level of a category's divisions as the club builds it: by sex, or by weight or height
/// classes given as limits (30, 40 → «up to 30», «30 to 40», «over 40»). Limits are the same for
/// everyone ([shared]) or, under a sex level, each sex's own ([bySex]).
class DivisionLevel {
  const DivisionLevel(
    this.measure, {
    this.shared = const [],
    this.bySex = const {},
  });

  final DivisionMeasure measure;
  final List<int> shared;
  final Map<Sex, List<int>> bySex;

  bool get perSex => bySex.isNotEmpty;

  List<int> limitsFor(Sex? sex) => (sex == null ? null : bySex[sex]) ?? shared;

  DivisionLevel copyWith({List<int>? shared, Map<Sex, List<int>>? bySex}) =>
      DivisionLevel(
        measure,
        shared: shared ?? this.shared,
        bySex: bySex ?? this.bySex,
      );

  /// A level without limits (a weight level nobody filled in) divides nothing.
  bool get empty =>
      measure != DivisionMeasure.sex &&
      shared.isEmpty &&
      bySex.values.every((l) => l.isEmpty);
}

/// The leaf categories the [levels] make, each as its own levels outer first. No levels: one leaf
/// with none. A weight or height level takes the limits of the sex chosen above it.
List<List<CategoryDivision>> leavesOf(List<DivisionLevel> levels) {
  var paths = <List<CategoryDivision>>[[]];
  for (final level in levels) {
    paths = [
      for (final path in paths)
        ...switch (level.measure) {
          DivisionMeasure.sex => [
            for (final s in Sex.values)
              [...path, CategoryDivision(measure: DivisionMeasure.sex, sex: s)],
          ],
          _ => _classes(level, path),
        },
    ];
  }
  return paths;
}

List<List<CategoryDivision>> _classes(
  DivisionLevel level,
  List<CategoryDivision> path,
) {
  final sex = path
      .where((d) => d.measure == DivisionMeasure.sex)
      .map((d) => d.sex)
      .firstOrNull;
  final limits = level.limitsFor(sex);
  if (limits.isEmpty) return [path];
  return [
    for (final d in CategoryDivision.fromLimits(level.measure, limits))
      [...path, d],
  ];
}

/// The levels the saved [leaves] of one band were made with, outer first. The limits of a sex are
/// its own only when the sexes differ.
List<DivisionLevel> levelsOf(List<EventCategory> leaves) {
  final order = <DivisionMeasure>[];
  for (final leaf in leaves) {
    for (final d in leaf.divisions) {
      if (!order.contains(d.measure)) order.add(d.measure);
    }
  }
  return [
    for (final m in order)
      if (m == DivisionMeasure.sex)
        const DivisionLevel(DivisionMeasure.sex)
      else
        _classLevel(m, leaves),
  ];
}

DivisionLevel _classLevel(DivisionMeasure m, List<EventCategory> leaves) {
  final bySex = <Sex?, Set<int>>{};
  for (final leaf in leaves) {
    final sex = leaf.divisions
        .where((d) => d.measure == DivisionMeasure.sex)
        .map((d) => d.sex)
        .firstOrNull;
    for (final d in leaf.divisions.where((d) => d.measure == m)) {
      bySex.putIfAbsent(sex, () => {}).addAll([?d.over, ?d.upTo]);
    }
  }
  List<int> sorted(Set<int>? s) => (s ?? {}).toList()..sort();
  final sexes = [
    for (final s in Sex.values)
      if (bySex.containsKey(s)) s,
  ];
  final first = sorted(bySex[sexes.firstOrNull] ?? bySex[null]);
  final same = sexes.every((s) => _same(sorted(bySex[s]), first));
  if (sexes.isEmpty || same) {
    return DivisionLevel(m, shared: first);
  }
  return DivisionLevel(m, bySex: {for (final s in sexes) s: sorted(bySex[s])});
}

bool _same(List<int> a, List<int> b) =>
    a.length == b.length &&
    [for (var i = 0; i < a.length; i++) a[i] == b[i]].every((e) => e);
