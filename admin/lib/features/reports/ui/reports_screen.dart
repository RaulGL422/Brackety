import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/page_header.dart';
import '../../../core/pager.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../data/reports_api.dart';
import '../state/reports_controller.dart';
import 'report_detail_view.dart';

/// What the users report. On a wide window the list and the open report side by side; on a narrow
/// one the report takes the tab, with a way back.
class ReportsScreen extends ConsumerWidget {
  const ReportsScreen({super.key});

  // Of the tab, without the navigation at its side.
  static const _splitWidth = 840.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(selectedReportProvider);
    return LayoutBuilder(
      builder: (context, constraints) {
        final split = constraints.maxWidth >= _splitWidth;
        // Its own fields for each report, kept when resizing moves it to the other layout.
        final detail = selected == null
            ? null
            : ReportDetailView(
                key: GlobalObjectKey(selected.id),
                report: selected,
                showBack: !split,
              );
        return Padding(
          padding: const EdgeInsets.all(AppSpacing.l),
          child: !split && detail != null
              ? detail
              : _ReportList(detail: split ? detail : null, split: split),
        );
      },
    );
  }
}

class _ReportList extends ConsumerWidget {
  const _ReportList({required this.detail, required this.split});

  final Widget? detail;
  final bool split;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    void refresh() => ref.invalidate(reportsProvider);
    final list = AsyncView(
      value: ref.watch(reportsProvider(ref.watch(reportFilterProvider))),
      onRetry: refresh,
      data: _ReportPage.new,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(title: l10n.reportsTitle, onRefresh: refresh),
        const SizedBox(height: AppSpacing.s),
        const _FilterBar(),
        const SizedBox(height: AppSpacing.m),
        Expanded(
          child: split
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppSpacing.xl,
                  children: [
                    Expanded(flex: 7, child: list),
                    Expanded(flex: 8, child: detail ?? const SizedBox()),
                  ],
                )
              : list,
        ),
      ],
    );
  }
}

class _FilterBar extends ConsumerWidget {
  const _FilterBar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final selected = ref.watch(reportFilterProvider.select((f) => f.status));
    return Wrap(
      spacing: AppSpacing.s,
      runSpacing: AppSpacing.s,
      children: [
        for (final (status, label) in [
          (ReportStatus.open, l10n.reportFilterOpen),
          (ReportStatus.inReview, l10n.reportFilterInReview),
          (ReportStatus.closed, l10n.reportFilterClosed),
          (null, l10n.reportFilterAll),
        ])
          ChoiceButton(
            label: label,
            selected: status == selected,
            onPressed: () =>
                ref.read(reportFilterProvider.notifier).show(status),
          ),
      ],
    );
  }
}

class _ReportPage extends ConsumerWidget {
  const _ReportPage(this.page);

  final AdminReportPage page;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    if (page.items.isEmpty) return Text(l10n.reportsEmpty);
    final core = CoreLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final selected = ref.watch(selectedReportProvider.select((r) => r?.id));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Flexible(
          child: ListView.separated(
            shrinkWrap: true,
            itemCount: page.items.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.s),
            itemBuilder: (_, i) {
              final report = page.items[i];
              final open = report.id == selected;
              return Semantics(
                selected: open,
                child: Card(
                  clipBehavior: Clip.antiAlias,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.m),
                    side: BorderSide(
                      color: open ? scheme.primary : scheme.outlineVariant,
                      width: open ? 2 : 1,
                    ),
                  ),
                  child: InkWell(
                    onTap: () =>
                        ref.read(selectedReportProvider.notifier).open(report),
                    child: ReportTile(
                      reason: report.reason,
                      about: report.type.label(core),
                      status: report.status,
                      date: l10n.reportDate(report.createdAt, report.createdAt),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        Pager(
          page: page.page,
          pageCount: page.pageCount,
          onGo: ref.read(reportFilterProvider.notifier).go,
        ),
      ],
    );
  }
}
