import 'package:brackety/app.dart';
import 'package:brackety/features/events/data/my_event.dart';
import 'package:brackety/features/events/state/events_providers.dart';
import 'package:brackety/features/grouping/data/grouping_models.dart';
import 'package:brackety/features/grouping/data/grouping_repository.dart';
import 'package:brackety/features/grouping/state/group_draft.dart';
import 'package:brackety/features/grouping/ui/mat_list.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fakes.dart';
import '../../support/grouping_fakes.dart';

// TR-2 (Trofeo de Navidad, 2026-12-20): the groups made wait in a tab until they are sent to a mat.
void main() {
  const sizes = {
    'phone': Size(360, 800),
    'tablet': Size(800, 1280),
    'desktop': Size(1440, 900),
  };

  WaitingGroup group(int number, {bool sharesMats = false}) => WaitingGroup(
    id: 'g$number',
    number: number,
    categoryName: '7-8',
    members: [
      (name: 'Ana $number', ghost: false),
      (name: 'Bea $number', ghost: true),
    ],
    sharesMats: sharesMats,
    createdBy: 'ayudante1',
  );

  Future<FakeGroupingRepository> open(
    WidgetTester tester, {
    Size size = const Size(360, 800),
    List<WaitingGroup>? groups,
    Set<EventPermission> can = const {EventPermission.groups},
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final repository = FakeGroupingRepository(const [])
      ..waiting.addAll(groups ?? [group(1), group(2), group(3)]);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...sessionOverrides(FakeAuthApi(signedIn: true)),
          groupingRepositoryProvider.overrideWithValue(repository),
          fakeMatsOverride,
          myEventsProvider.overrideWith((ref) async => [helperEvent(can)]),
        ],
        child: const BracketyApp(),
      ),
    );
    await tester.pumpAndSettle();
    pushRoute(tester, '/events/e1/categories');
    await tester.pumpAndSettle();
    return repository;
  }

  Finder tab(int count) => find.bySemanticsLabel('To send, $count');

  /// On a desktop the mats are beside the list; smaller, behind «Send to: …».
  Future<void> pickMat(WidgetTester tester, String mat) async {
    if (find.byType(MatList).evaluate().isEmpty) {
      await tester.tap(find.textContaining('Send to:'));
      await tester.pumpAndSettle();
    }
    await tester.tap(
      find.descendant(of: find.byType(MatList), matching: find.text(mat)),
      warnIfMissed: false,
    );
    await tester.pumpAndSettle();
  }

  for (final MapEntry(key: device, value: size) in sizes.entries) {
    testWidgets('one goes to the mat picked and the rest at once on $device', (
      tester,
    ) async {
      final repository = await open(tester, size: size);
      await tester.tap(tab(3));
      await tester.pumpAndSettle();
      expect(find.text('Ana 1'), findsOneWidget);
      expect(find.text('Bea 1 (wildcard)'), findsOneWidget);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));

      await pickMat(tester, 'Mat 2');
      await tester.tap(find.text('Send to mat 2').first);
      await tester.pumpAndSettle();
      expect(repository.sent.single.$1, ['g1']);
      expect(repository.sent.single.$2, 'm2');
      expect(find.text('Group 1 · Mat 2'), findsOneWidget);
      expect(tab(2), findsOneWidget);
      expect(find.text('Ana 1'), findsNothing);

      await pickMat(tester, 'Automatic');
      await tester.tap(find.text('Send the 2 groups'));
      await tester.pumpAndSettle();
      expect(repository.sent.last.$1, ['g2', 'g3']);
      expect(repository.sent.last.$2, isNull);
      expect(find.text('No groups to send'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('a disabled mat cannot be picked', (tester) async {
    final repository = await open(tester, size: sizes['desktop']!);
    await tester.tap(tab(3));
    await tester.pumpAndSettle();
    await pickMat(tester, 'Mat 3');
    await tester.tap(find.text('Send').first);
    await tester.pumpAndSettle();
    expect(repository.sent.single.$2, isNull);
  });

  testWidgets('one of the free mats is sent there whatever mat is picked', (
    tester,
  ) async {
    await open(tester, groups: [group(1, sharesMats: true)]);
    await tester.tap(tab(1));
    await tester.pumpAndSettle();
    await pickMat(tester, 'Mat 2');
    expect(find.text('Its matches will go to the free mats.'), findsOneWidget);
    expect(find.text('Send to mat 2'), findsNothing);
    await tester.tap(find.text('Send'));
    await tester.pumpAndSettle();
    expect(find.text('Group 1 · Free mats'), findsOneWidget);
  });

  testWidgets('one already sent by someone else says so and none goes', (
    tester,
  ) async {
    final repository = await open(tester)
      ..sendRefusal = 'GROUP_ALREADY_SENT';
    await tester.tap(tab(3));
    await tester.pumpAndSettle();
    repository.waiting.removeAt(0);
    await tester.tap(find.text('Send the 3 groups'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('One of those groups is already on a mat'),
      findsOneWidget,
    );
    expect(tab(2), findsOneWidget);
  });

  testWidgets('a waiting group can be undone', (tester) async {
    final repository = await open(tester, groups: [group(1)]);
    await tester.tap(tab(1));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Undo group'));
    await tester.pumpAndSettle();
    expect(repository.undoneGroups, ['g1']);
    expect(find.text('No groups to send'), findsOneWidget);
  });

  testWidgets('whoever makes no groups has no tab to send them', (
    tester,
  ) async {
    await open(tester, can: const {EventPermission.measures});
    expect(tab(3), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('it fits a phone with text at 200 %', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await open(tester);
    await tester.tap(tab(3));
    await tester.pumpAndSettle();
    expect(find.text('Send the 3 groups'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('the app asks the server to hold every group it makes', () {
    const draft = DraftGroup(members: ['a', 'b', 'c', 'd']);
    expect(GroupingRepository.groupBody('c1', draft), {
      'categoryId': 'c1',
      'hold': true,
      'groups': [
        {
          'participantIds': ['a', 'b', 'c', 'd'],
          'ghostIds': <String>[],
        },
      ],
    });
  });
}
