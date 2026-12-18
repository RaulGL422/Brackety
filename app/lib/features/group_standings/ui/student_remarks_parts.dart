import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../data/group_standings.dart';
import 'student_remarks.dart';

/// The pieces of a student's warnings and notes (`StudentRemarks`).

/// Opens [StudentRemarks] from below, for narrow screens; wide ones show it beside the table.
Future<void> showStudentRemarks(
  BuildContext context, {
  required GroupRef group,
  required String competitorId,
  required bool canEdit,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  showDragHandle: true,
  builder: (sheet) => FractionallySizedBox(
    heightFactor: 0.9,
    child: StudentRemarks(
      group: group,
      competitorId: competitorId,
      canEdit: canEdit,
      onClose: () => Navigator.of(sheet).pop(),
    ),
  ),
);

class RemarksHeader extends StatelessWidget {
  const RemarksHeader({
    super.key,
    required this.place,
    required this.name,
    this.onClose,
  });

  final String place;
  final String name;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.m),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(place, style: text.labelLarge),
                  Text(name, style: text.headlineSmall),
                ],
              ),
            ),
          ),
          if (onClose != null)
            IconButton(
              tooltip: CoreLocalizations.of(context).close,
              onPressed: onClose,
              icon: const Icon(Icons.close),
            ),
        ],
      ),
    );
  }
}

enum RemarksTone { info, warning, error }

class RemarksBanner extends StatelessWidget {
  const RemarksBanner({
    super.key,
    required this.title,
    required this.body,
    this.tone = RemarksTone.info,
    this.action,
  });

  final String title;
  final String body;
  final RemarksTone tone;
  final ToastAction? action;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final colors = BracketyColors.of(context);
    final (fill, ink) = switch (tone) {
      RemarksTone.info => (scheme.surfaceContainerHigh, scheme.onSurface),
      RemarksTone.warning => (
        colors.warningContainer,
        colors.onWarningContainer,
      ),
      RemarksTone.error => (scheme.errorContainer, scheme.onErrorContainer),
    };
    return _framed(fill, ink);
  }

  Widget _framed(Color fill, Color ink) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.m),
    child: Semantics(
      liveRegion: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(AppRadius.m),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.m),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.s,
            children: [
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: '$title ',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    TextSpan(text: body),
                  ],
                ),
                style: TextStyle(color: ink),
              ),
              if (action case final action?)
                FilledButton(
                  onPressed: action.onPressed,
                  child: Text(action.label),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Wins, points and warnings, these split between matches and away from them.
class RemarksStats extends StatelessWidget {
  const RemarksStats({super.key, required this.row});

  final StandingsRow row;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final inMatch = row.warnings - row.offMatchWarnings;
    return Row(
      spacing: AppSpacing.s,
      children: [
        RemarksStat(l10n.standingsColWinsFull, row.wins),
        RemarksStat(l10n.standingsColPointsFull, row.points),
        RemarksStat(
          l10n.standingsColWarningsFull,
          row.warnings,
          detail: row.warnings == 0
              ? l10n.remarksNone
              : row.offMatchWarnings == 0
              ? l10n.remarksSplitMatch(inMatch)
              : l10n.remarksSplit(inMatch, row.offMatchWarnings),
          warning: true,
        ),
      ],
    );
  }
}

class RemarksStat extends StatelessWidget {
  const RemarksStat(
    this.label,
    this.value, {
    super.key,
    this.detail,
    this.warning = false,
  });

  final String label;
  final int value;
  final String? detail;
  final bool warning;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = BracketyColors.of(context);
    final (fill, ink) = warning
        ? (colors.warningContainer, colors.onWarningContainer)
        : (theme.colorScheme.surfaceContainerHigh, theme.colorScheme.onSurface);
    return Expanded(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(AppRadius.m),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.m),
          child: DefaultTextStyle.merge(
            style: TextStyle(color: ink),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: theme.textTheme.labelMedium),
                Text('$value', style: theme.textTheme.headlineMedium),
                if (detail != null)
                  Text(detail!, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class RemarkFormButtons extends StatelessWidget {
  const RemarkFormButtons({
    super.key,
    required this.saving,
    required this.confirm,
    required this.onCancel,
    required this.onConfirm,
  });

  final bool saving;
  final String confirm;
  final VoidCallback onCancel;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.end,
    spacing: AppSpacing.s,
    runSpacing: AppSpacing.s,
    children: [
      OutlinedButton(
        onPressed: saving ? null : onCancel,
        child: Text(CoreLocalizations.of(context).cancel),
      ),
      FilledButton(onPressed: saving ? null : onConfirm, child: Text(confirm)),
    ],
  );
}

/// How to open a student, and what the table's flag and pencil mean.
class RemarksHint extends StatelessWidget {
  const RemarksHint({super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.m),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.s,
      children: [
        Text(AppLocalizations.of(context).standingsTapHint),
        const RemarksLegend(),
      ],
    ),
  );
}

/// What the table's flag and pencil mean.
class RemarksLegend extends StatelessWidget {
  const RemarksLegend({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = BracketyColors.of(context);
    final style = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return ExcludeSemantics(
      child: Wrap(
        spacing: AppSpacing.l,
        runSpacing: AppSpacing.xs,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: AppSpacing.xs,
            children: [
              Icon(Icons.flag, size: 14, color: colors.warning),
              Flexible(child: Text(l10n.standingsOffMatchLegend, style: style)),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: AppSpacing.xs,
            children: [
              Icon(Icons.edit_note, size: 16, color: colors.action),
              Flexible(child: Text(l10n.standingsNoteLegend, style: style)),
            ],
          ),
        ],
      ),
    );
  }
}
