import 'package:brackety_core/brackety_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/state/admin_session.dart';
import '../data/reports_api.dart';

final reportsApiProvider = Provider<ReportsApi>(
  (ref) => ReportsApi(ref.watch(adminDioProvider)),
);

/// Which reports the list shows ([status] null: all) and which page.
typedef ReportFilter = ({ReportStatus? status, int page});

final reportFilterProvider =
    NotifierProvider<ReportFilterController, ReportFilter>(
      ReportFilterController.new,
    );

class ReportFilterController extends Notifier<ReportFilter> {
  @override
  ReportFilter build() => (status: ReportStatus.open, page: 0);

  /// Another state starts on the first page.
  void show(ReportStatus? status) => state = (status: status, page: 0);

  void go(int page) => state = (status: state.status, page: page);
}

/// One list for each filter: if another one fails to load, it does not leave the last one's reports.
final reportsProvider = FutureProvider.autoDispose
    .family<AdminReportPage, ReportFilter>((ref, filter) async {
      final page = await ref
          .watch(reportsApiProvider)
          .list(status: filter.status, page: filter.page);
      // Its last report changed state: the page before is now the last one.
      if (page.items.isEmpty && filter.page > 0 && ref.mounted) {
        ref.read(reportFilterProvider.notifier).go(filter.page - 1);
      }
      return page;
    }, retry: (_, _) => null);

/// The report open in the tab. Kept whole: once closed it leaves the list of open ones, and it
/// stays on screen with its new state.
final selectedReportProvider =
    NotifierProvider<SelectedReportController, AdminReport?>(
      SelectedReportController.new,
    );

class SelectedReportController extends Notifier<AdminReport?> {
  @override
  AdminReport? build() => null;

  void open(AdminReport report) => state = report;

  void close() => state = null;

  Future<void> review(
    AdminReport report,
    ReportStatus status,
    String notes,
  ) async {
    await ref.read(reportsApiProvider).review(report.id, status, notes);
    if (state?.id == report.id) state = report.reviewed(status, notes);
    ref.invalidate(reportsProvider);
  }
}
