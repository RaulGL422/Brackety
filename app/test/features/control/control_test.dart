import 'dart:async';

import 'package:brackety/features/club/ui/mats_tab.dart';
import 'package:brackety/features/control/control_repository.dart';
import 'package:brackety/features/events/data/event_settings.dart';
import 'package:brackety/features/events/data/mat_overview.dart';
import 'package:brackety/features/events/data/my_event.dart';
import 'package:brackety/features/events/state/club_providers.dart';
import 'package:brackety/features/events/state/events_providers.dart';
import 'package:brackety/features/grouping/state/grouping_providers.dart';
import 'package:brackety/features/mat/ui/mat_board_screen.dart';
import 'package:brackety/features/match/data/mat_board.dart';
import 'package:brackety/features/offline/state/board_providers.dart';
import 'package:brackety/l10n/gen/app_localizations.dart';
import 'package:brackety_core/brackety_core.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/board_finders.dart';
import '../../support/fakes.dart';
import '../../support/offline_fakes.dart';

class _FakeControl extends ControlRepository {
  _FakeControl() : super(Dio());

  final calls = <String>[];

  @override
  Future<void> moveMatch(String eventId, String matchId, String matId) async =>
      calls.add('moveMatch $eventId $matchId $matId');

  @override
  Future<void> moveGroup(String eventId, String groupId, String matId) async =>
      calls.add('moveGroup $eventId $groupId $matId');

  @override
  Future<void> reorder(
    String eventId,
    String groupId,
    List<String> matchIds,
  ) async => calls.add('reorder $groupId ${matchIds.join(',')}');

  @override
  Future<void> waiveRest(String eventId, String matchId) async =>
      calls.add('waiveRest $eventId $matchId');

  @override
  Future<({int groupsMoved, int teamMatchesToPool})> disableMat(
    String eventId,
    String matId,
    Map<String, String> groupMats,
  ) async {
    calls.add('disableMat $eventId $matId $groupMats');
    return (groupsMoved: 1, teamMatchesToPool: 0);
  }

  @override
  Future<void> enableMat(String eventId, String matId) async =>
      calls.add('enableMat $eventId $matId');

  @override
  Future<void> moveAsMatManager(String matchId, String matId) async =>
      calls.add('mat manager moves $matchId $matId');
}

