import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/mat_overview.dart';
import '../../events/data/my_event.dart';
import '../../events/state/club_providers.dart';
import '../../events/state/events_providers.dart';
import '../../group_standings/data/group_result.dart';
import '../../group_standings/state/group_standings_providers.dart';
import '../../grouping/state/grouping_providers.dart';
import '../../offline/state/offline_sync.dart';
import '../../phase/data/phase_repository.dart';
import '../../phase/ui/phase_bar.dart';
import 'day_timeline.dart';
import 'live_mat_card.dart';

/// «Directo» (docs/producto/panel-club-rediseno.md, 3): only to watch. The day and its state on top
/// (finishing it at the card's end), when each group plays, what each mat has on now and the last
/// results. Setting the mats up is in «Tapices».
class LiveTab extends ConsumerWidget {
  const LiveTab({super.key, required this.eventId});

  final String eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final provider = matsOverviewProvider(eventId);
    final phase = ref.watch(phaseProvider(eventId)).value;
    if (phase?.state == PhaseState.notStarted) {
      // Before the start there is nothing to watch: on the day, the checklist to start it.
      final date = ref.watch(myEventProvider(eventId)).value?.date;
      final today = DateUtils.dateOnly(ref.watch(deviceClockProvider)());
      final onTheDay = date != null && !DateUtils.dateOnly(date).isAfter(today);
      return ListView(
        children: [
          PhaseBar(eventId: eventId),
          if (!onTheDay)
            Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Text(l10n.liveNotStarted, textAlign: TextAlign.center),
            ),
        ],
      );
    }
    return AsyncView(
      value: ref.watch(provider),
      onRetry: () => ref.invalidate(provider),
      data: (mats) => mats.isEmpty
          ? Center(child: Text(l10n.matsEmpty))
          : _Live(eventId: eventId, mats: mats, phase: phase),
    );
  }
}

class _Live extends ConsumerWidget {
  const _Live({required this.eventId, required this.mats, this.phase});

  final String eventId;
  final List<MatOverview> mats;
  final Phase? phase;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.watch(deviceClockProvider)();
    final inUse = mats.where((m) => !m.isDisabled).toList();
    final ungrouped = _ungrouped(ref, eventId);
    return LayoutBuilder(
      builder: (context, box) {
        final side = box.maxWidth >= 1200;
        final columns = box.maxWidth >= (side ? 1500 : 1100)
            ? 3
            : box.maxWidth >= 700
            ? 2
            : 1;
        // A phone shows each mat's day inside its card, with a row to jump to a mat.
        final phone = columns == 1;
        final keys = {for (final m in mats) m.id: GlobalKey()};
        final grid = _Grid(
          columns: columns,
          children: [
            for (final mat in mats)
              KeyedSubtree(
                key: keys[mat.id],
                child: mat.isDisabled
                    ? _DisabledMatCard(eventId: eventId, mat: mat)
                    : LiveMatCard(
                        eventId: eventId,
                        mat: mat,
                        withForecast: phone,
                      ),
              ),
          ],
        );
        final results = _RecentResults(mats: mats);
        return ListView(
          padding: EdgeInsets.all(
            box.maxWidth >= 900 ? AppSpacing.xl : AppSpacing.l,
          ),
          children: [
            _DayCard(
              eventId: eventId,
              mats: mats,
              ungrouped: ungrouped,
              phase: phase,
            ),
            const SizedBox(height: AppSpacing.l),
            if (phone && mats.length > 1) ...[
              _MatJumps(mats: mats, keys: keys),
              const SizedBox(height: AppSpacing.l),
            ] else if (!phone) ...[
              DayTimeline(mats: inUse, now: now),
              const SizedBox(height: AppSpacing.l),
            ],
            if (side)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: grid),
                  const SizedBox(width: AppSpacing.l),
                  SizedBox(width: 360, child: results),
                ],
              )
            else ...[
              grid,
              const SizedBox(height: AppSpacing.l),
              SharedMatches(eventId: eventId),
              results,
            ],
            if (side) SharedMatches(eventId: eventId),
          ],
        );
      },
    );
  }
}

/// «Tapiz 1 · Tapiz 2…» on a phone: a tap scrolls to that mat's card, its dot says how it is.
class _MatJumps extends StatelessWidget {
  const _MatJumps({required this.mats, required this.keys});

  final List<MatOverview> mats;
  final Map<String, GlobalKey> keys;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = BracketyColors.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Wrap(
      spacing: AppSpacing.s,
      runSpacing: AppSpacing.s,
      children: [
        for (final m in mats)
          ActionChip(
            avatar: Icon(
              Icons.circle,
              size: 10,
              color: m.isDisabled
                  ? scheme.outline
                  : m.matchesInReview > 0 || m.referee == null
                  ? colors.warning
                  : colors.success,
            ),
            label: Text(l10n.matTitle(m.number)),
            onPressed: () {
              final target = keys[m.id]?.currentContext;
              if (target != null) {
                Scrollable.ensureVisible(
                  target,
                  duration: const Duration(milliseconds: 300),
                );
              }
            },
          ),
      ],
    );
  }
}

