import 'package:brackety/core/settings_style.dart';
import 'package:brackety/features/club/ui/podium_fields.dart';
import 'package:brackety/features/club/ui/prizes_by_category.dart';
import 'package:brackety/features/club/ui/test_format_section.dart';
import 'package:brackety/features/events/data/event_category.dart';
import 'package:brackety/features/events/data/event_test.dart';
import 'package:brackety/features/events/data/my_event.dart';
import 'package:brackety/features/events/data/podium_rules.dart';
import 'package:brackety/features/staff/ui/permission_picker.dart';
import 'package:brackety/l10n/gen/app_localizations.dart';
import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// The pieces the redesign of Ajustes added, on their own: ties, medals, prizes by category,
/// labelled fields, pill steppers, kinds of helper and a variant carried to another category.
void main() {
  const sizes = {
    'phone': Size(360, 800),
    'tablet': Size(800, 1280),
    'desktop': Size(1440, 900),
  };

  Future<void> show(WidgetTester tester, Size size, Widget body) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: lightTheme(),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...coreLocalizationsDelegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: SingleChildScrollView(child: body)),
      ),
    );
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  PodiumRules rules = PodiumRules.standard;

  Widget editor(Widget Function(PodiumRules, ValueChanged<PodiumRules>) of) =>
      StatefulBuilder(
        builder: (context, setState) =>
            of(rules, (next) => setState(() => rules = next)),
      );

  Widget ties() => editor((v, set) => TieFields(value: v, onChanged: set));
  Widget medals() => editor((v, set) => MedalFields(value: v, onChanged: set));

  group('ties', () {
    setUp(() => rules = PodiumRules.standard);

    for (final MapEntry(key: device, value: size) in sizes.entries) {
      testWidgets('criteria go up, down and away on $device', (tester) async {
        await show(tester, size, ties());

        expect(rules.criteria, [
          TieCriterion.points,
          TieCriterion.fewerWarnings,
        ]);
        await tap(tester, find.byTooltip('Move “More points scored” down'));
        expect(rules.criteria, [
          TieCriterion.fewerWarnings,
          TieCriterion.points,
        ]);
        await tap(tester, find.byTooltip('Move up: More points scored'));
        expect(rules.criteria.first, TieCriterion.points);
        await tap(tester, find.byTooltip('Remove: Fewer warnings'));
        expect(rules.criteria, [TieCriterion.points]);
        await tap(tester, find.text('Add criterion'));
        await tap(tester, find.text('Who won the match between them'));
        expect(rules.criteria, [TieCriterion.points, TieCriterion.headToHead]);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('without criteria, what is left of a tie decides it', (
      tester,
    ) async {
      await show(tester, sizes['phone']!, ties());

      await tap(tester, find.byTooltip('Remove: More points scored'));
      await tap(tester, find.byTooltip('Remove: Fewer warnings'));
      expect(rules.tie, TieRule.club);

      await tap(tester, find.text('Tiebreak match'));
      expect(rules.tie, TieRule.match);

      // A first criterion keeps that as what comes after it.
      await tap(tester, find.text('Add criterion'));
      await tap(tester, find.text('More points scored'));
      expect((rules.tie, rules.fallback), (TieRule.criteria, TieRule.match));
    });

    testWidgets('sharing the place hides the criteria', (tester) async {
      await show(tester, sizes['phone']!, ties());

      await tap(tester, find.text('They share the place'));
      expect(rules.tie, TieRule.share);
      expect(find.text('Add criterion'), findsNothing);
      await tap(tester, find.text('Break it with criteria'));
      expect(rules.tie, TieRule.criteria);
    });
  });

  group('medals', () {
    setUp(() => rules = PodiumRules.standard);

    testWidgets('the usual ways are one tap; «Other» shows the steppers', (
      tester,
    ) async {
      await show(tester, sizes['phone']!, medals());
      expect(find.byTooltip('One more: Thirds'), findsNothing);

      await tap(tester, find.text('1 · 1 · 1'));
      expect((rules.firsts, rules.seconds, rules.thirds), (1, 1, 1));
      await tap(tester, find.text('Other'));
      await tap(tester, find.byTooltip('One more: Thirds'));
      await tap(tester, find.byTooltip('One more: Thirds'));
      expect(rules.thirds, 3);
      // At least one winner.
      expect(
        tester
            .widget<IconButton>(
              find.ancestor(
                of: find.byTooltip('One less: Firsts'),
                matching: find.byType(IconButton),
              ),
            )
            .onPressed,
        isNull,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('medals of their own open on «Other»', (tester) async {
      rules = PodiumRules.standard.copyWith(firsts: 2);
      await show(tester, sizes['phone']!, medals());

      expect(find.byTooltip('One more: Firsts'), findsOneWidget);
    });
  });

  testWidgets('prizes by category: one row an age band, saying which', (
    tester,
  ) async {
    EventCategory category(String name, int min, PodiumRules? podium) =>
        EventCategory(name: name, minAge: min, maxAge: min + 2, podium: podium);
    await show(
      tester,
      sizes['phone']!,
      PrizesByCategory(
        eventId: 'e1',
        categories: [
          category('4-6', 4, null),
          category('8-10', 8, PodiumRules.standard),
        ],
      ),
    );

    expect(find.byType(ListTile), findsNWidgets(2));
    expect(find.text('As the event'), findsOneWidget);
    expect(find.text('Its own'), findsOneWidget);
  });

  testWidgets('a labelled field is read with its name', (tester) async {
    final semantics = tester.ensureSemantics();
    await show(
      tester,
      sizes['phone']!,
      const LabeledField(label: 'Name', child: TextField()),
    );

    expect(find.bySemanticsLabel('Name'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('a pill stepper stops at its ends', (tester) async {
    var value = 2;
    await show(
      tester,
      sizes['phone']!,
      StatefulBuilder(
        builder: (context, setState) => PillStepper(
          label: 'People',
          value: value,
          text: '$value',
          min: 2,
          max: 3,
          lessTooltip: 'less',
          moreTooltip: 'more',
          onChanged: (v) => setState(() => value = v),
        ),
      ),
    );

    await tap(tester, find.byTooltip('less'));
    expect(value, 2);
    await tap(tester, find.byTooltip('more'));
    await tap(tester, find.byTooltip('more'));
    expect(value, 3);
  });

  testWidgets('a test alone or in teams, with its people only for teams', (
    tester,
  ) async {
    var format = const TestFormat();
    await show(
      tester,
      sizes['phone']!,
      StatefulBuilder(
        builder: (context, setState) => TestFormatSection(
          format: format,
          onChanged: (f) => setState(() => format = f),
        ),
      ),
    );
    expect(find.text('Only with “Teams”.'), findsOneWidget);
    await tap(tester, find.byTooltip('People per team: one more'));
    expect(format.teamSize, isNull);

    await tap(tester, find.byType(Radio<bool>).last);
    expect(format.teamSize, 3);
    await tap(tester, find.byTooltip('People per team: one more'));
    expect(format.teamSize, 4);
    await tap(tester, find.byType(Radio<bool>).first);
    expect(format.teamSize, isNull);
  });

  test('the kinds of helper, in the design\'s order, each one itself', () {
    expect(PermissionPreset.values.map((p) => p.name), [
      'admin',
      'control',
      'mat',
      'groups',
      'entries',
      'podiums',
      'view',
      'custom',
    ]);
    for (final kind in PermissionPreset.values) {
      if (kind == PermissionPreset.custom) continue;
      expect(PermissionPreset.of({...kind.permissions}), kind);
    }
    expect(PermissionPreset.of({}), isNull);
    expect(
      PermissionPreset.of({EventPermission.view, EventPermission.ownMat}),
      PermissionPreset.custom,
    );
  });

  test('a variant carried to another category keeps all it changes', () {
    final play = const TestPlay(
      category: 'a',
      teamSize: 3,
      matchLength: Duration(seconds: 90),
      pointsLimit: 5,
      actions: [],
    );

    final other = play.forCategory('b');

    expect(other.category, 'b');
    expect(
      (other.teamSize, other.matchLength, other.pointsLimit, other.actions),
      (play.teamSize, play.matchLength, play.pointsLimit, play.actions),
    );
  });
}