void main() {
  late _FakeControl control;

  Fighter fighter(String name) =>
      Fighter(participantId: name, name: name, ghost: false);
  final ana = fighter('Ana');
  final bea = fighter('Bea');
  final carla = fighter('Carla');
  final dani = fighter('Dani');

  BoardMatch match(String id, Fighter red, Fighter blue, {bool ok = true}) =>
      BoardMatch(
        id: id,
        groupId: 'g1',
        groupNumber: 3,
        red: red,
        blue: blue,
        status: MatchStatus.pending,
        redScore: 0,
        blueScore: 0,
        available: ok,
        waitReason: ok ? null : WaitReason.resting,
      );

  final board = MatBoard(
    eventId: 'e1',
    matNumber: 2,
    groups: [
      BoardGroup(
        id: 'g1',
        number: 3,
        categoryName: '7-8',
        members: [ana, bea, carla, dani],
      ),
    ],
    matches: [
      match('m1', ana, bea),
      match('m2', carla, dani, ok: false),
      match('m3', ana, carla),
    ],
    recommendedMatchId: 'm1',
  );

  MatOverview mat(String id, int number, String? matManager) => MatOverview(
    id: id,
    number: number,
    matManager: matManager,
    groups: 1,
    pendingMatches: 2,
    matchInProgress: false,
    remaining: Duration.zero,
    estimatedEnd: DateTime(2027, 3, 10, 12),
  );

  final withMats = MatBoard(
    eventId: 'e1',
    matNumber: 2,
    groups: board.groups,
    matches: board.matches,
    recommendedMatchId: 'm1',
    mats: const [
      MatChoice(id: 'mat1', number: 1, disabled: false),
      MatChoice(id: 'mat2', number: 2, disabled: false),
      MatChoice(id: 'mat3', number: 3, disabled: true),
    ],
  );

  Future<void> open(WidgetTester tester, {MatBoard? shown}) async {
    tester.view.physicalSize = const Size(800, 1280);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          clubEventsOverride,
          matBoardProvider.overrideWith((ref, matId) async => shown ?? board),
          controlRepositoryProvider.overrideWithValue(control),
          matsOverviewProvider.overrideWith(
            (ref, eventId) async => [
              mat('mat1', 1, 'arbitro1'),
              mat('mat2', 2, 'arbitro2'),
              mat('mat3', 3, null),
            ],
          ),
        ],
        child: MaterialApp(
          builder: (_, child) => ToastHost(child: child!),
          theme: lightTheme(),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...coreLocalizationsDelegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: const MatBoardScreen(matId: 'mat2', readOnly: true),
        ),
      ),
    );
    await tester.pumpAndSettle();
    // The club's list of what is still to fight starts folded.
    await tester.tap(find.text('To be fought'));
    await tester.pumpAndSettle();
  }

  setUp(() => control = _FakeControl());

  // Unfolded, in the board's order: m1, m2 (resting), m3.
  testWidgets('the club moves a pending match to a mat with a mat manager', (
    tester,
  ) async {
    await open(tester);
    await tester.tap(find.byTooltip('Change').at(1));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Move this match to another mat'));
    await tester.pumpAndSettle();

    // Neither its own mat nor one without a mat manager.
    expect(find.textContaining('Mat 2 ·'), findsNothing);
    expect(find.textContaining('Mat 3 ·'), findsNothing);
    await tester.tap(find.textContaining('Mat 1 · arbitro1'));
    await tester.pumpAndSettle();

    expect(control.calls, ['moveMatch e1 m2 mat1']);
    expect(find.text('Done'), findsOneWidget);
  });

  testWidgets('letting a match skip the rest asks first', (tester) async {
    await open(tester);
    await tester.tap(find.byTooltip('Change').at(1));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Let it start without waiting for the rest'));
    await tester.pumpAndSettle();
    expect(find.text('Start without the least rest?'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(control.calls, isEmpty);

    await tester.tap(find.byTooltip('Change').at(1));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Let it start without waiting for the rest'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Yes, allow'));
    await tester.pumpAndSettle();
    expect(control.calls, ['waiveRest e1 m2']);
  });

  testWidgets(
    'the mat manager sends a match of their queue to a mat with a mat manager',
    (tester) async {
      tester.view.physicalSize = const Size(800, 1280);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final matManagerBoard = MatBoard(
        eventId: 'e1',
        matNumber: 2,
        groups: board.groups,
        matches: board.matches,
        recommendedMatchId: 'm1',
        mats: const [
          MatChoice(id: 'mat1', number: 1, disabled: false),
          MatChoice(id: 'mat2', number: 2, disabled: false),
          MatChoice(id: 'mat3', number: 3, disabled: true),
        ],
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            clubEventsOverride,
            ...quietQueueOverrides(),
            cachedBoardProvider.overrideWith(
              (ref, matId) async => matManagerBoard,
            ),
            controlRepositoryProvider.overrideWithValue(control),
          ],
          child: MaterialApp(
            builder: (_, child) => ToastHost(child: child!),
            theme: lightTheme(),
            localizationsDelegates: const [
              AppLocalizations.delegate,
              ...coreLocalizationsDelegates,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: const MatBoardScreen(matId: 'mat2'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(
        find.descendant(
          of: queueRow('Ana', 'Carla'),
          matching: find.byTooltip('Change'),
        ),
      );
      await tester.pumpAndSettle();
      // Only moving: the rest and the groups are the club's.
      expect(
        find.text('Let it start without waiting for the rest'),
        findsNothing,
      );
      await tester.tap(find.text('Move this match to another mat'));
      await tester.pumpAndSettle();
      expect(find.text('Mat 3'), findsNothing);
      await tester.tap(find.text('Mat 1'));
      await tester.pumpAndSettle();

      expect(control.calls, ['mat manager moves m3 mat1']);
    },
  );

  testWidgets('disabling a mat lets the club choose where each group goes', (
    tester,
  ) async {
    await open(tester, shown: withMats);
    await tester.tap(find.byTooltip('Disable mat'));
    await tester.pumpAndSettle();
    expect(find.text('Disable mat 2?'), findsOneWidget);

    await tester.tap(find.byType(DropdownButtonFormField<String?>));
    await tester.pumpAndSettle();
    // Neither itself nor a mat without a mat manager.
    expect(find.text('Mat 3'), findsNothing);
    await tester.tap(find.text('Mat 1').last);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Disable mat'));
    await tester.pumpAndSettle();

    expect(control.calls, ['disableMat e1 mat2 {g1: mat1}']);
    expect(find.textContaining('Mat disabled: 1 group moved'), findsOneWidget);
  });

  group('the Mats tab shows which mats are out of use (F1-1)', () {
    const sizes = {
      'phone': Size(360, 800),
      'tablet': Size(800, 1280),
      'desktop': Size(1440, 900),
    };

    Future<void> openMats(WidgetTester tester, Size size, {MyEvent? me}) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            myEventsProvider.overrideWith((ref) async => [me ?? clubEvent()]),
            matBoardProvider.overrideWith((ref, matId) async => withMats),
            controlRepositoryProvider.overrideWithValue(control),
            categoriesProvider.overrideWith((ref, _) async => const []),
            // The mat managers are the club's settings: not needed to see the cards.
            eventSettingsProvider.overrideWith(
              (ref, _) => Completer<EventSettings>().future,
            ),
            matsOverviewProvider.overrideWith(
              (ref, eventId) async => [
                mat('mat1', 1, 'arbitro1'),
                mat('mat2', 2, 'arbitro2'),
                MatOverview(
                  id: 'mat3',
                  number: 3,
                  groups: 0,
                  pendingMatches: 0,
                  matchInProgress: false,
                  remaining: Duration.zero,
                  estimatedEnd: DateTime(2027, 3, 10, 12),
                  disabledAt: DateTime(2027, 3, 10, 10, 30),
                  disabledMatManager: 'arbitro3',
                ),
              ],
            ),
          ],
          child: MaterialApp(
            builder: (_, child) => ToastHost(child: child!),
            theme: lightTheme(),
            localizationsDelegates: const [
              AppLocalizations.delegate,
              ...coreLocalizationsDelegates,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: const Scaffold(body: MatsTab(eventId: 'e1')),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    for (final MapEntry(key: device, value: size) in sizes.entries) {
      testWidgets('disable and enable from the card on $device', (
        tester,
      ) async {
        await openMats(tester, size);

        expect(find.text('Mat 3'), findsOneWidget);
        expect(find.textContaining('Out of use since 10:30'), findsOneWidget);
        expect(find.text('arbitro3'), findsOneWidget);
        // Only the mats in use offer "Disable"; the one out of use offers "Enable".
        expect(
          find.widgetWithText(TextButton, 'Disable mat'),
          findsNWidgets(2),
        );

        await tester.ensureVisible(find.text('Enable mat'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Enable mat'));
        await tester.pumpAndSettle();
        expect(control.calls, ['enableMat e1 mat3']);
        expect(
          find.text('Mat 3 back in use with its mat manager.'),
          findsOneWidget,
        );

        await tester.tap(find.widgetWithText(TextButton, 'Disable mat').at(1));
        await tester.pumpAndSettle();
        expect(find.text('Disable mat 2?'), findsOneWidget);
        await tester.tap(find.widgetWithText(FilledButton, 'Disable mat'));
        await tester.pumpAndSettle();
        expect(control.calls.last, 'disableMat e1 mat2 {}');
      });

      testWidgets(
        'a helper who only watches cannot disable nor enable on $device',
        (tester) async {
          await openMats(tester, size, me: helperEvent({EventPermission.view}));

          expect(find.textContaining('Out of use since 10:30'), findsOneWidget);
          expect(find.text('Disable mat'), findsNothing);
          expect(find.text('Enable mat'), findsNothing);
          expect(tester.takeException(), isNull);
        },
      );
    }
  });

  testWidgets('the group moves and its pending matches can be reordered', (
    tester,
  ) async {
    await open(tester);
    final groupMenu = find.byTooltip('Change').last;
    await tester.ensureVisible(groupMenu);
    await tester.tap(groupMenu);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Change the order of the matches'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(control.calls, ['reorder g1 m1,m2,m3']);

    await tester.ensureVisible(groupMenu);
    await tester.tap(groupMenu);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Move the group to another mat'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Mat 1 · arbitro1'));
    await tester.pumpAndSettle();
    expect(control.calls.last, 'moveGroup e1 g1 mat1');
  });
}
