import 'package:brackety/core/download/file_download.dart';
import 'package:brackety/features/rulebook/documents.dart';
import 'package:brackety/features/rulebook/documents_ui.dart';
import 'package:brackety/features/rulebook/rulebook.dart';
import 'package:brackety/features/rulebook/rulebook_ui.dart';
import 'package:brackety/features/rulebook/rulebook_viewer.dart';
import 'package:brackety/l10n/gen/app_localizations.dart';
import 'package:brackety_core/brackety_core.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeRulebooks extends RulebookRepository {
  _FakeRulebooks() : super(Dio());

  String? name;
  List<int>? bytes;

  /// Thrown by [upload] instead of keeping the file.
  Object? uploadError;

  /// [pdf] calls that fail, as with no network.
  int pdfFailures = 0;

  @override
  Future<RulebookFile?> info(String eventId) async => switch (name) {
    final name? => (fileName: name, sizeBytes: bytes?.length ?? 0),
    null => null,
  };

  List<TestRulebook> testRulebooks = const [];

  @override
  Future<List<TestRulebook>> tests(String eventId) async => testRulebooks;

  @override
  Future<List<int>?> pdf(String eventId, [String? testId]) async {
    if (pdfFailures > 0) {
      pdfFailures--;
      throw StateError('no network');
    }
    return bytes;
  }

  @override
  Future<void> upload(
    String eventId,
    String name,
    List<int> bytes, [
    String? testId,
  ]) async {
    if (uploadError case final e?) throw e;
    this.name = name;
    this.bytes = bytes;
  }

  @override
  Future<void> delete(String eventId, [String? testId]) async {
    name = null;
    bytes = null;
  }
}

