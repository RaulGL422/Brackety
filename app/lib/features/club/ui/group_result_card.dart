import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

import '../../../core/medal.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../group_standings/data/group_result.dart';
import '../../group_standings/data/group_standings.dart';
import '../../group_standings/ui/standings_table.dart';

class GroupResultCard extends StatelessWidget {
  const GroupResultCard({
    super.key,
    required this.eventId,
    required this.group,
    required this.withCategory,
  });

  final String eventId;
  final GroupResult group;

  /// In a search, whose category it is.
  final bool withCategory;

  /// The state beside the title, or under it when there is no room.
  Widget _heading(BuildContext context, String title) => Wrap(
    alignment: WrapAlignment.spaceBetween,
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: AppSpacing.s,
    runSpacing: AppSpacing.xs,
    children: [
      Semantics(
        header: true,
        child: Text(
          title,
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
      _StateChip(group: group),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = BracketyColors.of(context);
    final pending = group.pendingTie;
    final medals = [
      for (final r in group.rows)
        if (r.place > 0) r,
    ];
    final title = withCategory
        ? l10n.resultsGroupOf(group.groupNumber, group.categoryName ?? '')
        : l10n.resultsGroup(group.groupNumber);
    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.m),
        side: BorderSide(
          color: pending != null
              ? colors.warning
              : theme.colorScheme.outlineVariant,
          width: pending != null ? 2 : 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.l),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _heading(context, title),
            if (group.state == GroupState.live)
              Text(
                l10n.resultsProvisional,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            const SizedBox(height: AppSpacing.s),
            if (group.state == GroupState.todo)
              Text(l10n.resultsNotStarted)
            else
              ..._rows(context, medals, pending),
          ],
        ),
      ),
    );
  }

  // The tied ones of a tie that waits give way to the box that settles it, where they stood.
  List<Widget> _rows(
    BuildContext context,
    List<ResultRow> medals,
    PendingTie? pending,
  ) {
    final rows = <Widget>[];
    var boxed = false;
    for (final r in medals) {
      if (pending == null || !r.tied) {
        rows.add(_MedalRow(row: r));
      } else if (!boxed) {
        boxed = true;
        rows.add(_TieBox(eventId: eventId, group: group, pending: pending));
      }
    }
    return rows;
  }
}

class _StateChip extends StatelessWidget {
  const _StateChip({required this.group});

  final GroupResult group;

  /// Text, icon, fill and ink: a tie waits before anything else.
  (String, IconData, Color, Color) _look(
    AppLocalizations l10n,
    ThemeData theme,
    BracketyColors colors,
  ) => switch ((group.state, group.pendingTie)) {
    (_, final PendingTie _) => (
      l10n.resultsStateTie,
      Icons.balance,
      colors.warningContainer,
      colors.onWarningContainer,
    ),
    (GroupState.done, _) => (
      l10n.resultsStateDone,
      Icons.check,
      colors.successContainer,
      colors.onSuccessContainer,
    ),
    (GroupState.live, _) => (
      l10n.resultsStateLive(group.played, group.matches),
      Icons.sports_kabaddi_outlined,
      theme.colorScheme.primaryContainer,
      theme.colorScheme.onPrimaryContainer,
    ),
    (GroupState.todo, _) => (
      l10n.resultsStateTodo,
      Icons.schedule,
      theme.colorScheme.surfaceContainerHighest,
      theme.colorScheme.onSurface,
    ),
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = BracketyColors.of(context);
    final (text, icon, background, foreground) = _look(l10n, theme, colors);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppRadius.s),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.xs,
        children: [
          Icon(icon, size: 16, color: foreground),
          Flexible(
            child: Text(
              text,
              style: theme.textTheme.labelMedium?.copyWith(
                color: foreground,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MedalRow extends StatelessWidget {
  const _MedalRow({required this.row});

  final ResultRow row;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final name = row.teamNumber == null
        ? row.name
        : l10n.teamName(row.teamNumber!);
    final under = [
      if (row.members.isNotEmpty) row.members.join(', '),
      ?row.club,
    ].join('. ');
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        spacing: AppSpacing.m,
        children: [
          PlaceBadge(place: row.place),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (under.isNotEmpty)
                  Text(
                    under,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Where the tied ones stand: who they are, what waits and the action that settles it.
class _TieBox extends StatelessWidget {
  const _TieBox({
    required this.eventId,
    required this.group,
    required this.pending,
  });

  final String eventId;
  final GroupResult group;
  final PendingTie pending;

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
            _action(context, ref, names, tied, place),
          ],
        ),
      ),
    );
  }

  String _text(AppLocalizations l10n, List<String> names, int place) =>
      switch (pending) {
        PendingTie.decide => l10n.resultsTieDecide(_list(l10n, names), place),
        PendingTie.match => l10n.resultsTieMatch(_list(l10n, names), place),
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
    child: switch (pending) {
      PendingTie.decide => FilledButton(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, AppSizes.touchTarget),
        ),
        onPressed: () => _decide(context, ref, names, tied, place),
        child: Text(AppLocalizations.of(context).resultsTieDecideAction(place)),
      ),
      PendingTie.match => TiebreakMatchButton(group: ref),
      PendingTie.matchRunning => const SizedBox.shrink(),
    },
  );

  static String _list(AppLocalizations l10n, List<String> names) =>
      names.length < 2
      ? names.join()
      : l10n.listTwo(names.sublist(0, names.length - 1).join(', '), names.last);

  Future<void> _decide(
    BuildContext context,
    GroupRef ref,
    List<String> names,
    List<ResultRow> tied,
    int place,
  ) => showDialog<void>(
    context: context,
    builder: (dialog) {
      final l10n = AppLocalizations.of(dialog);
      return AlertDialog(
        scrollable: true,
        title: Text(l10n.resultsTieDecideAction(place)),
        content: SizedBox(
          width: 420,
          child: TieOrder(
            group: ref,
            showTitle: false,
            tied: [
              for (final (i, r) in tied.indexed)
                (id: r.competitorId, name: names[i]),
            ],
            onSaved: () => Navigator.of(dialog).pop(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(),
            child: Text(CoreLocalizations.of(dialog).cancel),
          ),
        ],
      );
    },
  );
}
