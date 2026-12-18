import 'package:brackety/features/events/state/events_providers.dart';
import 'package:brackety/features/group_standings/data/group_standings.dart';
import 'package:brackety/features/group_standings/ui/group_standings_screen.dart';
import 'package:brackety/l10n/gen/app_localizations.dart';
import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

class _Repository extends Fake implements GroupStandingsRepository {
  _Repository(this.current);

  GroupStandings current;
  List<String>? decided;

  @override
  Future<GroupStandings> load(GroupRef group) async => current;

  @override
  Future<GroupStandings> decide(GroupRef group, List<String> order) async {
    decided = order;
    return current = GroupStandings(
      groupNumber: current.groupNumber,
      complete: true,
      awaitsMatManager: false,
      rows: [
        for (final (i, id) in order.indexed)
          _row(
            id,
            current.rows.firstWhere((r) => r.competitorId == id).name,
            place: i + 1,
          ),
        for (final r in current.rows)
          if (!order.contains(r.competitorId)) r,
      ],
    );
  }
}

StandingsRow _row(
  String id,
  String name, {
  int place = 1,
  bool tied = false,
  int wins = 2,
}) => StandingsRow(
  competitorId: id,
  name: name,
  wins: wins,
  points: 7,
  warnings: 1,
  place: place,
  tied: tied,
);

/// The group's places counting every test, and the mat manager's order for a tie
/// (docs/producto/competicion-2026-12-20.md, step 4 and 5).
void main() {
  // Their data now follows the live socket, which looks for a saved session first.
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  const sizes = {
    'phone': Size(360, 800),
    'tablet': Size(800, 1280),
    'desktop': Size(1440, 900),
  };

  // Lucía and Hugo tie for first; Alba third, Mario third too.
  GroupStandings tie({bool complete = true}) => GroupStandings(
    groupNumber: 2,
    complete: complete,
    awaitsMatManager: complete,
    pendingTie: complete ? PendingTie.decide : null,
    rows: [
      _row('a', 'Lucía García', tied: true),
      _row('b', 'Hugo Martín', tied: true),
      _row('c', 'Alba Ruiz', place: 3, wins: 1),
      _row('d', 'Mario Díaz', place: 3, wins: 1),
    ],
  );

  Future<_Repository> open(
    WidgetTester tester,
    GroupStandings standings, {
    Size size = const Size(360, 800),
    double scale = 1,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final repository = _Repository(standings);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          groupStandingsRepositoryProvider.overrideWithValue(repository),
          myPermissionsProvider.overrideWith((ref, eventId) => const {}),
        ],
        child: MaterialApp(
          builder: (_, child) => ToastHost(child: child!),
          theme: lightTheme(),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...coreLocalizationsDelegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: const GroupStandingsScreen(eventId: 'e1', groupId: 'g1'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return repository;
  }

  for (final MapEntry(key: device, value: size) in sizes.entries) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('the mat manager orders a tie for first on $device '
          'with text at ${scale * 100}%', (tester) async {
        final repository = await open(tester, tie(), size: size, scale: scale);

        expect(find.text('Group 2 standings'), findsOneWidget);
        // A table with its columns; each row read whole, in words.
        expect(find.text('Pts'), findsOneWidget);
        expect(
          find.byWidgetPredicate(
            (w) =>
                w is Semantics &&
                (w.properties.label?.contains('2 wins, 7 points, 1 warning') ??
                    false),
          ),
          findsNWidgets(2),
        );
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        expect(tester.takeException(), isNull);

        // The order to save is under the table: scrolled to, as a phone would.
        await tester.scrollUntilVisible(
          find.text('Save the order'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        expect(find.text('1. Lucía García'), findsOneWidget);
        final down = find.byTooltip('Move down').first;
        await tester.ensureVisible(down);
        await tester.pumpAndSettle();
        await tester.tap(down);
        await tester.pumpAndSettle();
        expect(find.text('1. Hugo Martín'), findsOneWidget);
        await tester.ensureVisible(find.text('Save the order'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Save the order'));
        await tester.pumpAndSettle();

        expect(repository.decided, ['b', 'a']);
        // Decided: the order to save is gone, Hugo is first.
        expect(find.text('Save the order'), findsNothing);
        expect(find.text('Order saved'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('a group still playing says so and asks nothing yet', (
    tester,
  ) async {
    await open(tester, tie(complete: false));

    expect(
      find.text(
        'Provisional, with a tie: the mat manager will decide it when the group ends.',
      ),
      findsOneWidget,
    );
    expect(find.text('Save the order'), findsNothing);
    expect(find.byTooltip('Tied'), findsNWidgets(2));
  });
}
