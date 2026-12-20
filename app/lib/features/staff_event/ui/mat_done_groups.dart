import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

import '../../../core/status_tag.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../group_standings/data/group_standings.dart';
import '../../group_standings/ui/group_sheet.dart';
import '../../group_standings/ui/standings_table.dart';
import '../../match/data/mat_board.dart';

/// Opens a student's warnings and notes.
typedef OnPick = void Function(GroupRef group, StandingsRow row);

/// Nothing left to play or decide on the mat.
class MatAllDone extends StatelessWidget {
  const MatAllDone({super.key, required this.matNumber});

  final int matNumber;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.xs,
      children: [
        Text(l10n.standingsAllDone(matNumber), style: text.titleLarge),
        Text(l10n.standingsAllDoneBody),
      ],
    );
  }
}

/// The finished groups, folded: each one a line with its podium, then its table to open a student.
class MatDoneGroups extends StatelessWidget {
  const MatDoneGroups({
    super.key,
    required this.eventId,
    required this.done,
    required this.pick,
    required this.selected,
  });

  final String eventId;
  final List<(BoardGroup, GroupStandings)> done;
  final OnPick pick;
  final String? selected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        shape: const Border(),
        collapsedShape: const Border(),
        minTileHeight: AppSizes.touchTarget + AppSpacing.s,
        title: Text(
          l10n.standingsDoneTitle(done.length),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        children: [
          for (final (group, standings) in done)
            _DoneGroup(
              eventId: eventId,
              group: group,
              standings: standings,
              onTap: (row) => pick((eventId: eventId, groupId: group.id), row),
              selected: selected,
            ),
        ],
      ),
    );
  }
}

/// A finished group: its podium in a line, its whole table when opened (Raul, 2026-12-18).
class _DoneGroup extends StatelessWidget {
  const _DoneGroup({
    required this.eventId,
    required this.group,
    required this.standings,
    required this.onTap,
    required this.selected,
  });

  final String eventId;
  final BoardGroup group;
  final GroupStandings standings;
  final ValueChanged<StandingsRow> onTap;
  final String? selected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final line = Border(top: BorderSide(color: Theme.of(context).dividerColor));
    return ExpansionTile(
      shape: line,
      collapsedShape: line,
      minTileHeight: AppSizes.touchTarget + AppSpacing.s,
      childrenPadding: const EdgeInsets.fromLTRB(
        AppSpacing.l,
        0,
        AppSpacing.l,
        AppSpacing.l,
      ),
      title: Wrap(
        spacing: AppSpacing.s,
        runSpacing: AppSpacing.xs,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text('${l10n.bandGroup(group.number)}, ${group.categoryName}'),
          const MatGroupState(done: true),
        ],
      ),
      subtitle: Text(_podium(l10n, standings.rows)),
      children: [
        StandingsTable(
          eventId: eventId,
          rows: standings.rows,
          onTap: onTap,
          selectedId: selected,
        ),
        GroupRemarksList(
          group: (eventId: eventId, groupId: group.id),
          standings: standings,
          folded: true,
        ),
      ],
    );
  }
}

/// Provisional or final, with its icon and word.
class MatGroupState extends StatelessWidget {
  const MatGroupState({super.key, required this.done});

  final bool done;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = BracketyColors.of(context);
    final (fill, ink) = done
        ? (colors.successContainer, colors.onSuccessContainer)
        : (theme.colorScheme.surfaceContainerHigh, theme.colorScheme.onSurface);
    return StatusTag(
      icon: done ? Icons.check_circle_outline : Icons.hourglass_bottom,
      label: done ? l10n.standingsDone : l10n.standingsDraft,
      fill: fill,
      ink: ink,
    );
  }
}

/// «1.º Ana · 2.º Bea · 3.º Carla y Dani»: those level share their place.
String _podium(AppLocalizations l10n, List<StandingsRow> rows) => [
  for (final place in [1, 2, 3])
    if ([
          for (final r in rows)
            if (r.place == place) r.name,
        ]
        case [...final first, final last])
      '${l10n.standingsPlace(place)} '
          '${first.isEmpty ? last : l10n.legalListAnd(first.join(', '), last)}',
].join(' · ');
