import 'package:brackety/features/club/ui/warning_ladder.dart';
import 'package:brackety/l10n/gen/app_localizations_es.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final es = AppLocalizationsEs();

  test('grappling: one point each, the 4th disqualifies', () {
    final (points, last) = WarningLadder.fromRules([1], 4);
    expect(points, [1, 1, 1, 1]);
    expect(last, isTrue);
    expect(
      WarningLadder.summary(es, points, last),
      'Resumen: la 1.ª da 1 al rival; la 2.ª da 1 al rival; la 3.ª da 1 al rival; la 4.ª descalifica.',
    );
  });

  test('tambo: every second one gives a point and nothing disqualifies', () {
    final (points, last) = WarningLadder.fromRules([0, 1], 0);
    expect(points, [0, 1]);
    expect(last, isFalse);
    expect(
      WarningLadder.summary(es, points, last),
      'Resumen: la 1.ª no da puntos; la 2.ª da 1 al rival.',
    );
  });
}
