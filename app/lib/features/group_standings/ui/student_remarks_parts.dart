import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

import '../../../core/status_tag.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../data/group_remark.dart';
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

class RemarksBanner extends StatelessWidget {
  const RemarksBanner({
    super.key,
    required this.title,
    required this.body,
    required this.fill,
    required this.ink,
    this.action,
  });

  final String title;
  final String body;
  final Color fill;
  final Color ink;
  final ToastAction? action;

  @override
  Widget build(BuildContext context) => Padding(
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

/// One warning or note: what it is, its text, when and who; a match's is removed from the match.
class RemarkTile extends StatelessWidget {
  const RemarkTile({
    super.key,
    required this.remark,
    this.onRemove,
    this.pending = false,
  });

  final GroupRemark remark;
  final VoidCallback? onRemove;
  final bool pending;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = BracketyColors.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final note = remark.kind == RemarkKind.note;
    final kind = switch (remark.kind) {
      RemarkKind.warning => l10n.remarksKindWarning,
      RemarkKind.note => l10n.remarksKindNote,
      RemarkKind.matchWarning => switch (remark.test) {
        final test? => l10n.remarksKindMatch(remark.match ?? 0, test),
        null => l10n.remarksKindMatchNoTest(remark.match ?? 0),
      },
    };
    final meta = remark.kind == RemarkKind.matchWarning
        ? l10n.remarksFromMatch
        : switch ((remark.at, remark.by)) {
            (final at?, final by) => l10n.remarksMeta(
              MaterialLocalizations.of(context)
                  .formatTimeOfDay(TimeOfDay.fromDateTime(at.toLocal())),
              by ?? '',
            ),
            _ => null,
          };
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.m),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: theme.dividerColor)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.m,
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: note
                ? colors.actionContainer
                : colors.warningContainer,
            foregroundColor: note
                ? colors.onActionContainer
                : colors.onWarningContainer,
            child: Icon(note ? Icons.edit_note : Icons.flag_outlined, size: 18),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(kind, style: theme.textTheme.labelMedium),
                Text(remark.text ?? l10n.remarksOneHand),
                if (meta != null) Text(meta, style: muted),
                if (pending)
                  StatusTag(
                    icon: Icons.cloud_off,
                    label: l10n.remarksPending,
                    fill: colors.warningContainer,
                    ink: colors.onWarningContainer,
                  ),
              ],
            ),
          ),
          if (onRemove != null)
            OutlinedButton(
              onPressed: onRemove,
              child: Text(l10n.remarksRemove),
            ),
        ],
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
              Text(l10n.standingsOffMatchLegend, style: style),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: AppSpacing.xs,
            children: [
              Icon(Icons.edit_note, size: 16, color: colors.action),
              Text(l10n.standingsNoteLegend, style: style),
            ],
          ),
        ],
      ),
    );
  }
}
