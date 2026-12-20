import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../data/group_remark.dart';
import '../data/group_standings.dart';
import '../state/group_remarks.dart';
import '../state/group_standings_providers.dart';
import 'remark_tile.dart';
import 'standings_table.dart';
import 'student_remarks_parts.dart';
import 'tie_order.dart';

/// A group's sheet (Raul, 2026-12-18): its table counting every test, the tie that waits and, for
/// the club and the group's mat manager, every warning, disqualification and note of the group.
/// The same in «Resultados», «Directo» and the mat manager's «Clasificación». A student tapped
/// opens their warnings and notes; for everyone else the table only reads.
class GroupSheet extends ConsumerWidget {
  const GroupSheet({super.key, required this.group, this.padding});

  final GroupRef group;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final provider = groupStandingsProvider(group);
    final canEdit = ref.watch(canRemarkProvider(group.eventId));
    return AsyncView(
      value: ref.watch(provider),
      onRetry: () => ref.invalidate(provider),
      data: (s) => ListView(
        padding: padding ?? const EdgeInsets.all(AppSpacing.l),
        children: [
          if (!s.complete)
            _Note(
              s.tied.isEmpty
                  ? l10n.standingsProvisional
                  : l10n.standingsTieLater,
            ),
          if (canEdit) const RemarksHint() else const RemarksLegend(),
          if (!canEdit) const SizedBox(height: AppSpacing.m),
          StandingsTable(
            eventId: group.eventId,
            rows: s.rows,
            onTap: canEdit
                ? (row) => showStudentRemarks(
                    context,
                    group: group,
                    competitorId: row.competitorId,
                    canEdit: canEdit,
                  )
                : null,
          ),
          if (s.pendingTie != null) ...[
            const SizedBox(height: AppSpacing.l),
            Card.outlined(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.m),
                child: PendingTieBlock(group: group, standings: s),
              ),
            ),
          ],
          if (canEdit)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xl),
              child: GroupRemarksList(group: group, standings: s),
            ),
        ],
      ),
    );
  }
}

/// Every warning, disqualification and note of the group, whose each one is; [folded] under a
/// line with how many there are. A mat manager of another mat is refused them by the server:
/// then there is nothing to show.
class GroupRemarksList extends ConsumerWidget {
  const GroupRemarksList({
    super.key,
    required this.group,
    required this.standings,
    this.folded = false,
  });

  final GroupRef group;
  final GroupStandings standings;
  final bool folded;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final remarks = ref.watch(groupRemarksProvider(group));
    final all = remarks.value?.remarks;
    if (all == null) return const SizedBox.shrink();
    final names = {
      for (final r in standings.rows)
        r.competitorId: r.teamNumber == null
            ? r.name
            : l10n.teamName(r.teamNumber!),
    };
    final warnings = all.where((r) => r.kind != RemarkKind.note).length;
    final title = l10n.groupRemarksTitle(warnings);
    final items = [
      if (all.isEmpty)
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: Text(l10n.groupRemarksEmpty),
        )
      else
        for (final r in all)
          RemarkTile(remark: r, name: names[r.competitorId] ?? ''),
    ];
    if (folded) {
      return ExpansionTile(
        tilePadding: EdgeInsets.zero,
        childrenPadding: EdgeInsets.zero,
        shape: const Border(),
        collapsedShape: const Border(),
        minTileHeight: AppSizes.touchTarget,
        title: Text(title, style: Theme.of(context).textTheme.titleSmall),
        children: items,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(title, style: Theme.of(context).textTheme.titleMedium),
        ),
        const SizedBox(height: AppSpacing.s),
        ...items,
      ],
    );
  }
}

class _Note extends StatelessWidget {
  const _Note(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.m),
    child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
  );
}