void main() {
  late _FakeRulebooks rulebooks;
  late List<List<int>> saved;
  late PickFiles pick;

  Widget app(Widget child) => ProviderScope(
    overrides: [
      rulebookRepositoryProvider.overrideWithValue(rulebooks),
      documentsProvider.overrideWith((ref, eventId) async => []),
      pickFilesProvider.overrideWithValue(pick),
      saveFileProvider.overrideWithValue((name, bytes, mimeType) async {
        saved.add(bytes);
      }),
      pdfViewProvider.overrideWithValue(
        (pdf, controller, params) => Text('PDF of ${pdf.length} bytes'),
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
      home: Scaffold(body: child),
    ),
  );

  setUp(() {
    rulebooks = _FakeRulebooks();
    saved = [];
    pick = ({required accept, required multiple}) async => [
      const PickedFile(name: 'Reglamento F1.pdf', bytes: [37, 80, 68, 70]),
    ];
  });

  // Raul, 2026-11-23: choosing the PDF did nothing, without a word.
  testWidgets('a picker that cannot open says so', (tester) async {
    pick = ({required accept, required multiple}) =>
        throw UnsupportedError('no picker');
    await tester.pumpWidget(app(const RulebookSection(eventId: 'e1')));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Upload PDF'));
    await tester.pumpAndSettle();
    expect(
      find.text('Uploading files only works on the web for now.'),
      findsOneWidget,
    );
  });

  testWidgets('an upload that fails says why, whatever the error', (
    tester,
  ) async {
    rulebooks.uploadError = StateError('reading the file');
    await tester.pumpWidget(app(const RulebookSection(eventId: 'e1')));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Upload PDF'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Check the connection'), findsOneWidget);
    expect(find.text('No rulebook'), findsOneWidget);
  });

  testWidgets('a file the server refuses asks for a PDF up to 10 MB', (
    tester,
  ) async {
    final request = RequestOptions();
    rulebooks.uploadError = DioException(
      requestOptions: request,
      response: Response(requestOptions: request, statusCode: 400),
    );
    await tester.pumpWidget(app(const RulebookSection(eventId: 'e1')));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Upload PDF'));
    await tester.pumpAndSettle();
    expect(
      find.text('Could not upload: it must be a PDF of up to 10 MB.'),
      findsOneWidget,
    );
  });

  testWidgets('the club uploads the rulebook and can open or remove it', (
    tester,
  ) async {
    await tester.pumpWidget(app(const RulebookSection(eventId: 'e1')));
    await tester.pumpAndSettle();
    expect(find.text('No rulebook'), findsOneWidget);

    await tester.tap(find.text('Upload PDF'));
    await tester.pumpAndSettle();
    expect(find.text('Reglamento F1.pdf'), findsOneWidget);
    expect(find.text('Replace PDF'), findsOneWidget);

    await tester.tap(find.text('Open rulebook'));
    await tester.pumpAndSettle();
    expect(find.text('PDF of 4 bytes'), findsOneWidget);
    await tester.tap(find.byTooltip('More rulebook options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Download PDF'));
    await tester.pumpAndSettle();
    expect(saved.single, [37, 80, 68, 70]);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Remove'));
    await tester.pumpAndSettle();
    expect(find.text('No rulebook'), findsOneWidget);
  });

  testWidgets('the mat manager sees the button only when the phase has one', (
    tester,
  ) async {
    await tester.pumpWidget(app(const DocumentsButton(eventId: 'e1')));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.menu_book_outlined), findsNothing);

    rulebooks.bytes = [1, 2, 3];
    await tester.pumpWidget(
      app(const DocumentsButton(key: ValueKey('again'), eventId: 'e2')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.menu_book_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Rulebook'), findsOneWidget);
    expect(find.text('PDF of 3 bytes'), findsOneWidget);
  });

  // Raul, 2026-12-18: on the scoreboard, a test with its own rulebook opens it, no list.
  testWidgets('the scoreboard opens the match test\'s own rulebook', (
    tester,
  ) async {
    rulebooks
      ..bytes = [1, 2, 3]
      ..testRulebooks = const [
        (testId: 't1', testName: 'Kata', fileName: 'kata.pdf', sizeBytes: 3),
        (testId: 't2', testName: 'Randori', fileName: 'r.pdf', sizeBytes: 3),
      ];
    await tester.pumpWidget(
      app(const DocumentsButton(eventId: 'e1', test: 'Randori')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.menu_book_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Randori'), findsOneWidget);
    expect(find.text('Kata'), findsNothing);
    expect(find.text('PDF of 3 bytes'), findsOneWidget);
  });

  // Raul, 2026-12-14: a PDF added by the club only showed after reloading the mat manager's page.
  testWidgets(
    'a rulebook uploaded or replaced meanwhile shows without a reload',
    (tester) async {
      await tester.pumpWidget(app(const DocumentsButton(eventId: 'e1')));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.menu_book_outlined), findsNothing);
      final container = ProviderScope.containerOf(
        tester.element(find.byType(DocumentsButton)),
      );

      // Another device uploads it and the server says the event's settings changed.
      rulebooks
        ..name = 'Reglamento.pdf'
        ..bytes = [1, 2, 3];
      container.invalidate(rulebookInfoProvider('e1'));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.menu_book_outlined));
      await tester.pumpAndSettle();
      expect(find.text('PDF of 3 bytes'), findsOneWidget);
      Navigator.of(tester.element(find.text('PDF of 3 bytes'))).pop();
      await tester.pumpAndSettle();

      // Replaced with the same name.
      rulebooks.bytes = [1, 2, 3, 4, 5];
      container.invalidate(rulebookInfoProvider('e1'));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.menu_book_outlined));
      await tester.pumpAndSettle();
      expect(find.text('PDF of 5 bytes'), findsOneWidget);
    },
  );

  testWidgets('a rulebook that cannot load says so and tries again', (
    tester,
  ) async {
    rulebooks.bytes = [1, 2, 3];
    // On opening the mat and again on tapping the button.
    rulebooks.pdfFailures = 2;
    await tester.pumpWidget(app(const DocumentsButton(eventId: 'e1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.menu_book_outlined));
    await tester.pumpAndSettle();
    expect(
      find.text('Could not open the rulebook. Check the connection.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('PDF of 3 bytes'), findsOneWidget);
  });

  test('each rulebook keeps its last page on the device', () async {
    FlutterSecureStorage.setMockInitialValues({'rulebook_page_e1/t1': 'x'});
    const pages = RulebookPages();
    expect(await pages.read('e1'), isNull);
    expect(await pages.read('e1/t1'), isNull, reason: 'unreadable');

    await pages.write('e1', 4);
    expect(await pages.read('e1'), 4);
    expect(await pages.read('e2'), isNull);
  });

  for (final (device, size) in [
    ('phone', const Size(360, 800)),
    ('tablet', const Size(800, 1280)),
    ('desktop', const Size(1440, 900)),
  ]) {
    testWidgets('the rulebook opens inside the app on $device', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      rulebooks.bytes = [1, 2, 3];
      await tester.pumpWidget(app(const DocumentsButton(eventId: 'e1')));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.menu_book_outlined));
      await tester.pumpAndSettle();

      expect(find.text('Rulebook'), findsOneWidget);
      expect(find.text('PDF of 3 bytes'), findsOneWidget);
      expect(find.byTooltip('More rulebook options'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    });
  }
}
