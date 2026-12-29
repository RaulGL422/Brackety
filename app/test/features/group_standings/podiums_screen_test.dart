import 'package:brackety/features/events/data/my_event.dart';
import 'package:brackety/features/events/state/events_providers.dart';
import 'package:brackety/features/group_standings/data/podium.dart';
import 'package:brackety/features/group_standings/state/group_standings_providers.dart';
import 'package:brackety/features/group_standings/state/podium_deliveries.dart';
import 'package:brackety/features/group_standings/ui/live_medals.dart';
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
    Podium(
      groupId: 'g0',
      groupNumber: 3,
      categoryName: '11-13',
      matNumber: 3,
      finishedAt: DateTime(2026, 12, 20, 10, 40),
      deliveredAt: DateTime(2026, 12, 20, 10, 52),
      deliveredBy: 'ayudante2',
      awaitsMatManager: false,
      places: const [
        PodiumPlace(place: 1, name: 'Noa López', tied: false),
        PodiumPlace(place: 2, name: 'Daniel Pérez', tied: false),
      ],
    ),
  ];

  Future<void> open(
    WidgetTester tester,
    List<Podium> shown, {
    Size size = const Size(360, 800),
    double scale = 1,
    _FakeDeliveries? deliveries,
    bool blocked = false,
    Widget screen = const PodiumsScreen(eventId: 'e1'),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          podiumsProvider.overrideWith((ref, _) async => shown),
          myEventProvider.overrideWith(
            (ref, _) async => MyEvent(
              id: 'e1',
              name: 'Trofeo',
              date: DateTime(2026, 12, 20),
              roles: const {EventRole.club},
              blocked: blocked,
            ),
          ),
          podiumDeliveriesProvider.overrideWith(
            () => deliveries ?? _FakeDeliveries(),
          ),
        ],
        child: MaterialApp(
          builder: (context, child) => ToastHost(child: child!),
          theme: lightTheme(),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...coreLocalizationsDelegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: screen,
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
        expect(find.text('2 to hand out · 1 handed out'), findsOneWidget);
        expect(
          find.text('Can be marked once the tie is decided'),
          findsOneWidget,
        );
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
        expect(find.text('Medals handed out'), findsOneWidget);

        // What was handed out, folded at the end: one line, who and when, and Undo.
        await tester.scrollUntilVisible(
          find.text('Handed out (1)'),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('Noa López'), findsNothing);
        await tester.tap(find.text('Handed out (1)'));
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.text('Handed out at 10:52 by ayudante2'),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('11-13, group 3 · Mat 3'), findsOneWidget);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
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

  testWidgets(
    'opened by a reload, with nothing behind, the way back is there',
    (tester) async {
      await open(tester, const []);

      expect(find.byTooltip('Back to My events'), findsOneWidget);
    },
  );

  testWidgets('marking a group folds it away, with Undo on the notice and in '
      'the list', (tester) async {
    final deliveries = _FakeDeliveries();
    await open(
      tester,
      podiums,
      size: const Size(1440, 900),
      deliveries: deliveries,
    );

    await tester.tap(find.text('Medals handed out'));
    await tester.pumpAndSettle();

    expect(deliveries.sent, [('g1', true)]);
    expect(find.text('Medals handed out'), findsNothing);
    expect(find.text('1 to hand out · 2 handed out'), findsOneWidget);
    expect(find.text('8-10, group 1: handed out'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(deliveries.sent.last, ('g1', false));
    expect(find.text('Medals handed out'), findsOneWidget);

    // From the folded list, at any time; one marked without network says it is not sent yet.
    deliveries.state = {'e1/g1': true};
    await tester.pumpAndSettle();
    await tester.tap(find.text('Handed out (2)'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Not sent yet'), findsOneWidget);
    await tester.tap(find.byTooltip('Undo: 11-13, group 3 · Mat 3'));
    await tester.pumpAndSettle();
    expect(deliveries.sent.last, ('g0', false));
  });

  testWidgets('a mark the server refuses comes back with a notice', (
    tester,
  ) async {
    final deliveries = _FakeDeliveries(accept: false);
    await open(tester, podiums, deliveries: deliveries);

    await tester.scrollUntilVisible(
      find.text('Medals handed out'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Medals handed out'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Could not mark it'), findsOneWidget);
    expect(find.text('Medals handed out'), findsOneWidget);
  });

  testWidgets('with every group handed out it says so', (tester) async {
    await open(tester, [podiums.last]);

    expect(find.text('All handed out'), findsOneWidget);
    expect(find.text('Handed out (1)'), findsOneWidget);
  });

  for (final MapEntry(key: device, value: size) in sizes.entries) {
    testWidgets('in a blocked event nothing is handed out on $device', (
      tester,
    ) async {
      await open(tester, podiums, size: size, blocked: true);

      expect(find.text('5-7, group 2'), findsOneWidget);
      expect(find.text('Medals handed out'), findsNothing);
      await tester.scrollUntilVisible(
        find.text('Handed out (1)'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Handed out (1)'));
      await tester.pumpAndSettle();
      expect(find.text('Undo'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('the medals of «Directo» are handed out unless it is blocked', (
    tester,
  ) async {
    const screen = Scaffold(
      body: SingleChildScrollView(child: LiveMedals(eventId: 'e1')),
    );
    await open(tester, podiums, screen: screen);
    expect(find.byIcon(Icons.check), findsWidgets);
    await tester.pumpWidget(const SizedBox());

    await open(tester, podiums, screen: screen, blocked: true);
    expect(find.textContaining('5-7, group 2'), findsOneWidget);
    expect(find.byIcon(Icons.check), findsNothing);
  });
}

/// Keeps the marks in memory; [accept] false stands for the server refusing them.
class _FakeDeliveries extends PodiumDeliveries {
  _FakeDeliveries({this.accept = true});

  final bool accept;
  final sent = <(String, bool)>[];

  @override
  Map<String, bool> build() => const {};

  @override
  Future<bool> mark(String eventId, String groupId, bool delivered) async {
    sent.add((groupId, delivered));
    state = accept
        ? {...state, '$eventId/$groupId': delivered}
        : ({...state}..remove('$eventId/$groupId'));
    return accept;
  }
}
