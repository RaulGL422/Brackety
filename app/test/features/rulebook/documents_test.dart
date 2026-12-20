import 'package:brackety/features/rulebook/document_page.dart';
import 'package:brackety/features/rulebook/documents.dart';
import 'package:brackety/features/rulebook/documents_ui.dart';
import 'package:brackety/features/rulebook/rulebook.dart';
import 'package:brackety/features/staff/ui/permission_picker.dart';
import 'package:brackety/l10n/gen/app_localizations.dart';
import 'package:brackety_core/brackety_core.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _Repository extends Fake implements DocumentsRepository {
  Set<PermissionPreset>? audience;
  String? name;

  @override
  Future<List<EventDocument>> list(String eventId) async => [
    (
      id: 'd1',
      name: 'Horarios',
      description: 'Del día',
      audience: <PermissionPreset>{},
      fileName: 'horarios.pdf',
      sizeBytes: 9,
    ),
  ];

  @override
  Future<void> edit(
    String eventId,
    String id, {
    required String name,
    required String description,
    required Set<PermissionPreset> audience,
  }) async {
    this.name = name;
    this.audience = audience;
  }
}

/// Ajustes › Reglamento y documentos (docs/producto/ajustes-rediseno.md, sesión 3).
void main() {
  const sizes = {
    'phone': Size(360, 800),
    'tablet': Size(800, 1280),
    'desktop': Size(1440, 900),
  };

  for (final MapEntry(key: device, value: size) in sizes.entries) {
    testWidgets('the club changes who sees a document on $device', (
      tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final repository = _Repository();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            documentsRepositoryProvider.overrideWithValue(repository),
            documentsProvider.overrideWith(
              (ref, eventId) => repository.list(eventId),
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
            home: const Scaffold(body: DocumentsSection(eventId: 'e1')),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Del día'), findsOneWidget);
      expect(find.text('Seen by: All the staff'), findsOneWidget);

      await tester.tap(find.text('Edit'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.widgetWithText(CheckboxListTile, 'Mat manager'),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(CheckboxListTile, 'Mat manager'));
      await tester.ensureVisible(find.text('Save document'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save document'));
      await tester.pumpAndSettle();

      expect(repository.name, 'Horarios');
      expect(repository.audience, {PermissionPreset.mat});
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('a document is shared with any of the seven kinds', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: lightTheme(),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...coreLocalizationsDelegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: const DocumentPage(eventId: 'e1'),
        ),
      ),
    );

    for (final kind in [
      'All the staff',
      'Event administrator',
      'Control desk',
      'Mat manager',
      'Group maker',
      'Entries and weigh-in',
      'Medal presenter',
      'Only watch',
    ]) {
      expect(find.widgetWithText(CheckboxListTile, kind), findsOneWidget);
    }
    expect(tester.takeException(), isNull);
  });

  test('the kinds travel by the names the server knows', () async {
    final dio = Dio();
    final sent = <Object?>[];
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (request, handler) {
          sent.add(request.data);
          handler.resolve(
            Response(
              requestOptions: request,
              data: request.method == 'GET'
                  ? <dynamic>[
                      <String, dynamic>{
                        'id': 'd1',
                        'name': 'Mapa',
                        'description': '',
                        'audience': ['VIEWER', 'CONTROL_DESK', 'NEW_KIND'],
                        'fileName': 'mapa.pdf',
                        'sizeBytes': 1,
                      },
                    ]
                  : null,
            ),
          );
        },
      ),
    );
    final repository = DocumentsRepository(dio);

    final [document] = await repository.list('e1');
    await repository.edit(
      'e1',
      'd1',
      name: 'Mapa',
      description: '',
      audience: PermissionPreset.values
          .where((p) => p != PermissionPreset.custom)
          .toSet(),
    );

    // In «Personal»'s order; a kind this app does not know is left out.
    expect(document.audience.toList(), [
      PermissionPreset.control,
      PermissionPreset.view,
    ]);
    expect((sent.last! as Map)['audience'], documentKinds.values.toList());
  });

  testWidgets('the staff sees the rulebooks and the documents in one sheet', (
    tester,
  ) async {
    final repository = _Repository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          documentsProvider.overrideWith(
            (ref, eventId) => repository.list(eventId),
          ),
          rulebookPdfProvider.overrideWith((ref, eventId) async => [1]),
          testRulebooksProvider.overrideWith(
            (ref, eventId) async => [
              (
                testId: 't1',
                testName: 'Suelo',
                fileName: 'suelo.pdf',
                sizeBytes: 9,
              ),
              (
                testId: 't2',
                testName: 'Lucha',
                fileName: 'lucha.pdf',
                sizeBytes: 9,
              ),
            ],
          ),
        ],
        child: MaterialApp(
          theme: lightTheme(),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...coreLocalizationsDelegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Consumer(
            builder: (context, ref, _) {
              // The screen that offers the sheet has the documents loaded.
              ref.watch(documentsProvider('e1'));
              return TextButton(
                onPressed: () => openStaffDocuments(
                  context,
                  ref,
                  'e1',
                  currentTest: 'Lucha',
                ),
                child: const Text('open'),
              );
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('Rulebooks'), findsOneWidget);
    expect(find.text('Documents of interest'), findsOneWidget);
    expect(find.text('Now on your mat · lucha.pdf'), findsOneWidget);
    expect(find.text('Horarios'), findsOneWidget);
    final lucha = tester.getTopLeft(find.text('Lucha')).dy;
    expect(lucha, lessThan(tester.getTopLeft(find.text('Suelo')).dy));
  });
}
