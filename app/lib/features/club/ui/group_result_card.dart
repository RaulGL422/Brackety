import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

import '../../../core/medal.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../group_standings/data/group_result.dart';
import '../../group_standings/data/group_standings.dart';
import 'group_result_parts.dart';

class GroupResultCard extends StatelessWidget {
  const GroupResultCard({
    super.key,
    required this.eventId,
    required this.group,
    required this.withCategory,
    this.onOpen,
    this.selected = false,
    this.numbers = true,
    this.manages = true,
  });

  final String eventId;
  final GroupResult group;

  /// In a search, whose category it is.
  final bool withCategory;

  /// Opens the group's sheet; null for the medal table, who sees only the medals.
  final VoidCallback? onOpen;

  /// Its sheet is the one open beside the list.
  final bool selected;

  /// Each medal's points and warnings, and the group's warnings.
  final bool numbers;

  /// Settles a tie that waits: the club and the mat managers.
  final bool manages;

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
          color: selected
              ? colors.action
              : pending != null
              ? colors.warning
              : theme.colorScheme.outlineVariant,
          width: selected || pending != null ? 2 : 1,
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
            if (onOpen != null) _footer(context, l10n),
          ],
        ),
      ),
    );
  }

  /// How many warnings the group has, and the way into its sheet.
  Widget _footer(BuildContext context, AppLocalizations l10n) {
    final theme = Theme.of(context);
    final warnings = group.rows.fold(0, (sum, r) => sum + r.warnings);
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.s),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AppSpacing.s,
        children: [
          if (numbers && group.state != GroupState.todo)
            Text(
              l10n.resultsGroupWarnings(warnings),
              style: theme.textTheme.bodySmall?.copyWith(
                color: warnings > 0
                    ? BracketyColors.of(context).warning
                    : theme.colorScheme.onSurfaceVariant,
                fontWeight: warnings > 0 ? FontWeight.w700 : null,
              ),
            ),
          TextButton.icon(
            style: TextButton.styleFrom(
              minimumSize: const Size(0, AppSizes.touchTarget),
            ),
            onPressed: onOpen,
            icon: const Icon(Icons.leaderboard_outlined),
            label: Text(l10n.resultsOpenGroup),
          ),
        ],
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
        rows.add(_MedalRow(row: r, numbers: numbers));
      } else if (!boxed) {
        boxed = true;
        rows.add(
          GroupTieBox(
            eventId: eventId,
            group: group,
            pending: pending,
            manages: manages,
          ),
        );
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
  const _MedalRow({required this.row, required this.numbers});

  final ResultRow row;
  final bool numbers;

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
          if (numbers) MedalNumbers(row: row),
        ],
      ),
    );
  }
}
