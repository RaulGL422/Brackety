import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

import '../../../core/status_tag.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../data/group_remark.dart';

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
    final kind = remarkKind(l10n, remark);
    final meta = remarkMeta(context, l10n, remark);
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

/// What a remark is: away from any match, a note, or a match's (its number and test).
String remarkKind(AppLocalizations l10n, GroupRemark remark) =>
    switch (remark.kind) {
      RemarkKind.warning => l10n.remarksKindWarning,
      RemarkKind.note => l10n.remarksKindNote,
      RemarkKind.matchWarning => switch (remark.test) {
        final test? => l10n.remarksKindMatch(remark.match ?? 0, test),
        null => l10n.remarksKindMatchNoTest(remark.match ?? 0),
      },
    };

/// When and who; a match's warning says where it is removed.
String? remarkMeta(
  BuildContext context,
  AppLocalizations l10n,
  GroupRemark remark,
) => remark.kind == RemarkKind.matchWarning
    ? l10n.remarksFromMatch
    : switch ((remark.at, remark.by)) {
        (final at?, final by) => l10n.remarksMeta(
          MaterialLocalizations.of(context)
              .formatTimeOfDay(TimeOfDay.fromDateTime(at.toLocal())),
          by ?? '',
        ),
        _ => null,
      };
