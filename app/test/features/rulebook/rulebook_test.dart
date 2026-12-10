import 'package:brackety/core/download/file_download.dart';
import 'package:brackety/core/upload/file_upload.dart';
import 'package:brackety/features/rulebook/rulebook.dart';
import 'package:brackety/features/rulebook/rulebook_ui.dart';
import 'package:brackety/l10n/gen/app_localizations.dart';
import 'package:brackety_core/brackety_core.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeRulebooks extends RulebookRepository {
  _FakeRulebooks() : super(Dio());

  String? name;
  List<int>? bytes;

  /// Thrown by [upload] instead of keeping the file.
  Object? uploadError;

  @override
  Future<String?> fileName(String eventId) async => name;

  @override
  Future<List<TestRulebook>> tests(String eventId) async => const [];

  @override
  Future<List<int>?> pdf(String eventId, [String? testId]) async => bytes;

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
  late List<List<int>> opened;
  late PickFiles pick;

  Widget app(Widget child) => ProviderScope(
    overrides: [
      rulebookRepositoryProvider.overrideWithValue(rulebooks),
      pickFilesProvider.overrideWithValue(pick),
      openPdfProvider.overrideWithValue((name, bytes) async {
        opened.add(await bytes);
      }),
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
    opened = [];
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
    expect(opened.single, [37, 80, 68, 70]);

    await tester.tap(find.text('Remove'));
    await tester.pumpAndSettle();
    expect(find.text('No rulebook'), findsOneWidget);
  });

  testWidgets('the mat manager sees the button only when the phase has one', (
    tester,
  ) async {
    await tester.pumpWidget(app(const RulebookButton(eventId: 'e1')));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.menu_book_outlined), findsNothing);

    rulebooks.bytes = [1, 2, 3];
    await tester.pumpWidget(
      app(const RulebookButton(key: ValueKey('again'), eventId: 'e2')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.menu_book_outlined));
    await tester.pumpAndSettle();
    expect(opened.single, [1, 2, 3]);
  });
}
