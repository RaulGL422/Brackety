import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/status_tag.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../group_standings/state/group_standings_providers.dart';
import '../../group_standings/ui/standings_table.dart';
import '../../match/data/mat_board.dart';
import '../../offline/state/board_providers.dart';

/// «Clasificación» inside the mat manager's event: every group on the mat with its whole table and,
/// when a tie waits for the mat manager, its order right there. Two columns on wide windows.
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
      data: (board) => LayoutBuilder(
        builder: (context, constraints) {
          final two = constraints.maxWidth >= _twoColumnsFrom;
          final width = two
              ? (constraints.maxWidth.clamp(
                          0,
                          AdaptiveScaffold.maxContentWidth,
                        ) -
                        2 * AppSpacing.xl -
                        AppSpacing.l) /
                    2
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
                  Wrap(
                    spacing: AppSpacing.l,
                    runSpacing: AppSpacing.l,
                    children: [
                      for (final group in board.groups)
                        SizedBox(
                          width: width,
                          child: _GroupCard(eventId: eventId, group: group),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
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
    final theme = Theme.of(context);
    final groupRef = (eventId: eventId, groupId: group.id);
    final standings = ref.watch(groupStandingsProvider(groupRef));
    final s = standings.value;
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Card(
      margin: EdgeInsets.zero,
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
