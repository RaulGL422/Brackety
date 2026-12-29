import 'package:brackety_admin/features/reports/data/reports_api.dart';
import 'package:brackety_admin/features/reports/state/reports_controller.dart';
import 'package:brackety_core/brackety_core.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fakes.dart';

AdminReport _report(
  String reason,
  ReportStatus status, {
  ReportType type = ReportType.error,
  String? author = 'ana@example.test',
  String? eventName,
}) => AdminReport(
  id: reason,
  type: type,
  reason: reason,
  description: 'Details of $reason',
  author: author,
  eventName: eventName,
  status: status,
  notes: '',
  createdAt: DateTime(2026, 11, 1, 11, 42),
);

class FakeReportsApi implements ReportsApi {
  FakeReportsApi(this.reports, {this.pageSize = 20});

  List<AdminReport> reports;
  final int pageSize;
  final lists = <(ReportStatus?, int)>[];
  final reviews = <(String, ReportStatus, String)>[];
  DioException? listError;
  DioException? reviewError;

  @override
  Future<AdminReportPage> list({
    ReportStatus? status,
    required int page,
  }) async {
    lists.add((status, page));
    if (listError case final error?) throw error;
    final matched = [
      for (final r in reports)
        if (status == null || r.status == status) r,
    ];
    return AdminReportPage(
      items: matched.skip(page * pageSize).take(pageSize).toList(),
      page: page,
      pageCount: (matched.length / pageSize).ceil(),
    );
  }

  @override
  Future<void> review(String id, ReportStatus status, String notes) async {
    if (reviewError case final error?) throw error;
    reviews.add((id, status, notes));
    reports = [
      for (final r in reports) r.id == id ? r.reviewed(status, notes) : r,
    ];
  }
}

void main() {
  Future<FakeReportsApi> open(
    WidgetTester tester, {
    FakeReportsApi? api,
  }) async {
    final fake =
        api ??
        FakeReportsApi([
          _report('It goes blank', ReportStatus.open),
          _report(
            'Someone unknown',
            ReportStatus.open,
            type: ReportType.event,
            author: null,
            eventName: 'Christmas Trophy',
          ),
          _report('Twice the same', ReportStatus.inReview),
          _report('Old one', ReportStatus.closed),
        ]);
    await pumpAdmin(
      tester,
      location: '/reports',
      overrides: [reportsApiProvider.overrideWithValue(fake)],
    );
    return fake;
  }

  for (final MapEntry(key: device, value: size) in screenSizes.entries) {
    testWidgets('list and report meet the guidelines on $device', (
      tester,
    ) async {
      useSize(tester, size);
      final handle = tester.ensureSemantics();
      await open(tester);

      Future<void> check() async {
        expect(tester.takeException(), isNull);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
      }

      await check();
      await tester.tap(find.text('Someone unknown'));
      await tester.pumpAndSettle();
      expect(find.text('Details of Someone unknown'), findsOneWidget);
      expect(find.text('Deleted account'), findsOneWidget);
      expect(find.text('Christmas Trophy'), findsOneWidget);
      // Side by side only where both fit.
      expect(
        find.text('It goes blank'),
        device == 'desktop' ? findsOneWidget : findsNothing,
      );
      await check();
      handle.dispose();
    });

    testWidgets('text at 200 % fits on $device', (tester) async {
      useSize(tester, size);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await open(tester);
      expect(tester.takeException(), isNull);
      await tapText(tester, 'It goes blank');
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('starts on the open ones; each filter asks the server', (
    tester,
  ) async {
    useSize(tester, screenSizes['desktop']!);
    final api = await open(tester);
    expect(find.text('Twice the same'), findsNothing);

    Finder filter(String text) => find.widgetWithText(OutlinedButton, text);
    await tester.tap(filter('In review'));
    await tester.pumpAndSettle();
    expect(find.text('Twice the same'), findsOneWidget);
    await tester.tap(filter('Closed'));
    await tester.pumpAndSettle();
    expect(find.text('Old one'), findsOneWidget);
    await tester.tap(filter('All'));
    await tester.pumpAndSettle();
    expect(find.byType(ReportTile), findsNWidgets(4));

    expect(api.lists, [
      (ReportStatus.open, 0),
      (ReportStatus.inReview, 0),
      (ReportStatus.closed, 0),
      (null, 0),
    ]);
  });

  testWidgets('closing one with notes saves it and it leaves the open list', (
    tester,
  ) async {
    useSize(tester, screenSizes['desktop']!);
    final api = await open(tester);
    await tester.tap(find.text('It goes blank'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), ' Fixed in 1.2 ');
    await tester.tap(find.widgetWithText(OutlinedButton, 'Closed').last);
    await tester.pumpAndSettle();
    await tapText(tester, 'Save changes');

    expect(api.reviews, [
      ('It goes blank', ReportStatus.closed, 'Fixed in 1.2'),
    ]);
    expect(find.text('Changes saved.'), findsOneWidget);
    expect(find.byType(ReportTile), findsOneWidget);
    expect(find.text('Details of It goes blank'), findsOneWidget);
  });

  testWidgets('resizing the window keeps the notes not saved yet', (
    tester,
  ) async {
    useSize(tester, screenSizes['desktop']!);
    await open(tester);
    await tester.tap(find.text('It goes blank'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Asked the club');

    tester.view.physicalSize = screenSizes['tablet']!;
    await tester.pumpAndSettle();

    expect(find.text('Asked the club'), findsOneWidget);
  });

  testWidgets('a failed save keeps the notes and says why', (tester) async {
    useSize(tester, screenSizes['phone']!);
    final api = await open(tester);
    api.reviewError = networkError();
    await tester.tap(find.text('It goes blank'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Asked the club');
    await tester.ensureVisible(find.text('Save changes'));
    await tapText(tester, 'Save changes');

    expect(find.text('Changes saved.'), findsNothing);
    expect(find.text('Asked the club'), findsOneWidget);

    await tester.ensureVisible(find.widgetWithText(TextButton, 'Reports'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Reports'));
    await tester.pumpAndSettle();
    expect(find.byType(ReportTile), findsNWidgets(2));
  });

  testWidgets('closing the last one of a page goes back to the page before', (
    tester,
  ) async {
    useSize(tester, screenSizes['desktop']!);
    await open(
      tester,
      api: FakeReportsApi([
        _report('First', ReportStatus.open),
        _report('Second', ReportStatus.open),
      ], pageSize: 1),
    );
    await tapText(tester, 'Next');
    await tester.tap(find.text('Second'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(OutlinedButton, 'Closed').last);
    await tester.pumpAndSettle();
    await tapText(tester, 'Save changes');

    expect(find.text('First'), findsOneWidget);
    expect(find.text('Next'), findsNothing);
  });

  testWidgets('empty and failed lists say so', (tester) async {
    useSize(tester, screenSizes['phone']!);
    final api = await open(tester, api: FakeReportsApi([]));
    expect(find.text('No reports here.'), findsOneWidget);

    api.listError = networkError();
    await tester.tap(find.widgetWithText(OutlinedButton, 'All'));
    await tester.pumpAndSettle();
    expect(find.text('Retry'), findsOneWidget);
  });
}
