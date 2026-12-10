import 'dart:async';

import 'package:brackety/app.dart';
import 'package:brackety/core/router.dart';
import 'package:brackety/features/events/data/measure_rules.dart';
import 'package:brackety/features/events/data/my_event.dart';
import 'package:brackety/features/events/state/events_providers.dart';
import 'package:brackety/features/grouping/data/grouping_models.dart';
import 'package:brackety/features/grouping/data/grouping_repository.dart';
import 'package:brackety/features/grouping/state/group_draft.dart';
import 'package:brackety/features/grouping/state/grouping_providers.dart';
import 'package:brackety/features/grouping/ui/mat_list.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fakes.dart';
import '../../support/grouping_fakes.dart';

void main() {
  const sizes = {
    'phone': Size(360, 800),
    'tablet': Size(800, 1280),
    'desktop': Size(1440, 900),
  };

  // Below a desktop's width the new group is a tray: its options unfold.
  Future<void> openOptions(WidgetTester tester) async {
    final options = find.text('Options');
    if (options.evaluate().isEmpty) return;
    await tester.tap(options);
    await tester.pumpAndSettle();
  }

  // On a phone the open tray covers most of the list: folded again to pick.
  Future<void> foldOptions(WidgetTester tester) async {
    final fold = find.byTooltip('Fold the new group');
    if (fold.evaluate().isEmpty) return;
    await tester.tap(fold);
    await tester.pumpAndSettle();
  }

  // The groups made: a tab below a desktop's width, beside the list on a desktop.
  Future<void> showDone(WidgetTester tester) async {
    final tab = find.bySemanticsLabel(RegExp(r'^Groups made, \d+$'));
    if (tab.evaluate().isEmpty) return;
    await tester.tap(tab);
    await tester.pumpAndSettle();
  }

  final createButton = find.textContaining('Create group');

  final participants = [
    for (final (i, name) in ['Ana', 'Bea', 'Carla', 'Diego', 'Eva'].indexed)
      CategoryParticipant(
        id: 'p$i',
        firstName: name,
        lastName: 'Prueba',
        age: 7,
        heightCm: 130 - i,
      ),
    const CategoryParticipant(
      id: 'grouped',
      firstName: 'Zoe',
      lastName: 'Prueba',
      age: 7,
      heightCm: 120,
      groupNumber: 3,
      matNumber: 2,
    ),
  ];

  for (final MapEntry(key: device, value: size) in sizes.entries) {
    testWidgets('a category mixing ages splits the list by age on $device', (
      tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final repository = FakeGroupingRepository(const [
        CategoryParticipant(
          id: 'ana',
          firstName: 'Ana',
          lastName: 'Prueba',
          age: 8,
        ),
        CategoryParticipant(
          id: 'bea',
          firstName: 'Bea',
          lastName: 'Prueba',
          age: 7,
        ),
        CategoryParticipant(
          id: 'cris',
          firstName: 'Cris',
          lastName: 'Prueba',
          age: 7,
        ),
      ]);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            ...sessionOverrides(FakeAuthApi(signedIn: true)),
            groupingRepositoryProvider.overrideWithValue(repository),
            fakeMatsOverride,
            myEventsProvider.overrideWith(
              (ref) async => [
                MyEvent(
                  id: 'e1',
                  name: 'Fase 2',
                  date: DateTime(2027, 1, 24),
                  roles: const {EventRole.grouper},
                  permissions: const {
                    EventPermission.groups,
                    EventPermission.teams,
                    EventPermission.measures,
                  },
                ),
              ],
            ),
          ],
          child: const BracketyApp(),
        ),
      );
      await tester.pumpAndSettle();
      pushRoute(tester, '/events/e1/categories/c1', extra: '7-8');
      await tester.pumpAndSettle();

      // Youngest first, each age under its heading.
      final headings = find.textContaining(RegExp(r'^\d+ years · \d+$'));
      expect(tester.widgetList<Text>(headings).map((t) => t.data), [
        '7 years · 2',
        '8 years · 1',
      ]);
      final names = tester
          .widgetList<Text>(find.textContaining(' Prueba'))
          .map((t) => t.data)
          .toList();
      expect(names, ['Bea Prueba', 'Cris Prueba', 'Ana Prueba']);

      // Picked, the group says whose age is whose.
      await tester.ensureVisible(find.text('Ana Prueba'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ana Prueba'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Ana P. · 8'), findsWidgets);

      await tester.tap(find.text('By age'));
      await tester.pumpAndSettle();
      expect(headings, findsNothing);
    });
  }

  for (final MapEntry(key: device, value: size) in sizes.entries) {
    testWidgets(
      'a required weight blocks the pick until the helper writes it on $device',
      (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final repository = FakeGroupingRepository(const [
          CategoryParticipant(
            id: 'ana',
            firstName: 'Ana',
            lastName: 'Prueba',
            age: 7,
            heightCm: 130,
            weightKg: 25,
          ),
          CategoryParticipant(
            id: 'bea',
            firstName: 'Bea',
            lastName: 'Prueba',
            age: 7,
            heightCm: 129,
          ),
        ]);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              ...sessionOverrides(FakeAuthApi(signedIn: true)),
              groupingRepositoryProvider.overrideWithValue(repository),
              fakeMatsOverride,
              myEventsProvider.overrideWith(
                (ref) async => [
                  MyEvent(
                    id: 'e1',
                    name: 'Fase 2',
                    date: DateTime(2027, 1, 24),
                    roles: const {EventRole.grouper},
                    permissions: const {
                      EventPermission.groups,
                      EventPermission.teams,
                      EventPermission.measures,
                    },
                    measures: const MeasureRules(
                      weight: MeasureRequirement.required,
                      height: MeasureRequirement.off,
                    ),
                  ),
                ],
              ),
            ],
            child: const BracketyApp(),
          ),
        );
        await tester.pumpAndSettle();
        pushRoute(tester, '/events/e1/categories/c1', extra: '7-8');
        await tester.pumpAndSettle();

        // Height is not asked; Ana has her weight, Bea still lacks it.
        expect(find.textContaining('25 kg'), findsOneWidget);
        expect(find.text('Missing'), findsOneWidget);
        expect(find.textContaining('cm'), findsNothing);

        await tester.ensureVisible(find.text('Bea Prueba'));
        await tester.tap(find.text('Bea Prueba'));
        await tester.pumpAndSettle();
        expect(find.text('Weight and height of Bea Prueba'), findsOneWidget);
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Weight in kg (optional)'),
          '24,5',
        );
        await tester.tap(find.widgetWithText(FilledButton, 'Save'));
        await tester.pumpAndSettle();

        expect(repository.measured, [('bea', 129, 24.5)]);
      },
    );
  }

  for (final MapEntry(key: device, value: size) in sizes.entries) {
    testWidgets('a helper makes a group and sees its mat on $device', (
      tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final repository = FakeGroupingRepository(participants);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            ...sessionOverrides(FakeAuthApi(signedIn: true)),
            groupingRepositoryProvider.overrideWithValue(repository),
            fakeMatsOverride,
            myEventsProvider.overrideWith(
              (ref) async => [
                MyEvent(
                  id: 'e1',
                  name: 'Fase 1',
                  date: DateTime(2027, 3, 10),
                  roles: const {EventRole.grouper},
                  permissions: const {
                    EventPermission.groups,
                    EventPermission.teams,
                    EventPermission.measures,
                  },
                ),
              ],
            ),
          ],
          child: const BracketyApp(),
        ),
      );
      await tester.pumpAndSettle();
      final container = ProviderScope.containerOf(
        tester.element(find.byType(BracketyApp)),
      );
      unawaited(
        container
            .read(routerProvider)
            .push<void>('/events/e1/categories/c1', extra: '7-8'),
      );
      await tester.pumpAndSettle();

      // On a phone the list starts below the group's slots: Zoe is further down.
      final list = find.byType(Scrollable).first;
      Future<void> toTop() async {
        await tester.drag(list, const Offset(0, 2000));
        await tester.pumpAndSettle();
      }

      // Zoe already has a group: among the groups made, not in the list.
      expect(find.text('Zoe Prueba'), findsNothing);
      await showDone(tester);
      expect(find.text('Zoe'), findsOneWidget);
      expect(find.text('Not started'), findsOneWidget);
      final back = find.bySemanticsLabel(RegExp(r'^No group, \d+$'));
      if (back.evaluate().isNotEmpty) {
        await tester.tap(back);
        await tester.pumpAndSettle();
      }
      // By height from the start; the student's title sorts by name.
      expect(
        find.bySemanticsLabel(RegExp(r'^Height, lowest first')),
        findsOneWidget,
      );
      await tester.tap(find.text('Student'));
      await tester.pumpAndSettle();

      for (final name in ['Ana', 'Bea', 'Carla', 'Diego']) {
        // On a phone the group's slots leave room for a few rows: scroll to each one.
        await toTop();
        await tester.scrollUntilVisible(
          find.text('$name Prueba'),
          100,
          scrollable: list,
        );
        await tester.ensureVisible(find.text('$name Prueba'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('$name Prueba'));
        await tester.pump();
      }
      await tester.tap(createButton);
      await tester.pumpAndSettle();

      expect(repository.created.single.members, ['p0', 'p1', 'p2', 'p3']);
      // The new group, big (Raul, 2026-12-10): number, mat and who is in it, with Undo.
      expect(find.text('Group 1 created'), findsOneWidget);
      expect(find.text('Goes to Mat 2'), findsOneWidget);
      for (final name in ['Ana', 'Bea', 'Carla', 'Diego']) {
        expect(
          find.descendant(
            of: find.byType(Dialog),
            matching: find.text('$name Prueba'),
          ),
          findsOneWidget,
        );
      }
      expect(find.text('Undo'), findsOneWidget);
      expect(repository.createdOnMat.single, isNull);
      expect(tester.takeException(), isNull);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));

      await tester.tap(find.text('Create the next group'));
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsNothing);
    });
  }

  for (final MapEntry(key: device, value: size) in sizes.entries) {
    testWidgets(
      'a helper who only watches sees the groups but builds none on $device',
      (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              ...sessionOverrides(FakeAuthApi(signedIn: true)),
              groupingRepositoryProvider.overrideWithValue(
                FakeGroupingRepository([...participants]),
              ),
              fakeMatsOverride,
              myEventsProvider.overrideWith(
                (ref) async => [
                  helperEvent({EventPermission.view}),
                ],
              ),
            ],
            child: const BracketyApp(),
          ),
        );
        await tester.pumpAndSettle();
        pushRoute(tester, '/events/e1/categories/c1', extra: '7-8');
        await tester.pumpAndSettle();

        expect(find.textContaining('You can only look'), findsOneWidget);
        expect(find.text('Ana Prueba'), findsOneWidget);
        expect(find.byType(Checkbox), findsNothing);
        expect(createButton, findsNothing);
        expect(find.byIcon(Icons.undo), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'someone another helper groups meanwhile leaves the draft with a notice',
    (tester) async {
      tester.view.physicalSize = sizes['tablet']!;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final repository = FakeGroupingRepository([...participants]);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            ...sessionOverrides(FakeAuthApi(signedIn: true)),
            groupingRepositoryProvider.overrideWithValue(repository),
            fakeMatsOverride,
            clubEventsOverride,
          ],
          child: const BracketyApp(),
        ),
      );
      await tester.pumpAndSettle();
      final container = ProviderScope.containerOf(
        tester.element(find.byType(BracketyApp)),
      );
      unawaited(
        container
            .read(routerProvider)
            .push<void>('/events/e1/categories/c1', extra: '7-8'),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ana Prueba'));
      await tester.tap(find.text('Bea Prueba'));
      await tester.pump();

      // Another helper puts Ana in group 5; the event's live signal reloads the list.
      repository.list[0] = const CategoryParticipant(
        id: 'p0',
        firstName: 'Ana',
        lastName: 'Prueba',
        age: 7,
        heightCm: 130,
        groupNumber: 5,
        matNumber: 1,
      );
      container.invalidate(
        categoryParticipantsProvider((eventId: 'e1', categoryId: 'c1')),
      );
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Ana Prueba is already in another group: taken out of the new group.',
        ),
        findsOneWidget,
      );
      expect(find.text('Ana P.'), findsNothing);
      expect(find.text('Bea P.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('with 4 picked the ghost box is locked and drops nobody', (
    tester,
  ) async {
    tester.view.physicalSize = sizes['tablet']!;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final repository = FakeGroupingRepository(participants);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...sessionOverrides(FakeAuthApi(signedIn: true)),
          groupingRepositoryProvider.overrideWithValue(repository),
          fakeMatsOverride,
          clubEventsOverride,
        ],
        child: const BracketyApp(),
      ),
    );
    await tester.pumpAndSettle();
    pushRoute(tester, '/events/e1/categories/c1');
    await tester.pumpAndSettle();
    for (final name in ['Ana', 'Bea', 'Carla', 'Diego']) {
      await tester.tap(find.text('$name Prueba'));
      await tester.pump();
    }

    await openOptions(tester);
    final ghostBox = find.widgetWithText(CheckboxListTile, 'Wildcard');
    expect(tester.widget<CheckboxListTile>(ghostBox).onChanged, isNull);
    await tester.tap(ghostBox, warnIfMissed: false);
    await tester.tap(ghostBox, warnIfMissed: false);
    await tester.pump();
    expect(find.text('Diego P.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('with the ghost box, the fourth pick is a ghost', (tester) async {
    tester.view.physicalSize = sizes['tablet']!;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final repository = FakeGroupingRepository(participants);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...sessionOverrides(FakeAuthApi(signedIn: true)),
          groupingRepositoryProvider.overrideWithValue(repository),
          fakeMatsOverride,
          clubEventsOverride,
        ],
        child: const BracketyApp(),
      ),
    );
    await tester.pumpAndSettle();
    pushRoute(tester, '/events/e1/categories/c1');
    await tester.pumpAndSettle();

    await openOptions(tester);
    await tester.tap(find.widgetWithText(CheckboxListTile, 'Wildcard'));
    await tester.pumpAndSettle();
    for (final name in ['Ana', 'Bea', 'Carla', 'Zoe']) {
      await tester.ensureVisible(find.text('$name Prueba'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('$name Prueba'));
      await tester.pump();
    }
    await tester.tap(createButton);
    await tester.pumpAndSettle();

    final DraftGroup group = repository.created.single;
    expect(group.members, ['p0', 'p1', 'p2']);
    expect(group.ghosts, ['grouped']);
  });

  for (final MapEntry(key: device, value: size) in sizes.entries) {
    testWidgets('a wildcard picked first stays a wildcard on $device (F1-2)', (
      tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final repository = FakeGroupingRepository(participants);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            ...sessionOverrides(FakeAuthApi(signedIn: true)),
            groupingRepositoryProvider.overrideWithValue(repository),
            fakeMatsOverride,
            clubEventsOverride,
          ],
          child: const BracketyApp(),
        ),
      );
      await tester.pumpAndSettle();
      pushRoute(tester, '/events/e1/categories/c1');
      await tester.pumpAndSettle();
      Finder addAs(String label) => find.descendant(
        of: find.byType(SegmentedButton<bool>),
        matching: find.text(label),
      );
      // On a phone the group's panel leaves room for a few rows: from the top, scroll to each one.
      final list = find.byType(Scrollable).first;
      Future<void> tapName(String name) async {
        await tester.drag(list, const Offset(0, 2000));
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.text(name).hitTestable(),
          100,
          scrollable: list,
        );
        await tester.tap(find.text(name));
        await tester.pump();
      }

      await openOptions(tester);
      await tester.tap(find.widgetWithText(CheckboxListTile, 'Wildcard'));
      await tester.pumpAndSettle();
      await tester.tap(addAs('Wildcard'));
      await tester.pump();
      await foldOptions(tester);
      await tapName('Eva Prueba');
      await openOptions(tester);
      await tester.tap(addAs('Normal'));
      await tester.pump();
      await foldOptions(tester);
      for (final name in ['Ana', 'Bea', 'Carla']) {
        await tapName('$name Prueba');
      }
      await tester.tap(createButton);
      await tester.pumpAndSettle();

      final DraftGroup group = repository.created.single;
      expect(group.members, ['p0', 'p1', 'p2']);
      expect(group.ghosts, ['p4']);
    });
  }

  // GR-5: a category of 3 to 5 lets the helper pick the size first; it starts at the largest.
  Future<FakeGroupingRepository> pumpRange(
    WidgetTester tester,
    Size size,
  ) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final repository = FakeGroupingRepository(
      participants,
      summaries: const [
        CategorySummary(
          id: 'c1',
          name: '7-8',
          participants: 6,
          grouped: 1,
          minGroupSize: 3,
          maxGroupSize: 5,
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...sessionOverrides(FakeAuthApi(signedIn: true)),
          groupingRepositoryProvider.overrideWithValue(repository),
          fakeMatsOverride,
          clubEventsOverride,
        ],
        child: const BracketyApp(),
      ),
    );
    await tester.pumpAndSettle();
    pushRoute(tester, '/events/e1/categories/c1');
    await tester.pumpAndSettle();
    return repository;
  }

  for (final MapEntry(key: device, value: size) in sizes.entries) {
    testWidgets('a category with a size range picks the size on $device', (
      tester,
    ) async {
      final repository = await pumpRange(tester, size);
      await openOptions(tester);

      // It opens with the usual group of 4, within the category's 3 to 5.
      expect(find.text('Slot 4'), findsOneWidget);
      expect(find.text('Slot 5'), findsNothing);
      expect(
        find.textContaining('4 to go', findRichText: true),
        findsOneWidget,
      );
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await foldOptions(tester);

      final list = find.byType(Scrollable).first;
      for (final name in ['Ana', 'Bea', 'Carla', 'Diego']) {
        await tester.scrollUntilVisible(
          find.text('$name Prueba'),
          100,
          scrollable: list,
        );
        await tester.ensureVisible(find.text('$name Prueba'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('$name Prueba'));
        await tester.pump();
      }
      // Four picked: a group of 3 would drop one, so it stays off until one comes out.
      await openOptions(tester);
      final three = find.descendant(
        of: find.byType(SegmentedButton<int>),
        matching: find.text('3'),
      );
      await tester.tap(three);
      await tester.pump();
      expect(find.text('Diego P.'), findsOneWidget);
      await tester.tap(find.text('Diego P.'));
      await tester.pump();
      await tester.tap(three);
      await tester.pump();

      expect(find.text('Slot 4'), findsNothing);
      expect(
        find.textContaining('Complete', findRichText: true),
        findsOneWidget,
      );
      // On a phone the open tray scrolls down to its button.
      await tester.ensureVisible(createButton);
      await tester.pumpAndSettle();
      await tester.tap(createButton);
      await tester.pumpAndSettle();
      expect(repository.created.single.members, ['p0', 'p1', 'p2']);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('a group of 5 fits a phone with text at 200 %', (tester) async {
    await pumpRange(tester, sizes['phone']!);
    await openOptions(tester);
    await tester.tap(
      find.descendant(
        of: find.byType(SegmentedButton<int>),
        matching: find.text('5'),
      ),
    );
    await tester.pump();
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpAndSettle();

    expect(find.text('Slot 5'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  // The web takes the compact density of a desktop: the sizes were 32 high in the rehearsal.
  testWidgets('the sizes keep a full target with a desktop density', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    await pumpRange(tester, sizes['phone']!);
    await openOptions(tester);

    final four = find.ancestor(
      of: find.text('4'),
      matching: find.byType(SegmentedButton<int>),
    );
    expect(tester.getSize(four).height, greaterThanOrEqualTo(48));
    debugDefaultTargetPlatformOverride = null;
  });

  // The tray shows short names («Ana P.»): a group of 4 or 5 fits one row of a phone.
  testWidgets('a group of 4 on a phone fits one row', (tester) async {
    tester.view.physicalSize = sizes['phone']!;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...sessionOverrides(FakeAuthApi(signedIn: true)),
          groupingRepositoryProvider.overrideWithValue(
            FakeGroupingRepository(participants),
          ),
          fakeMatsOverride,
          clubEventsOverride,
        ],
        child: const BracketyApp(),
      ),
    );
    await tester.pumpAndSettle();
    pushRoute(tester, '/events/e1/categories/c1');
    await tester.pumpAndSettle();

    double top(String text) => tester.getTopLeft(find.text(text)).dy;
    expect(top('Slot 1'), top('Slot 4'));
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    expect(tester.takeException(), isNull);
  });

  testWidgets('the slots fill as the helper picks and a tap empties one', (
    tester,
  ) async {
    tester.view.physicalSize = sizes['tablet']!;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...sessionOverrides(FakeAuthApi(signedIn: true)),
          groupingRepositoryProvider.overrideWithValue(
            FakeGroupingRepository(participants),
          ),
          fakeMatsOverride,
          clubEventsOverride,
        ],
        child: const BracketyApp(),
      ),
    );
    await tester.pumpAndSettle();
    pushRoute(tester, '/events/e1/categories/c1');
    await tester.pumpAndSettle();

    expect(find.textContaining('4 to go', findRichText: true), findsOneWidget);
    expect(find.text('Slot 1'), findsOneWidget);
    for (final name in ['Ana', 'Bea']) {
      await tester.tap(find.text('$name Prueba'));
      await tester.pump();
    }
    expect(find.textContaining('2 to go', findRichText: true), findsOneWidget);
    expect(find.text('Ana P.'), findsOneWidget);
    expect(find.text('Slot 3'), findsOneWidget);

    await tester.tap(find.text('Ana P.'));
    await tester.pump();
    expect(find.text('Ana P.'), findsNothing);
    expect(find.textContaining('3 to go', findRichText: true), findsOneWidget);

    for (final name in ['Ana', 'Carla', 'Diego']) {
      await tester.tap(find.text('$name Prueba'));
      await tester.pump();
    }
    expect(find.textContaining('Complete', findRichText: true), findsOneWidget);
  });

  for (final MapEntry(key: device, value: size) in sizes.entries) {
    testWidgets(
      'the helper can pick any mat in use, not a disabled one, on $device',
      (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final repository = FakeGroupingRepository(participants);
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              ...sessionOverrides(FakeAuthApi(signedIn: true)),
              groupingRepositoryProvider.overrideWithValue(repository),
              fakeMatsOverride,
              clubEventsOverride,
            ],
            child: const BracketyApp(),
          ),
        );
        await tester.pumpAndSettle();
        pushRoute(tester, '/events/e1/categories/c1');
        await tester.pumpAndSettle();

        await openOptions(tester);
        expect(find.text('Automatic'), findsOneWidget);
        expect(find.textContaining('No mat manager'), findsOneWidget);
        expect(find.text('Out of use: takes no groups'), findsOneWidget);
        // Mat 3 is disabled: tapping it picks nothing.
        await tester.tap(find.text('Mat 3').last, warnIfMissed: false);
        await tester.pumpAndSettle();
        expect(tester.widget<MatList>(find.byType(MatList)).matId, isNull);
        Finder mat(int n) => find.descendant(
          of: find.byType(MatList),
          matching: find.text('Mat $n'),
        );
        // Mat 2 has no mat manager yet but takes groups (Raul, 2026-11-22).
        await tester.tap(mat(2));
        await tester.pumpAndSettle();
        expect(tester.widget<MatList>(find.byType(MatList)).matId, 'm2');
        await tester.tap(mat(1));
        await tester.pumpAndSettle();
        await foldOptions(tester);

        for (final name in ['Ana', 'Bea', 'Carla', 'Diego']) {
          await tester.scrollUntilVisible(
            find.text('$name Prueba'),
            100,
            scrollable: find.byType(Scrollable).first,
          );
          await tester.ensureVisible(find.text('$name Prueba'));
          await tester.pumpAndSettle();
          await tester.tap(find.text('$name Prueba'));
          await tester.pump();
        }
        await tester.tap(createButton);
        await tester.pumpAndSettle();

        expect(repository.createdOnMat.single, 'm1');
        await tester.tap(find.text('Create the next group'));
        await tester.pumpAndSettle();
        // Back to automatic for the next group.
        await openOptions(tester);
        expect(tester.widget<MatList>(find.byType(MatList)).matId, isNull);
        expect(tester.takeException(), isNull);
      },
    );
  }

  Future<FakeGroupingRepository> openBuilder(
    WidgetTester tester,
    List<CategoryParticipant> list,
  ) async {
    tester.view.physicalSize = sizes['tablet']!;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final repository = FakeGroupingRepository(list);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...sessionOverrides(FakeAuthApi(signedIn: true)),
          groupingRepositoryProvider.overrideWithValue(repository),
          fakeMatsOverride,
          clubEventsOverride,
        ],
        child: const BracketyApp(),
      ),
    );
    await tester.pumpAndSettle();
    pushRoute(tester, '/events/e1/categories/c1');
    await tester.pumpAndSettle();
    return repository;
  }

  // Rehearsal of the Trofeo: from «Crear grupos» in the panel, the way back said «Mis eventos».
  for (final (who, events, back) in [
    ('the club', [clubEvent()], 'Back to Club panel'),
    (
      'a helper',
      [
        helperEvent({EventPermission.groups}),
      ],
      'Back to My events',
    ),
  ]) {
    testWidgets('$who goes back from the categories to where it came from', (
      tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            ...sessionOverrides(FakeAuthApi(signedIn: true)),
            groupingRepositoryProvider.overrideWithValue(
              FakeGroupingRepository(participants),
            ),
            fakeMatsOverride,
            myEventsProvider.overrideWith((ref) async => events),
          ],
          child: const BracketyApp(),
        ),
      );
      await tester.pumpAndSettle();
      pushRoute(tester, '/events/e1/categories');
      await tester.pumpAndSettle();

      expect(find.byTooltip(back), findsOneWidget);
    });
  }

  // Rehearsal of the Trofeo: two «Alba M.» could not be told apart in the slots.
  testWidgets('two with the same short name show their full names', (
    tester,
  ) async {
    await openBuilder(tester, const [
      CategoryParticipant(
        id: 'a1',
        firstName: 'Alba',
        lastName: 'Martín Díaz',
        age: 5,
      ),
      CategoryParticipant(
        id: 'a2',
        firstName: 'Alba',
        lastName: 'Martín Gómez',
        age: 5,
      ),
      CategoryParticipant(id: 'b', firstName: 'Bea', lastName: 'Ruiz', age: 5),
    ]);

    for (final name in ['Alba Martín Díaz', 'Alba Martín Gómez', 'Bea Ruiz']) {
      await tester.tap(find.text(name).first);
      await tester.pump();
    }

    expect(find.text('Alba Martín Díaz'), findsNWidgets(2));
    expect(find.text('Alba Martín Gómez'), findsNWidgets(2));
    expect(find.text('Bea R.'), findsOneWidget);
  });

  testWidgets('a group just made can be undone from its notice', (
    tester,
  ) async {
    final repository = await openBuilder(tester, participants);
    for (final name in ['Ana', 'Bea', 'Carla', 'Diego']) {
      await tester.tap(find.text('$name Prueba'));
      await tester.pump();
    }
    await tester.tap(createButton);
    await tester.pumpAndSettle();

    // The notice's button, not the folded group's.
    await tester.tap(find.widgetWithText(TextButton, 'Undo').first);
    await tester.pumpAndSettle();
    expect(find.textContaining('go back to the list'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Undo group'));
    await tester.pumpAndSettle();

    expect(repository.undoneGroups, ['g1']);
    expect(find.text('Group 1 undone'), findsOneWidget);
  });

  testWidgets('with everyone in a group the list says so and the panel goes', (
    tester,
  ) async {
    await openBuilder(tester, [participants.last]);

    expect(find.text('Everyone has a group'), findsOneWidget);
    expect(createButton, findsNothing);
    await showDone(tester);
    expect(find.text('Mat 2'), findsOneWidget);
    expect(find.text('Zoe'), findsOneWidget);
  });

  testWidgets('an event without wildcards never offers them', (tester) async {
    tester.view.physicalSize = sizes['tablet']!;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...sessionOverrides(FakeAuthApi(signedIn: true)),
          groupingRepositoryProvider.overrideWithValue(
            FakeGroupingRepository(participants),
          ),
          fakeMatsOverride,
          myEventsProvider.overrideWith(
            (ref) async => [
              MyEvent(
                id: 'e1',
                name: 'Fase 1',
                date: DateTime(2027, 3, 10),
                roles: const {EventRole.grouper},
                permissions: const {EventPermission.groups},
                wildcards: false,
              ),
            ],
          ),
        ],
        child: const BracketyApp(),
      ),
    );
    await tester.pumpAndSettle();
    pushRoute(tester, '/events/e1/categories/c1');
    await tester.pumpAndSettle();
    await openOptions(tester);

    expect(find.text('Automatic'), findsOneWidget);
    expect(find.text('Wildcard'), findsNothing);
  });

  testWidgets('as a wildcard, someone with a group can be picked again', (
    tester,
  ) async {
    await openBuilder(tester, participants);

    expect(find.text('Zoe Prueba'), findsNothing);
    await openOptions(tester);
    await tester.tap(find.widgetWithText(CheckboxListTile, 'Wildcard'));
    await tester.pumpAndSettle();

    expect(find.text('Zoe Prueba'), findsOneWidget);
    expect(find.text('Group 3'), findsOneWidget);
  });

  // Rehearsal of the Trofeo: the folded group read «Alba, Alba, Julia».
  testWidgets('a made group names twice a first name in full', (tester) async {
    CategoryParticipant member(String id, String first, String last) =>
        CategoryParticipant(
          id: id,
          firstName: first,
          lastName: last,
          age: 5,
          groupNumber: 1,
          matNumber: 1,
          groupId: 'g1',
        );
    await openBuilder(tester, [
      member('a1', 'Alba', 'Martín Díaz'),
      member('a2', 'Alba', 'Martín Gómez'),
      member('j', 'Julia', 'Pérez'),
    ]);
    await showDone(tester);

    expect(
      find.text('Alba Martín Díaz, Alba Martín Gómez, Julia'),
      findsOneWidget,
    );
  });

  testWidgets('a group can be undone until one of its matches starts', (
    tester,
  ) async {
    const open = CategoryParticipant(
      id: 'open',
      firstName: 'Iker',
      lastName: 'Prueba',
      age: 7,
      groupNumber: 4,
      matNumber: 1,
      groupId: 'g4',
    );
    const started = CategoryParticipant(
      id: 'started',
      firstName: 'Lola',
      lastName: 'Prueba',
      age: 7,
      groupNumber: 5,
      matNumber: 1,
      groupId: 'g5',
      groupStarted: true,
    );
    final repository = await openBuilder(tester, [open, started]);
    await showDone(tester);

    expect(find.bySemanticsLabel('Undo Group 5'), findsNothing);
    await tester.tap(find.bySemanticsLabel('Undo Group 4'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Undo group'));
    await tester.pumpAndSettle();
    expect(repository.undoneGroups, ['g4']);
  });

  testWidgets('a group whose match started meanwhile says who can undo it', (
    tester,
  ) async {
    const open = CategoryParticipant(
      id: 'open',
      firstName: 'Iker',
      lastName: 'Prueba',
      age: 7,
      groupNumber: 4,
      matNumber: 1,
      groupId: 'g4',
    );
    final repository = await openBuilder(tester, [open])
      ..undoRefusal = 409;
    await showDone(tester);

    await tester.tap(find.bySemanticsLabel('Undo Group 4'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Undo group'));
    await tester.pumpAndSettle();

    expect(repository.undoneGroups, isEmpty);
    expect(find.textContaining('only the administrator'), findsOneWidget);
  });
}
