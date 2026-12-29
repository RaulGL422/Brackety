import 'package:flutter/material.dart';

import '../../l10n/gen/core_localizations.dart';
import '../theme/brackety_colors.dart';
import '../theme/tokens.dart';

/// What a user's report to the superadmin is about.
enum ReportType {
  error('ERROR'),
  event('EVENT');

  const ReportType(this.wire);

  factory ReportType.fromWire(String wire) =>
      values.firstWhere((t) => t.wire == wire);

  final String wire;

  String label(CoreLocalizations l10n) => switch (this) {
    error => l10n.reportTypeError,
    event => l10n.reportTypeEvent,
  };
}

enum ReportStatus {
  open('OPEN'),
  inReview('IN_REVIEW'),
  closed('CLOSED');

  const ReportStatus(this.wire);

  factory ReportStatus.fromWire(String wire) =>
      values.firstWhere((s) => s.wire == wire);

  final String wire;

  String label(CoreLocalizations l10n) => switch (this) {
    open => l10n.reportOpen,
    inReview => l10n.reportInReview,
    closed => l10n.reportClosed,
  };
}

/// A report in a list: its reason, [about] it (the superadmin's), and its state and date below.
/// The state is always its icon and its word, never colour alone.
class ReportTile extends StatelessWidget {
  const ReportTile({
    super.key,
    required this.reason,
    required this.status,
    required this.date,
    this.about,
  });

  final String reason;
  final String? about;
  final ReportStatus status;
  final String date;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = BracketyColors.of(context);
    final (icon, ink) = switch (status) {
      ReportStatus.open => (Icons.inbox_outlined, theme.colorScheme.onSurface),
      ReportStatus.inReview => (Icons.schedule, colors.warning),
      ReportStatus.closed => (Icons.check, colors.success),
    };
    final quiet = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.l,
        vertical: AppSpacing.m,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.xs,
        children: [
          Text(
            reason,
            style: theme.textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          if (about case final about?) Text(about, style: quiet),
          SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.m,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: AppSpacing.xs,
                  children: [
                    Icon(icon, size: 18, color: ink),
                    Flexible(
                      child: Text(
                        status.label(CoreLocalizations.of(context)),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: ink,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                Text(date, style: quiet),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
