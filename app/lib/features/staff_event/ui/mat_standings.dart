import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/status_tag.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../group_standings/data/group_standings.dart';
import '../../group_standings/state/group_standings_providers.dart';
import '../../group_standings/ui/standings_table.dart';
import '../../match/data/mat_board.dart';
import '../../offline/state/board_providers.dart';

/// «Clasificación» inside the mat manager's event (Raul, 2026-12-10): first the groups whose tie
/// waits for the mat manager, with its order right there; then those in play with their whole
/// table; the finished ones at the end, always folded, one line each with its podium. Two columns
/// on wide windows.
class MatStandings extends ConsumerWidget {
  const MatStandings({super.key, required this.eventId, required this.matId});

  final String eventId;
  final String matId;

  /// From here two groups go side by side.
  static const _twoColumnsFrom = 840.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final board = ref.watch(localBoardProvider(matId));
    return AsyncView(
      value: board,
      onRetry: () => ref.invalidate(cachedBoardProvider(matId)),
      data: (board) {
        final (:ties, :playing, :done) = _sort(ref, board);
        return LayoutBuilder(
          builder: (context, constraints) {
            final two = constraints.maxWidth >= _twoColumnsFrom;
            final width = two
                ? _columnWidth(constraints.maxWidth)
                : double.infinity;
            return Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: two
                      ? AdaptiveScaffold.maxContentWidth
                      : AppSizes.readingMaxWidth,
                ),
                child: ListView(
                  padding: EdgeInsets.all(two ? AppSpacing.xl : AppSpacing.l),
                  children: [
                    if (board.groups.isEmpty) Text(l10n.matEmpty),
                    if (ties.isNotEmpty) ...[
                      _Heading(l10n.standingsTiesTitle(ties.length)),
                      _Cards(
                        eventId: eventId,
                        groups: ties,
                        width: width,
                        tie: true,
                      ),
                    ],
                    if (playing.isNotEmpty) ...[
                      _Heading(l10n.standingsInPlayTitle(playing.length)),
                      _Cards(eventId: eventId, groups: playing, width: width),
                    ],
                    if (done.isNotEmpty) ...[
                      if (ties.isEmpty && playing.isEmpty)
                        _AllDone(matNumber: board.matNumber),
                      const SizedBox(height: AppSpacing.l),
                      _DoneGroups(done: done),
                    ],
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  /// Half the content, less the gaps, for two groups side by side.
  static double _columnWidth(double width) =>
      (width.clamp(0, AdaptiveScaffold.maxContentWidth) -
          2 * AppSpacing.xl -
          AppSpacing.l) /
      2;

  /// Each group by how its standings stand: a tie to decide, in play (or still loading) or done.
  ({
    List<BoardGroup> ties,
    List<BoardGroup> playing,
    List<(BoardGroup, GroupStandings)> done,
  })
  _sort(WidgetRef ref, MatBoard board) {
    final ties = <BoardGroup>[];
    final playing = <BoardGroup>[];
    final done = <(BoardGroup, GroupStandings)>[];
    for (final g in board.groups) {
      final s = ref
          .watch(groupStandingsProvider((eventId: eventId, groupId: g.id)))
          .value;
      if (s?.pendingTie != null) {
        ties.add(g);
      } else if (s != null && s.complete) {
        done.add((g, s));
      } else {
        playing.add(g);
      }
    }
    return (ties: ties, playing: playing, done: done);
  }
}

class _Cards extends StatelessWidget {
  const _Cards({
    required this.eventId,
    required this.groups,
    required this.width,
    this.tie = false,
  });

  final String eventId;
  final List<BoardGroup> groups;
  final double width;
  final bool tie;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: AppSpacing.l,
    runSpacing: AppSpacing.l,
    children: [
      for (final group in groups)
        SizedBox(
          width: width,
          child: _GroupCard(eventId: eventId, group: group, tie: tie),
        ),
    ],
  );
}

class _GroupCard extends ConsumerWidget {
  const _GroupCard({
    required this.eventId,
    required this.group,
    required this.tie,
  });

  final String eventId;
  final BoardGroup group;
  final bool tie;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final groupRef = (eventId: eventId, groupId: group.id);
    final standings = ref.watch(groupStandingsProvider(groupRef));
    final s = standings.value;
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Card(
      margin: EdgeInsets.zero,
      shape: tie ? _tieFrame(context) : null,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.l),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.m,
          children: [
            Row(
              spacing: AppSpacing.m,
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.bandGroup(group.number),
                          style: theme.textTheme.titleLarge,
                        ),
                        Text(group.categoryName, style: muted),
                      ],
                    ),
                  ),
                ),
                if (s != null) _State(done: s.complete),
              ],
            ),
            if (s == null && standings.hasError)
              Text(l10n.standingsOffline, style: muted),
            if (s == null && standings.isLoading)
              const Center(child: CircularProgressIndicator()),
            if (s != null) ...[
              if (!s.complete && s.tied.isNotEmpty)
                Text(l10n.standingsTieLater, style: muted),
              StandingsTable(rows: s.rows),
              if (s.pendingTie != null) ...[
                const Divider(),
                PendingTieBlock(group: groupRef, standings: s),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

/// Provisional or final, with its icon and word.
class _State extends StatelessWidget {
  const _State({required this.done});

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

/// The tie, framed in amber: it holds the group's medals.
ShapeBorder _tieFrame(BuildContext context) => RoundedRectangleBorder(
  borderRadius: BorderRadius.circular(AppRadius.m),
  side: BorderSide(color: BracketyColors.of(context).warning, width: 3),
);

class _Heading extends StatelessWidget {
  const _Heading(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.l, bottom: AppSpacing.m),
    child: Semantics(
      header: true,
      child: Text(title, style: Theme.of(context).textTheme.titleMedium),
    ),
  );
}

/// Nothing left to play or decide on the mat.
class _AllDone extends StatelessWidget {
  const _AllDone({required this.matNumber});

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

/// The finished groups, folded: each one a line with its podium.
class _DoneGroups extends StatelessWidget {
  const _DoneGroups({required this.done});

  final List<(BoardGroup, GroupStandings)> done;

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
            _DoneGroup(group: group, standings: standings),
        ],
      ),
    );
  }
}

/// A finished group: its podium in a line, its whole table when opened (Raul, 2026-12-18).
class _DoneGroup extends StatelessWidget {
  const _DoneGroup({required this.group, required this.standings});

  final BoardGroup group;
  final GroupStandings standings;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ExpansionTile(
      shape: Border(top: BorderSide(color: Theme.of(context).dividerColor)),
      collapsedShape: Border(
        top: BorderSide(color: Theme.of(context).dividerColor),
      ),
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
          const _State(done: true),
        ],
      ),
      subtitle: Text(_podium(l10n, standings.rows)),
      children: [StandingsTable(rows: standings.rows)],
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
