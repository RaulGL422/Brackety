import 'package:brackety/features/club/ui/prizes_editor.dart';
import 'package:brackety/features/events/data/club_repository.dart';
import 'package:brackety/features/events/data/event_settings.dart';
import 'package:brackety/features/events/data/podium_rules.dart';
import 'package:brackety/l10n/gen/app_localizations.dart';
import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _Repository extends Fake implements ClubRepository {
  PodiumRules? saved;

  @override
  Future<EventSettings> saveOptions(
    String eventId,
    EventSettings current, {
    PodiumRules? podium,
    bool? severalSports,
  }) async {
    saved = podium;
    return current;
  }
}

/// Ajustes › Premios (docs/producto/ajustes-rediseno.md, sesión 3).
void main() {
  const sizes = {
    'phone': Size(360, 800),
    'tablet': Size(800, 1280),
    'desktop': Size(1440, 900),
  };

  for (final MapEntry(key: device, value: size) in sizes.entries) {
    testWidgets('the club turns the prizes off on $device', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final repository = _Repository();
      final settings = EventSettings(
        name: 'Trofeo',
        date: DateTime(2026, 12, 20),
        managersByMat: const [null],
        matManagers: const [],
        categories: const [],
        matchLength: const Duration(minutes: 2),
        pointsLimit: 0,
        attendancePoints: 0,
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [clubRepositoryProvider.overrideWithValue(repository)],
          child: MaterialApp(
            builder: (_, child) => ToastHost(child: child!),
            theme: lightTheme(),
            localizationsDelegates: const [
              AppLocalizations.delegate,
              ...coreLocalizationsDelegates,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: SingleChildScrollView(
                child: PrizesEditor(eventId: 'e1', settings: settings),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('No prizes'));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 5));

      expect(repository.saved?.prizes, Prizes.none);
      expect(tester.takeException(), isNull);
    });
  }
}
