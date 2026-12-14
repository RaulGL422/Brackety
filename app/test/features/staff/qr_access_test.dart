import 'package:brackety/features/events/data/my_event.dart';
import 'package:brackety/features/staff/data/staff_repository.dart';
import 'package:brackety/features/staff/data/temporary_access.dart';
import 'package:brackety/features/staff/ui/qr_access.dart';
import 'package:brackety/features/staff/ui/qr_access_section.dart';
import 'package:brackety/l10n/gen/app_localizations.dart';
import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qr_flutter/qr_flutter.dart';

/// QR accesses without a server: [signedIn] is what the list answers after the code is created.
class _FakeAccesses extends Fake implements TemporaryAccessRepository {
  final created = <(String, StaffRole, int?)>[];
  Set<EventPermission>? permissions;
  var signedIn = false;

  TemporaryAccess _access(String name, {String? link, String? password}) =>
      TemporaryAccess(
        id: 'a1',
        accountId: 'acc1',
        name: name,
        role: StaffRole.matManager,
        mat: 2,
        waiting: !signedIn,
        ended: false,
        signedInAt: signedIn ? DateTime.utc(2027, 5, 8, 9, 30) : null,
        link: link,
        signIn: 'qr-k3f9a2',
        password: password,
      );

  @override
  Future<TemporaryAccess> create(
    String eventId, {
    required String name,
    StaffRole? role,
    int? mat,
    Set<EventPermission>? permissions,
  }) async {
    created.add((name, role ?? StaffRole.grouper, mat));
    this.permissions = permissions;
    return _access(
      name,
      link: 'https://brackety.example/qr?code=abc',
      password: 'mn4pq7rs',
    );
  }

  @override
  Future<List<TemporaryAccess>> list(String eventId) async =>
      created.isEmpty ? [] : [_access(created.last.$1)];
}

