import 'package:brackety/features/group_standings/data/podium.dart';
import 'package:brackety/features/group_standings/state/group_standings_providers.dart';
import 'package:brackety/features/group_standings/ui/podiums_screen.dart';
import 'package:brackety/l10n/gen/app_localizations.dart';
import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// The medal table: finished groups, the latest first, and who gets each medal.
void main() {
  const sizes = {
    'phone': Size(360, 800),
    'tablet': Size(800, 1280),
    'desktop': Size(1440, 900),
  };

  final podiums = [
    Podium(
      groupId: 'g2',
      groupNumber: 2,
      categoryName: '5-7',
      matNumber: 1,
      finishedAt: DateTime(2026, 12, 20, 11, 42),
      awaitsMatManager: true,
      places: const [
        PodiumPlace(
          place: 1,
          name: 'Lucía García',
          club: 'C.D. Vejer',
          tied: false,
        ),
        PodiumPlace(
          place: 2,
          name: 'Hugo Martín',
          club: 'Club Barbate',
          tied: true,
        ),
        PodiumPlace(
          place: 2,
          name: 'Alba Ruiz',
          club: 'C.D. Vejer',
          tied: true,
        ),
        PodiumPlace(place: 3, name: 'Mario Díaz', tied: false),
      ],
    ),
    Podium(
      groupId: 'g1',
      groupNumber: 1,
      categoryName: '8-10',
      matNumber: 2,
      finishedAt: DateTime(2026, 12, 20, 11, 5),
      awaitsMatManager: false,
      places: const [
        PodiumPlace(
          place: 1,
          name: 'Equipo 3',
          teamNumber: 3,
          members: ['Ana Sanz', 'Leo Gil'],
          tied: false,
        ),
        PodiumPlace(place: 2, name: 'Sara Peña', tied: false),
        PodiumPlace(place: 3, name: 'Iván Mora', tied: false),
      ],
    ),
  ];

  Future<void> open(
    WidgetTester tester,
    List<Podium> shown, {
    Size size = const Size(360, 800),
    double scale = 1,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [podiumsProvider.overrideWith((ref, _) async => shown)],
        child: MaterialApp(
          theme: lightTheme(),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...coreLocalizationsDelegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: const PodiumsScreen(eventId: 'e1'),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  for (final MapEntry(key: device, value: size) in sizes.entries) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('the medal table reads each finished group on $device '
          'with text at ${scale * 100}%', (tester) async {
        final handle = tester.ensureSemantics();
        await open(tester, podiums, size: size, scale: scale);

        expect(find.text('5-7, group 2'), findsOneWidget);
        expect(find.text('Mat 1, finished at 11:42'), findsOneWidget);
        expect(find.text('Lucía García'), findsOneWidget);
        expect(find.textContaining('do not hand out yet'), findsOneWidget);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        expect(tester.takeException(), isNull);

        // The older group, below or beside it, with the team's people for their medals.
        await tester.scrollUntilVisible(
          find.text('Ana Sanz, Leo Gil'),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('Team 3'), findsOneWidget);
        expect(
          tester.getTopLeft(find.text('8-10, group 1')).dy,
          greaterThanOrEqualTo(tester.getTopLeft(find.text('5-7, group 2')).dy),
        );
        expect(tester.takeException(), isNull);
        handle.dispose();
      });
    }
  }

  testWidgets('with no group over it says they will come on their own', (
    tester,
  ) async {
    await open(tester, const []);

    expect(find.textContaining('No group has finished yet'), findsOneWidget);
  });
}
