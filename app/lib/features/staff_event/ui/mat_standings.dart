import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/status_tag.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/my_event.dart';
import '../../events/state/events_providers.dart';
import '../../group_standings/data/group_standings.dart';
import '../../group_standings/state/group_standings_providers.dart';
import '../../group_standings/ui/standings_table.dart';
import '../../group_standings/ui/student_remarks.dart';
import '../../group_standings/ui/student_remarks_parts.dart';
import '../../match/data/mat_board.dart';
import '../../offline/state/board_providers.dart';
import 'mat_done_groups.dart';

/// «Clasificación» inside the mat manager's event (Raul, 2026-12-10): first the groups whose tie
/// waits for the mat manager, with its order right there; then those in play with their whole
/// table; the finished ones at the end, always folded, one line each with its podium. Two columns
/// on wide windows. A student tapped opens their warnings and notes (Raul, 2026-12-18): beside the
/// tables on wide windows, from below on narrow ones.
class MatStandings extends ConsumerStatefulWidget {
  const MatStandings({super.key, required this.eventId, required this.matId});

  final String eventId;
  final String matId;

  /// From here two groups go side by side.
  static const _twoColumnsFrom = 840.0;

  /// From here the student's card sits beside the tables.
  static const _panelFrom = 1100.0;
  static const _panelWidth = 440.0;

  @override
  ConsumerState<MatStandings> createState() => _MatStandingsState();
}

class _MatStandingsState extends ConsumerState<MatStandings> {
  /// The student open beside the tables.
  ({GroupRef group, String competitorId})? _open;

  String get eventId => widget.eventId;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final panel = constraints.maxWidth >= MatStandings._panelFrom;
        final permissions = ref.watch(myPermissionsProvider(eventId));
        final canEdit =
            permissions.contains(EventPermission.control) ||
            permissions.contains(EventPermission.ownMat);
        void pick(GroupRef group, StandingsRow row) => panel
            ? setState(
                () => _open = (group: group, competitorId: row.competitorId),
              )
            : showStudentRemarks(
                context,
                group: group,
                competitorId: row.competitorId,
                canEdit: canEdit,
              );
        final open = panel ? _open : null;
        final list = _list(context, pick, open?.competitorId);
        if (open == null) return list;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: list),
            const VerticalDivider(width: 1),
            SizedBox(
              width: MatStandings._panelWidth,
              child: StudentRemarks(
                key: ValueKey(open.competitorId),
                group: open.group,
                competitorId: open.competitorId,
                canEdit: canEdit,
                onClose: () => setState(() => _open = null),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _list(BuildContext context, OnPick pick, String? selected) {
    final l10n = AppLocalizations.of(context);
    final board = ref.watch(localBoardProvider(widget.matId));
    return AsyncView(
      value: board,
      onRetry: () => ref.invalidate(cachedBoardProvider(widget.matId)),
      data: (board) {
        final (:ties, :playing, :done) = _sort(board);
        return LayoutBuilder(
          builder: (context, constraints) {
            final two = constraints.maxWidth >= MatStandings._twoColumnsFrom;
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
                    if (board.groups.isNotEmpty) ...[
                      Text(l10n.standingsTapHint),
                      const SizedBox(height: AppSpacing.s),
                      const RemarksLegend(),
                    ],
                    if (ties.isNotEmpty) ...[
                      _Heading(l10n.standingsTiesTitle(ties.length)),
                      _Cards(
                        eventId: eventId,
                        groups: ties,
                        width: width,
                        pick: pick,
                        selected: selected,
                        tie: true,
                      ),
                    ],
                    if (playing.isNotEmpty) ...[
                      _Heading(l10n.standingsInPlayTitle(playing.length)),
                      _Cards(
                        eventId: eventId,
                        groups: playing,
                        width: width,
                        pick: pick,
                        selected: selected,
                      ),
                    ],
                    if (done.isNotEmpty) ...[
                      if (ties.isEmpty && playing.isEmpty)
                        MatAllDone(matNumber: board.matNumber),
                      const SizedBox(height: AppSpacing.l),
                      MatDoneGroups(
                        eventId: eventId,
                        done: done,
                        pick: pick,
                        selected: selected,
                      ),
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
  double _columnWidth(double width) =>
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
  _sort(MatBoard board) {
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
    required this.pick,
    required this.selected,
    this.tie = false,
  });

  final String eventId;
  final List<BoardGroup> groups;
  final double width;
  final OnPick pick;
  final String? selected;
  final bool tie;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: AppSpacing.l,
    runSpacing: AppSpacing.l,
    children: [
      for (final group in groups)
        SizedBox(
          width: width,
          child: _GroupCard(
            eventId: eventId,
            group: group,
            pick: pick,
            selected: selected,
            tie: tie,
          ),
        ),
    ],
  );
}

class _GroupCard extends ConsumerWidget {
  const _GroupCard({
    required this.eventId,
    required this.group,
    required this.pick,
    required this.selected,
    required this.tie,
  });

  final String eventId;
  final BoardGroup group;
  final OnPick pick;
  final String? selected;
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
              StandingsTable(
                rows: s.rows,
                onTap: (row) => pick(groupRef, row),
                selectedId: selected,
              ),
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
