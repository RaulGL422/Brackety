import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/status_tag.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../match/ui/undo_text.dart';
import '../data/group_remark.dart';

/// One warning or note: what it is, its text, when and who; a match's says against whom and
/// when, opens the match and is removed there. [name]: whose it is, in the group's list.
class RemarkTile extends StatelessWidget {
  const RemarkTile({
    super.key,
    required this.remark,
    this.onRemove,
    this.pending = false,
    this.name,
  });

  final GroupRemark remark;
  final VoidCallback? onRemove;
  final bool pending;
  final String? name;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = BracketyColors.of(context);
    final note = remark.kind == RemarkKind.note;
    final out = remark.kind == RemarkKind.matchDisqualification;
    final kind = remarkKind(l10n, remark);
    final meta = remarkMeta(context, l10n, remark);
    final (fill, ink) = note
        ? (colors.actionContainer, colors.onActionContainer)
        : out
        ? (theme.colorScheme.errorContainer, theme.colorScheme.onErrorContainer)
        : (colors.warningContainer, colors.onWarningContainer);
    final tile = Container(
      constraints: const BoxConstraints(minHeight: AppSizes.touchTarget),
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
            backgroundColor: fill,
            foregroundColor: ink,
            child: Icon(note ? Icons.edit_note : _flag(out), size: 18),
          ),
          Expanded(child: _texts(theme, colors, l10n, kind, meta)),
          if (onRemove != null)
            OutlinedButton(
              onPressed: onRemove,
              child: Text(l10n.remarksRemove),
            ),
          if (remark.matchId != null)
            Icon(
              Icons.chevron_right,
              color: theme.colorScheme.onSurfaceVariant,
            ),
        ],
      ),
    );
    return switch (remark.matchId) {
      final id? => InkWell(
        onTap: () => context.push('/club/matches/$id'),
        child: Semantics(
          button: true,
          hint: l10n.remarksOpenMatch,
          child: tile,
        ),
      ),
      null => tile,
    };
  }
}

extension on RemarkTile {
  IconData _flag(bool out) => out ? Icons.block : Icons.flag_outlined;

  Widget _texts(
    ThemeData theme,
    BracketyColors colors,
    AppLocalizations l10n,
    String kind,
    String? meta,
  ) {
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 2,
      children: [
        if (name != null)
          Text(
            name!,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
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
      RemarkKind.matchDisqualification => switch (remark.test) {
        final test? => l10n.remarksKindOut(remark.match ?? 0, test),
        null => l10n.remarksKindOutNoTest(remark.match ?? 0),
      },
    };

/// When and who; a match's says against whom, at what time on the clock and where it is removed.
String? remarkMeta(
  BuildContext context,
  AppLocalizations l10n,
  GroupRemark remark,
) => remark.kind.fromMatch
    ? [
        if (remark.rival case final rival?) l10n.remarksAgainst(rival),
        if (remark.clock case final clock?) l10n.remarksClock(clockText(clock)),
        l10n.remarksFromMatch,
      ].join(' · ')
    : switch ((remark.at, remark.by)) {
        (final at?, final by) => l10n.remarksMeta(
          MaterialLocalizations.of(context)
              .formatTimeOfDay(TimeOfDay.fromDateTime(at.toLocal())),
          by ?? '',
        ),
        _ => null,
      };
