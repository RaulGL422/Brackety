import 'package:brackety/features/events/data/staff_member.dart';
import 'package:brackety/features/setup/data/setup_draft.dart';
import 'package:brackety/features/setup/ui/steps_mats.dart';
import 'package:brackety/l10n/gen/app_localizations.dart';
import 'package:brackety/l10n/gen/app_localizations_en.dart';
import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// As in the yoseikan-f1 scenario: each mat with its arbitroN.
const _team = [
  StaffMember(id: 'a1', username: 'arbitro1'),
  StaffMember(id: 'a2', username: 'arbitro2'),
  StaffMember(id: 'a3', username: 'arbitro3'),
];
const _before = PreviousMats(['a1', 'a2', 'a3'], _team);

SetupDraft _phase() => SetupDraft(mode: SetupMode.phase, fromEventId: 'e1');

void main() {
  final l10n = AppLocalizationsEn();

  group('each mat\'s manager', () {
    test('as in the phase before, among those who come', () {
      const gone = PreviousMats(['a1', 'qr', 'a3'], _team);
      expect(gone.of(_phase()), ['a1', null, 'a3']);
    });

    test('a new mat has none and a removed one goes', () {
      expect(_before.of(_phase()..mats = 4), ['a1', 'a2', 'a3', null]);
      expect(_before.of(_phase()..mats = 2), ['a1', 'a2']);
    });

    test('the club\'s pick, nobody on two mats', () {
      final d = _phase()..matManagers = ['a2', 'a2', null];
      expect(_before.of(d), ['a2', null, null]);
    });

    test('without the team nobody comes to lead them', () {
      final d = _phase()..carry = {'staff': false};
      expect(_before.of(d), [null, null, null]);
    });

    test('travels in the draft and in the request', () {
      final d = _phase()..matManagers = ['a3', null, 'a1'];
      expect(SetupDraft.fromJson(d.toJson()).matManagers, ['a3', null, 'a1']);
      expect(d.toPrepareRequest(null, const [], _before.of(d))['matManagers'], [
        'a3',
        null,
        'a1',
      ]);
    });
  });

  Future<SetupDraft> pump(WidgetTester tester, Size size, SetupDraft d) async {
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
        home: Scaffold(
          body: StatefulBuilder(
            builder: (_, setState) => SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: MatsStep(
                draft: d,
                previous: _before,
                changed: () => setState(() {}),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return d;
  }

  const sizes = {
    'phone': Size(360, 800),
    'tablet': Size(800, 1280),
    'desktop': Size(1440, 900),
  };
  for (final MapEntry(key: device, value: size) in sizes.entries) {
    testWidgets('the club picks who leads each mat on $device', (tester) async {
      final d = await pump(tester, size, _phase());
      expect(find.text(l10n.matTitle(3)), findsOneWidget);
      expect(find.text(l10n.setupMatAsBefore), findsNWidgets(3));
      expect(tester.takeException(), isNull);

      // Someone already on a mat shows where and cannot be picked twice.
      await tester.tap(find.text('arbitro1'));
      await tester.pumpAndSettle();
      expect(find.text(l10n.setupMatTaken('arbitro2', 2)), findsOneWidget);
      await tester.tap(find.text(l10n.matManagerNone).last);
      await tester.pumpAndSettle();

      expect(d.matManagers, [null, 'a2', 'a3']);
      expect(find.text(l10n.setupMatChanged), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('without the team there is nobody to pick on $device', (
      tester,
    ) async {
      await pump(tester, size, _phase()..carry = {'staff': false});
      expect(find.text(l10n.setupMatsNoStaff), findsOneWidget);
      expect(find.text(l10n.matManagerNone), findsNWidgets(3));
      expect(tester.takeException(), isNull);
    });
  }
}
