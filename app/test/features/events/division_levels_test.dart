import 'package:brackety/features/events/data/category_division.dart';
import 'package:brackety/features/events/data/division_levels.dart';
import 'package:brackety/features/events/data/event_category.dart';
import 'package:brackety/features/events/data/sex.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const sex = DivisionLevel(DivisionMeasure.sex);

  EventCategory leaf(List<CategoryDivision> divisions) =>
      EventCategory(name: 'x', minAge: 8, maxAge: 10, divisions: divisions);

  test('no levels make one leaf with none', () {
    expect(leavesOf(const []), [<CategoryDivision>[]]);
  });

  test('sex then shared weight limits nest outer first', () {
    final made = leavesOf([
      sex,
      const DivisionLevel(DivisionMeasure.weight, shared: [30, 40]),
    ]);
    expect(made, hasLength(6));
    expect(made.first.map((d) => d.measure), [
      DivisionMeasure.sex,
      DivisionMeasure.weight,
    ]);
    expect(made.first.first.sex, Sex.female);
    expect(made.last.first.sex, Sex.male);
  });

  test('each sex can have its own limits', () {
    final made = leavesOf([
      sex,
      const DivisionLevel(
        DivisionMeasure.weight,
        bySex: {
          Sex.female: [28],
          Sex.male: [30, 40],
        },
      ),
    ]);
    int of(Sex s) => made.where((p) => p.first.sex == s).length;
    expect(of(Sex.female), 2);
    expect(of(Sex.male), 3);
  });

  test('a weight level without limits divides nothing', () {
    const empty = DivisionLevel(DivisionMeasure.weight);
    expect(empty.empty, isTrue);
    expect(leavesOf([empty]), [<CategoryDivision>[]]);
  });

  test('the levels come back from the saved leaves', () {
    final saved = [
      for (final path in leavesOf([
        sex,
        const DivisionLevel(DivisionMeasure.weight, shared: [30, 40]),
      ]))
        leaf(path),
    ];
    final levels = levelsOf(saved);
    expect(levels.map((l) => l.measure), [
      DivisionMeasure.sex,
      DivisionMeasure.weight,
    ]);
    expect(levels.last.shared, [30, 40]);
    expect(levels.last.perSex, isFalse);
  });

  test('limits that differ by sex come back as each sex\'s own', () {
    final saved = [
      for (final path in leavesOf([
        sex,
        const DivisionLevel(
          DivisionMeasure.weight,
          bySex: {
            Sex.female: [28],
            Sex.male: [30],
          },
        ),
      ]))
        leaf(path),
    ];
    final weight = levelsOf(saved).last;
    expect(weight.perSex, isTrue);
    expect(weight.bySex[Sex.female], [28]);
    expect(weight.bySex[Sex.male], [30]);
  });
}
