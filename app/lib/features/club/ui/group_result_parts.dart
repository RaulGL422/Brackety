import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../events/ui/blocked_event.dart';
import '../../group_standings/data/group_result.dart';
import '../../group_standings/data/group_standings.dart';
import '../../group_standings/ui/tie_alert.dart';
import '../../group_standings/ui/tie_order.dart';

/// A medal's points and, when it has any, its warnings.
class MedalNumbers extends StatelessWidget {
  const MedalNumbers({super.key, required this.row});

  final ResultRow row;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = BracketyColors.of(context);
    final figures = theme.textTheme.bodyMedium?.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return Semantics(
      label: l10n.standingsLine(row.wins, row.points, row.warnings),
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.s,
        children: [
          Text(l10n.resultsPoints(row.points), style: figures),
          if (row.warnings > 0)
            Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 2,
              children: [
                Icon(Icons.flag, size: 14, color: colors.warning),
                Text(
                  '${row.warnings}',
                  style: figures?.copyWith(
                    color: colors.warning,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

/// Where the tied ones stand: who they are, what waits and the action that settles it.
class GroupTieBox extends StatelessWidget {
  const GroupTieBox({
    super.key,
    required this.eventId,
    required this.group,
    required this.pending,
    required this.manages,
  });

  final String eventId;
  final GroupResult group;
  final PendingTie pending;
  final bool manages;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = BracketyColors.of(context);
    final tied = group.tied;
    final names = [
      for (final r in tied)
        r.teamNumber == null ? r.name : l10n.teamName(r.teamNumber!),
    ];
    final place = tied.first.position;
    final ref = (eventId: eventId, groupId: group.groupId);
    return Container(
      margin: const EdgeInsets.symmetric(vertical: AppSpacing.s),
      padding: const EdgeInsets.all(AppSpacing.m),
      decoration: BoxDecoration(
        color: colors.warningContainer,
        borderRadius: BorderRadius.circular(AppRadius.s),
      ),
      child: DefaultTextStyle.merge(
        style: TextStyle(color: colors.onWarningContainer),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.s,
          children: [
            Text(_text(l10n, names, place)),
            if (manages) _action(context, ref, names, tied, place),
          ],
        ),
      ),
    );
  }

  String _text(AppLocalizations l10n, List<String> names, int place) =>
      switch (pending) {
        PendingTie.decide => l10n.resultsTieDecide(
          tieNames(l10n, names),
          place,
        ),
        PendingTie.match => l10n.resultsTieMatch(tieNames(l10n, names), place),
        PendingTie.matchRunning => l10n.tiebreakMatchRunning,
      };

  /// The club orders them by hand, or adds the match; nothing while it is played.
  Widget _action(
    BuildContext context,
    GroupRef ref,
    List<String> names,
    List<ResultRow> tied,
    int place,
  ) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: UnlessBlocked(
      eventId: ref.eventId,
      child: switch (pending) {
        PendingTie.decide => FilledButton(
          style: FilledButton.styleFrom(
            minimumSize: const Size(0, AppSizes.touchTarget),
          ),
          onPressed: () => decideTie(
            context,
            group: ref,
            number: group.groupNumber,
            tied: [
              for (final (i, r) in tied.indexed)
                (id: r.competitorId, name: names[i], place: place),
            ],
          ),
          child: Text(
            AppLocalizations.of(context).resultsTieDecideAction(place),
          ),
        ),
        PendingTie.match => TiebreakMatchButton(group: ref),
        PendingTie.matchRunning => const SizedBox.shrink(),
      },
    ),
  );
}
