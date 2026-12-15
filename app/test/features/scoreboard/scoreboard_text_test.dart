import 'package:brackety/features/match/data/match_view.dart';
import 'package:brackety/features/scoreboard/ui/scoreboard_text.dart';
import 'package:brackety/l10n/gen/app_localizations_es.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/match_fakes.dart';

void main() {
  final l10n = AppLocalizationsEs();

  String names(String red, String blue) {
    final view = matchView(red: corner(red), blue: corner(blue));
    return '${shortName(l10n, view, Side.red)} / ${shortName(l10n, view, Side.blue)}';
  }

  test(
    'the first name, unless both fighters share it (Trofeo, 2026-12-10)',
    () {
      expect(names('Lucía García', 'Hugo Martín'), 'Lucía / Hugo');
      expect(
        names('Noa Díaz García', 'Noa Moreno Romero'),
        'Noa Díaz / Noa Moreno',
      );
      expect(
        names('Noa Díaz García', 'Noa Díaz Romero'),
        'Noa Díaz García / Noa Díaz Romero',
      );
      expect(names('Noa Díaz', 'Noa Díaz'), 'Noa Díaz / Noa Díaz');
    },
  );
}
