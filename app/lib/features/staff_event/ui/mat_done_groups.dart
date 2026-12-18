import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../group_standings/data/group_standings.dart';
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
          for (final (group, standings) in done) ...[
            ListTile(
              title: Text(
                '${l10n.bandGroup(group.number)}, ${group.categoryName}',
              ),
              subtitle: Text(_podium(l10n, standings.rows)),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.l,
                0,
                AppSpacing.l,
                AppSpacing.m,
              ),
              child: StandingsTable(
                rows: standings.rows,
                onTap: (row) =>
                    pick((eventId: eventId, groupId: group.id), row),
                selectedId: selected,
              ),
            ),
          ],
        ],
      ),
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
