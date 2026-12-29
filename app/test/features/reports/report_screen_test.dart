import 'package:brackety/features/events/data/my_event.dart';
import 'package:brackety/features/reports/data/reports_repository.dart';
import 'package:brackety/features/reports/state/reports_providers.dart';
import 'package:brackety_core/brackety_core.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fakes.dart';
import '../auth/auth_app.dart';

class FakeReportsRepository implements ReportsRepository {
  FakeReportsRepository([this.reports = const []]);

  List<MyReport> reports;
  DioException? sendError;
  final sent = <(ReportType, String, String, String?)>[];

  @override
  Future<List<MyReport>> mine() async => reports;

  @override
  Future<void> send({
    required ReportType type,
    required String reason,
    required String description,
    String? eventId,
  }) async {
    if (sendError case final error?) throw error;
    sent.add((type, reason, description, eventId));
    reports = [_report(reason, ReportStatus.open, 31), ...reports];
  }
}

/// Sent on [day] of October; the app's "today" is the 31st.
MyReport _report(String reason, ReportStatus status, int day) => MyReport(
  id: reason,
  reason: reason,
  status: status,
  createdAt: DateTime(2026, 10, day, 9),
);

final _sentBefore = [
  _report('The scoreboard goes blank', ReportStatus.inReview, 20),
  _report('A category appears twice', ReportStatus.closed, 14),
];

void main() {
  Future<void> open(
    WidgetTester tester,
    FakeReportsRepository reports, {
    String location = '/report',
    bool temporary = false,
  }) => pumpAuthApp(
    tester,
    FakeAuthApi(signedIn: true),
    location: location,
    account: FakeAccountApi(account: testAccount(temporary: temporary)),
    overrides: [reportsRepositoryProvider.overrideWithValue(reports)],
    events: [
      MyEvent(
        id: 'e1',
        name: 'Christmas Trophy',
        date: DateTime(2026, 12, 20),
        roles: const {EventRole.club},
      ),
    ],
  );

  Finder field(String label) => find.descendant(
    of: find
        .ancestor(of: find.text(label), matching: find.byType(Column))
        .first,
    matching: find.byType(TextFormField),
  );

  Future<void> write(WidgetTester tester) async {
    await tester.enterText(field('In a few words'), ' It goes blank ');
    await tester.enterText(field('Tell us the details'), 'On mat 2');
    await tester.pumpAndSettle();
  }

  for (final MapEntry(key: device, value: size) in screenSizes.entries) {
    testWidgets('meets the guidelines on $device', (tester) async {
      useSize(tester, size);
      final handle = tester.ensureSemantics();
      await open(tester, FakeReportsRepository(_sentBefore));
      await tapText(tester, 'Problem with an event');

      expect(find.text('In review'), findsOneWidget);
      expect(find.text('Oct 14, 2026'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      handle.dispose();
    });

    testWidgets('text at 200 % fits on $device', (tester) async {
      useSize(tester, size);
      await open(tester, FakeReportsRepository(_sentBefore));
      // Enlarged once here: «Mis eventos», built first, has its own overflow at 200 %.
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpAndSettle();
      await tapText(tester, 'Problem with an event');

      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('something that fails is sent, listed and the form emptied', (
    tester,
  ) async {
    useSize(tester, screenSizes['phone']!);
    final reports = FakeReportsRepository();
    await open(tester, reports);
    expect(
      find.text('Here you will see how each report you send is going.'),
      findsOneWidget,
    );

    await write(tester);
    await tapText(tester, 'Send report');

    expect(reports.sent, [
      (ReportType.error, 'It goes blank', 'On mat 2', null),
    ]);
    expect(find.textContaining('Report sent.'), findsOneWidget);
    expect(find.text('Today'), findsOneWidget);
    // Only in the list: the fields are empty again and complain about nothing.
    expect(find.text('It goes blank'), findsOneWidget);
    expect(find.text('On mat 2'), findsNothing);
    expect(find.text('Write in a few words what happened.'), findsNothing);
  });

  testWidgets('turning the device keeps what was written', (tester) async {
    useSize(tester, const Size(412, 915));
    await open(tester, FakeReportsRepository());
    await write(tester);

    tester.view.physicalSize = const Size(915, 412);
    await tester.pumpAndSettle();

    expect(find.text('On mat 2'), findsOneWidget);
  });

  testWidgets('a problem with an event asks which one', (tester) async {
    useSize(tester, screenSizes['desktop']!);
    final reports = FakeReportsRepository();
    await open(tester, reports);
    await tapText(tester, 'Problem with an event');
    await write(tester);

    await tapText(tester, 'Send report');
    expect(find.text('Choose the event.'), findsOneWidget);
    expect(reports.sent, isEmpty);

    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Christmas Trophy').last);
    await tester.pumpAndSettle();
    await tapText(tester, 'Send report');
    expect(reports.sent.single.$4, 'e1');
  });

  testWidgets('nothing written is not sent, and says what is missing', (
    tester,
  ) async {
    useSize(tester, screenSizes['phone']!);
    final reports = FakeReportsRepository();
    await open(tester, reports);

    await tapText(tester, 'Send report');

    expect(find.text('Write in a few words what happened.'), findsOneWidget);
    expect(
      find.text('Tell us what you were doing and what happened.'),
      findsOneWidget,
    );
    expect(reports.sent, isEmpty);
  });

  for (final (name, error, message) in [
    ('without connection', networkError(), 'No connection.'),
    (
      "past the day's limit",
      httpError(409, body: {'code': 'TOO_MANY_REPORTS'}),
      'You have sent too many reports today.',
    ),
  ]) {
    testWidgets('$name it says why and keeps what was written', (tester) async {
      useSize(tester, screenSizes['phone']!);
      final reports = FakeReportsRepository()..sendError = error;
      await open(tester, reports);
      await write(tester);

      await tapText(tester, 'Send report');

      expect(find.textContaining('Not sent. $message'), findsOneWidget);
      expect(find.text('On mat 2'), findsOneWidget);

      reports.sendError = null;
      await tapText(tester, 'Send report');
      expect(reports.sent, hasLength(1));
      expect(find.textContaining('Not sent.'), findsNothing);
    });
  }

  for (final temporary in [false, true]) {
    testWidgets(
      'the account menu opens it (${temporary ? 'QR access' : 'account'})',
      (tester) async {
        useSize(tester, screenSizes['phone']!);
        await open(
          tester,
          FakeReportsRepository(),
          location: '/',
          temporary: temporary,
        );

        await tester.tap(find.byTooltip('Account'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Report a problem'));
        await tester.pumpAndSettle();
        expect(find.text('What happened?'), findsOneWidget);

        await tester.tap(find.text('My events'));
        await tester.pumpAndSettle();
        expect(find.text('What happened?'), findsNothing);
      },
    );
  }
}