void main() {
  const sizes = {
    'phone': Size(360, 800),
    'tablet': Size(800, 1280),
    'desktop': Size(1440, 900),
  };

  Future<_FakeAccesses> open(
    WidgetTester tester,
    Size size,
    Widget child,
  ) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final accesses = _FakeAccesses();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          temporaryAccessRepositoryProvider.overrideWithValue(accesses),
        ],
        child: MaterialApp(
          builder: (_, child) => ToastHost(child: child!),
          theme: lightTheme(),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...coreLocalizationsDelegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: child),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return accesses;
  }

  for (final MapEntry(key: device, value: size) in sizes.entries) {
    testWidgets(
      'the club shows the QR with sign-in and password and hears when they are in on $device',
      (tester) async {
        final accesses = await open(
          tester,
          size,
          const _CreateQr(role: StaffRole.matManager, mat: 2),
        );

        await tester.tap(find.byIcon(Icons.qr_code_2));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextFormField), ' Juan Pérez ');
        await tester.tap(find.text('Create QR'));
        // The waiting spinner never settles: pump the dialog in.
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));

        expect(accesses.created.single, (
          'Juan Pérez',
          StaffRole.matManager,
          2,
        ));
        expect(find.byType(QrImageView), findsOneWidget);
        expect(find.text('Waiting for them to sign in…'), findsOneWidget);
        expect(find.text('qr-k3f9a2'), findsOneWidget);
        expect(find.text('mn4pq7rs'), findsOneWidget);
        expect(tester.takeException(), isNull);

        // Scanned: the next check confirms it; the password stays to write it down.
        accesses.signedIn = true;
        await tester.pump(const Duration(seconds: 3));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        expect(find.text('Juan Pérez is in.'), findsOneWidget);
        expect(find.text('mn4pq7rs'), findsOneWidget);
        await tester.tap(find.text('Close'));
        await tester.pumpAndSettle();
        expect(find.byType(QrImageView), findsNothing);
      },
    );
  }

  testWidgets('a name is needed before the QR', (tester) async {
    final accesses = await open(
      tester,
      sizes['phone']!,
      const _CreateQr(role: StaffRole.matManager, mat: 1),
    );
    await tester.tap(find.byIcon(Icons.qr_code_2));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create QR'));
    await tester.pumpAndSettle();

    expect(find.text('Required.'), findsOneWidget);
    expect(accesses.created, isEmpty);
  });

  testWidgets('a helper\'s QR only for the podiums', (tester) async {
    final accesses = await open(
      tester,
      sizes['phone']!,
      const _CreateQr(role: StaffRole.grouper),
    );
    await tester.tap(find.byIcon(Icons.qr_code_2));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'Mesa');
    await tester.ensureVisible(find.text('Choose what they will do'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Choose what they will do'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Medal presenter').last);
    await tester.pumpAndSettle();
    expect(find.text('· See the podiums of finished groups'), findsOneWidget);
    await tester.tap(find.text('Create QR'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(accesses.permissions, {
      EventPermission.podiums,
      EventPermission.view,
    });
    expect(tester.takeException(), isNull);
  });

  for (final MapEntry(key: device, value: size) in sizes.entries) {
    testWidgets('the helper\'s QR dialog with its permissions on $device', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final accesses = await open(
        tester,
        size,
        MediaQuery(
          data: MediaQueryData(
            size: size,
            textScaler: const TextScaler.linear(2),
          ),
          child: const _CreateQr(role: StaffRole.grouper),
        ),
      );
      await tester.tap(find.byIcon(Icons.qr_code_2));
      await tester.pumpAndSettle();
      // Nothing is chosen for them (Raul, 2026-12-14): no QR until a kind is picked.
      expect(find.byType(CheckboxListTile), findsNothing);
      final create = find.ancestor(
        of: find.text('Create QR'),
        matching: find.bySubtype<ButtonStyleButton>(),
      );
      expect(tester.widget<ButtonStyleButton>(create).onPressed, isNull);

      await tester.ensureVisible(find.text('Choose what they will do'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Choose what they will do'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Custom').last);
      await tester.pumpAndSettle();
      expect(
        find.byType(CheckboxListTile),
        findsNWidgets(EventPermission.values.length),
      );
      expect(tester.takeException(), isNull);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));

      // The reviews bring seeing with them.
      final reviews = find.text(
        'Resolve matches in review and import a device\'s actions (CSV)',
      );
      await tester.ensureVisible(reviews);
      await tester.tap(reviews);
      await tester.pump();
      await tester.enterText(find.byType(TextFormField), 'Luis');
      await tester.tap(create);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(accesses.created, hasLength(1));
      expect(accesses.permissions, {
        EventPermission.reviews,
        EventPermission.view,
      });
      handle.dispose();
    });
  }

  testWidgets('a mat manager\'s QR keeps their mat', (tester) async {
    final accesses = await open(
      tester,
      sizes['phone']!,
      const _CreateQr(role: StaffRole.matManager, mat: 1),
    );
    await tester.tap(find.byIcon(Icons.qr_code_2));
    await tester.pumpAndSettle();
    expect(find.byType(CheckboxListTile), findsNothing);
    await tester.enterText(find.byType(TextFormField), 'Ana');
    await tester.tap(find.text('Create QR'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(accesses.permissions, isNull);
  });

  testWidgets('the section warns of mats without mat manager and no helper', (
    tester,
  ) async {
    await open(
      tester,
      sizes['phone']!,
      const SingleChildScrollView(
        child: QrAccessSection(
          eventId: 'e1',
          managersByMat: [null, 'r2', null],
          hasGrouper: false,
        ),
      ),
    );

    expect(
      find.text(
        'Mats without a mat manager: 1, 3. Use the QR next to each mat.',
      ),
      findsOneWidget,
    );
    expect(find.text('Nobody but the club can create groups.'), findsOneWidget);
    expect(find.text('Helper by QR'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('a full link stays as the server gave it', () {
    expect(
      qrLink('https://b.example/qr?code=x'),
      'https://b.example/qr?code=x',
    );
    expect(qrLink('/qr?code=x'), endsWith('/qr?code=x'));
  });
}

/// What opens a QR access in the app: the mat's lead dialog and the staff settings.
class _CreateQr extends ConsumerWidget {
  const _CreateQr({required this.role, this.mat});

  final StaffRole role;
  final int? mat;

  @override
  Widget build(BuildContext context, WidgetRef ref) => IconButton(
    icon: const Icon(Icons.qr_code_2),
    onPressed: () => createQrAccess(context, ref, 'e1', role, mat),
  );
}
