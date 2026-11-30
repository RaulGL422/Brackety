import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../group_standings/data/group_standings.dart';
import '../../group_standings/state/group_standings_providers.dart';
import '../../match/data/mat_board.dart';
import '../../offline/state/board_providers.dart';

/// «Clasificación» inside the referee's event (TN-3): each group on the mat with its places;
/// a tap opens the group's standings, where a tie is ordered.
class MatStandings extends ConsumerWidget {
  const MatStandings({super.key, required this.eventId, required this.matId});

  final String eventId;
  final String matId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final board = ref.watch(localBoardProvider(matId));
    return AsyncView(
      value: board,
      onRetry: () => ref.invalidate(cachedBoardProvider(matId)),
      data: (board) => Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.readingMaxWidth),
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.l),
            children: [
              if (board.matNumber case final number)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.s),
                  child: Text(
                    l10n.standingsOfMat(number),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              if (board.groups.isEmpty) Text(l10n.matEmpty),
              for (final group in board.groups)
                _GroupCard(eventId: eventId, group: group),
            ],
          ),
        ),
      ),
    );
  }
}

class _GroupCard extends ConsumerWidget {
  const _GroupCard({required this.eventId, required this.group});

  final String eventId;
  final BoardGroup group;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final standings = ref.watch(
      groupStandingsProvider((eventId: eventId, groupId: group.id)),
    );
    final s = standings.value;
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.m),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () =>
            context.push('/events/$eventId/groups/${group.id}/standings'),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.m),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.xs,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${l10n.bandGroup(group.number)} · '
                      '${group.categoryName}',
                      style: text.titleSmall,
                    ),
                  ),
                  if (s != null)
                    Text(
                      s.complete ? l10n.standingsDone : l10n.standingsDraft,
                      style: text.bodySmall,
                    ),
                ],
              ),
              if (s == null && standings.hasError)
                Text(l10n.standingsOffline, style: text.bodySmall),
              if (s != null) ...[
                for (final row in s.rows) _Row(row: row),
                if (s.awaitsReferee)
                  Text(l10n.standingsTieToOrder, style: text.bodyMedium),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.row});

  final StandingsRow row;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final name = row.teamNumber == null
        ? row.name
        : l10n.teamName(row.teamNumber!);
    return Row(
      spacing: AppSpacing.s,
      children: [
        SizedBox(
          width: 36,
          child: Text(
            l10n.standingsPlace(row.place),
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
        Expanded(
          child: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
        Text(l10n.standingsWins(row.wins)),
      ],
    );
  }
}
