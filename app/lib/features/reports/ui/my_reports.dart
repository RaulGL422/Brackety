import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../auth/state/auth_providers.dart';
import '../state/reports_providers.dart';

/// «Tus avisos»: what the account sent and its state, never the superadmin's notes.
class MyReports extends ConsumerWidget {
  const MyReports({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final today = DateUtils.dateOnly(ref.watch(todayProvider));
    final format = DateFormat.yMMMd(
      Localizations.localeOf(context).toLanguageTag(),
    );
    String date(DateTime at) =>
        DateUtils.dateOnly(at) == today ? l10n.reportToday : format.format(at);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s,
      children: [
        Semantics(
          header: true,
          child: Text(l10n.reportsMine, style: theme.textTheme.headlineSmall),
        ),
        AsyncView(
          value: ref.watch(myReportsProvider),
          onRetry: () => ref.invalidate(myReportsProvider),
          data: (reports) => reports.isEmpty
              ? Text(
                  l10n.reportsMineEmpty,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                )
              : Card(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final (i, report) in reports.indexed) ...[
                        if (i > 0) const Divider(height: 1),
                        MergeSemantics(
                          child: ReportTile(
                            reason: report.reason,
                            status: report.status,
                            date: date(report.createdAt),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
        ),
      ],
    );
  }
}
