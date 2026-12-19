import 'package:brackety/features/club/ui/category_division_text.dart';
import 'package:brackety/features/events/data/category_division.dart';
import 'package:brackety/features/events/data/sex.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const women = CategoryDivision(measure: DivisionMeasure.sex, sex: Sex.female);
  const men = CategoryDivision(measure: DivisionMeasure.sex, sex: Sex.male);
  const upTo40 = CategoryDivision(measure: DivisionMeasure.weight, upTo: 40);

  test('divide nests sex, then weight, then height, outer first', () {
    final made = divide(
      sexes: Sex.values,
      weightLimits: [40],
      heightLimits: [150],
    );
    expect(made, hasLength(8));
    expect(made.first.map((d) => d.measure), [
      DivisionMeasure.sex,
      DivisionMeasure.weight,
      DivisionMeasure.height,
    ]);
    expect(made.first.first, women);
    expect(made.last.first, men);
  });

  test('without any measure there is one category with no levels', () {
    expect(divide(), [<CategoryDivision>[]]);
    expect(divide(weightLimits: [30, 40]), hasLength(3));
  });

  test('sex apart or weight apart keep two categories of the same ages', () {
    expect(divisionsApart([women, upTo40], [men, upTo40]), isTrue);
    expect(
      divisionsApart(
        [women, upTo40],
        [
          women,
          const CategoryDivision(measure: DivisionMeasure.weight, upTo: 50),
        ],
      ),
      isFalse,
    );
    expect(divisionsApart([], [men]), isFalse);
  });

  test('a division survives its JSON', () {
    final json = [women, upTo40].map((d) => d.toJson()).toList();
    expect(CategoryDivision.listFromJson(json), [women, upTo40]);
  });

  test('limits are whole numbers, sorted, without repeats', () {
    expect(parseLimits('40, 30;40 50'), [30, 40, 50]);
    expect(parseLimits(''), isEmpty);
    expect(parseLimits('30, x'), isNull);
    expect(parseLimits('0'), isNull);
    expect(parseLimits('301'), isNull);
  });
}