/// The groups of categories whose matches go to the first free mat: how far each is, by category.
/// Nothing when every group has its mat.
class SharedMatches extends ConsumerWidget {
  const SharedMatches({super.key, required this.eventId});

  final String eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final groups = [
      for (final g
          in ref.watch(groupResultsProvider(eventId)).value ??
              const <GroupResult>[])
        if (g.matNumber == null && g.matches > 0) g,
    ];
    if (groups.isEmpty) return const SizedBox.shrink();
    final left = groups.fold<int>(0, (sum, g) => sum + g.matches - g.played);
    final byCategory = <String, List<GroupResult>>{};
    for (final g in groups) {
      (byCategory[g.categoryName ?? ''] ??= []).add(g);
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.l),
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.l),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.s,
            children: [
              Semantics(
                header: true,
                child: Text(
                  l10n.liveSharedTitle,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                l10n.liveSharedLeft(left),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              Wrap(
                spacing: AppSpacing.xl,
                runSpacing: AppSpacing.m,
                children: [
                  for (final MapEntry(key: name, value: list)
                      in byCategory.entries)
                    ConstrainedBox(
                      constraints: const BoxConstraints(
                        minWidth: 240,
                        maxWidth: 320,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: AppSpacing.xs,
                        children: [
                          Text(
                            name,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          for (final g in list) _SharedRow(group: g),
                        ],
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SharedRow extends StatelessWidget {
  const _SharedRow({required this.group});

  final GroupResult group;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final done = group.state == GroupState.done;
    final progress = done
        ? l10n.resultsStateDone
        : l10n.liveOf(group.played, group.matches);
    return MergeSemantics(
      child: Row(
        spacing: AppSpacing.m,
        children: [
          SizedBox(
            width: 80,
            child: Text(l10n.resultsGroup(group.groupNumber)),
          ),
          Expanded(
            child: ExcludeSemantics(
              child: LinearProgressIndicator(
                value: group.played / group.matches,
                minHeight: 6,
                color: done ? BracketyColors.of(context).success : null,
                borderRadius: BorderRadius.circular(AppRadius.s),
              ),
            ),
          ),
          SizedBox(width: 72, child: Text(progress, textAlign: TextAlign.end)),
        ],
      ),
    );
  }
}

/// Students without a group, only for who may make groups: a number, not a task for the club (Raul,
/// 2026-12-06). Null for the rest.
int? _ungrouped(WidgetRef ref, String eventId) {
  final me = ref.watch(myEventProvider(eventId)).value;
  if (!(me?.can(EventPermission.groups) ?? false)) return null;
  final categories = ref.watch(categoriesProvider(eventId)).value;
  if (categories == null) return null;
  final individual = categories.where((c) => !c.isTeam);
  return individual.fold<int>(0, (sum, c) => sum + c.participants - c.grouped);
}

class _Grid extends StatelessWidget {
  const _Grid({required this.columns, required this.children});

  final int columns;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final width = (box.maxWidth - AppSpacing.l * (columns - 1)) / columns;
      return Wrap(
        spacing: AppSpacing.l,
        runSpacing: AppSpacing.l,
        children: [
          for (final child in children) SizedBox(width: width, child: child),
        ],
      );
    },
  );
}

/// The day: its state and since when, matches disputed of all, the expected end and the mats in
/// use; finishing it (or reopening it) closes the card, away from what is touched often.
class _DayCard extends ConsumerWidget {
  const _DayCard({
    required this.eventId,
    required this.mats,
    required this.ungrouped,
    required this.phase,
  });

  final String eventId;
  final List<MatOverview> mats;
  final int? ungrouped;
  final Phase? phase;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final time = DateFormat.Hm(Localizations.localeOf(context).toLanguageTag());
    final me = ref.watch(myEventProvider(eventId)).value;
    final played = mats.fold(0, (sum, m) => sum + m.played);
    final total = mats.fold(0, (sum, m) => sum + m.total);
    final busy = mats.where(
      (m) => !m.isDisabled && (m.matchInProgress || m.pendingMatches > 0),
    );
    final end = busy.isEmpty
        ? null
        : busy
              .map((m) => m.estimatedEnd)
              .reduce((a, b) => a.isAfter(b) ? a : b);
    final enabled = mats.where((m) => !m.isDisabled).length;
    final stats = [
      (l10n.livePlayed, l10n.liveOf(played, total)),
      (l10n.liveEnd, end == null ? '–' : time.format(end)),
      (l10n.liveMatsInUse, l10n.liveOf(busy.length, enabled)),
      if (ungrouped case final count?) (l10n.liveUngrouped, '$count'),
    ];
    final finished = phase?.state == PhaseState.finished;
    final competition = me?.isCompetition ?? false;
    final status = switch (phase) {
      Phase(state: PhaseState.finished, :final finishedAt?) =>
        l10n.liveFinishedAt(time.format(finishedAt)),
      Phase(state: PhaseState.finished) =>
        competition ? l10n.competitionFinished : l10n.phaseFinished,
      Phase(:final startedAt?) => l10n.liveStartedAt(time.format(startedAt)),
      _ => competition ? l10n.competitionInProgress : l10n.phaseInProgress,
    };
    final canFinish =
        !finished && (me?.can(EventPermission.phase) ?? false) && phase != null;
    final canReopen = finished && (me?.isClub ?? false);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.l),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            MergeSemantics(
              child: Row(
                children: [
                  Icon(
                    finished ? Icons.lock_outline : Icons.sensors,
                    size: 20,
                    color: finished
                        ? theme.colorScheme.onSurfaceVariant
                        : BracketyColors.of(context).action,
                  ),
                  const SizedBox(width: AppSpacing.s),
                  Expanded(
                    child: Text(
                      status,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.m),
            Wrap(
              spacing: AppSpacing.xxl,
              runSpacing: AppSpacing.m,
              children: [
                for (final (label, value) in stats)
                  _Stat(label: label, value: value),
              ],
            ),
            if (total > 0) ...[
              const SizedBox(height: AppSpacing.m),
              ExcludeSemantics(
                child: LinearProgressIndicator(
                  value: played / total,
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(AppRadius.s),
                ),
              ),
            ],
            if (canFinish || canReopen) ...[
              const SizedBox(height: AppSpacing.s),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton.icon(
                  style: TextButton.styleFrom(
                    minimumSize: const Size(0, AppSizes.touchTarget),
                  ),
                  icon: Icon(canFinish ? Icons.flag_outlined : Icons.lock_open),
                  label: Text(
                    canFinish
                        ? (competition
                              ? l10n.competitionFinish
                              : l10n.phaseFinish)
                        : (competition
                              ? l10n.competitionReopen
                              : l10n.phaseReopen),
                  ),
                  onPressed: () => canFinish
                      ? finishPhase(context, ref, eventId, phase!)
                      : reopenPhase(context, ref, eventId),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          Text(value, style: theme.textTheme.headlineMedium),
        ],
      ),
    );
  }
}

/// The last matches finished on any mat, the latest first: when, where, who won and how long it ran.
class _RecentResults extends StatelessWidget {
  const _RecentResults({required this.mats});

  final List<MatOverview> mats;

  static const _shown = 8;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final results = [
      for (final m in mats)
        for (final r in m.recent) (mat: m.number, result: r),
    ]..sort((a, b) => b.result.finishedAt.compareTo(a.result.finishedAt));
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.l),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.l),
              child: Semantics(
                header: true,
                child: Text(
                  l10n.liveRecentTitle,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.s),
            if (results.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.l),
                child: Text(
                  l10n.liveRecentEmpty,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            for (final (i, r) in results.take(_shown).indexed) ...[
              if (i > 0) const Divider(height: 1),
              _ResultRow(mat: r.mat, result: r.result),
            ],
          ],
        ),
      ),
    );
  }
}

class _ResultRow extends StatelessWidget {
  const _ResultRow({required this.mat, required this.result});

  final int mat;
  final MatResult result;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final time = DateFormat.Hm(Localizations.localeOf(context).toLanguageTag());
    final m = result.match;
    final redWon = result.winner == CompetitorSide.red;
    final (winner, loser, high, low) = redWon || result.winner == null
        ? (m.red, m.blue, m.redScore, m.blueScore)
        : (m.blue, m.red, m.blueScore, m.redScore);
    final length =
        '${result.length.inMinutes}:${(result.length.inSeconds % 60).toString().padLeft(2, '0')}';
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.l,
          vertical: AppSpacing.s,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 56,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    time.format(result.finishedAt),
                    style: theme.textTheme.labelLarge,
                  ),
                  Text(l10n.matShort(mat), style: muted),
                ],
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    result.winner == null
                        ? l10n.liveResultDraw(winner, loser)
                        : winner,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (result.winner != null)
                    Text(l10n.liveResultBeat(loser), style: muted),
                  Text(l10n.liveResultLength(length), style: muted),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.s),
            Text(
              '$high–$low',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Out of use: since when and whose it was; it is put back in «Tapices».
class _DisabledMatCard extends StatelessWidget {
  const _DisabledMatCard({required this.eventId, required this.mat});

  final String eventId;
  final MatOverview mat;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final time = DateFormat.Hm(Localizations.localeOf(context).toLanguageTag());
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: EdgeInsets.zero,
      color: scheme.surfaceContainerHighest,
      child: ListTile(
        textColor: scheme.onSurfaceVariant,
        iconColor: scheme.onSurfaceVariant,
        leading: const Icon(Icons.block),
        title: Text('${l10n.matTitle(mat.number)}, ${l10n.matDisabled}'),
        subtitle: Text(l10n.matDisabledSince(time.format(mat.disabledAt!))),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.replace('/events/$eventId/club/control'),
      ),
    );
  }
}
