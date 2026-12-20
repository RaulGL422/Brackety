import 'package:brackety/features/events/data/category_division.dart';
import 'package:brackety/features/events/data/sex.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const women = CategoryDivision(measure: DivisionMeasure.sex, sex: Sex.female);
  const men = CategoryDivision(measure: DivisionMeasure.sex, sex: Sex.male);
  const upTo40 = CategoryDivision(measure: DivisionMeasure.weight, upTo: 40);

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
}
