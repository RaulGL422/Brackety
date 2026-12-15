import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/mat_overview.dart';
import '../../group_standings/data/group_result.dart';
import '../../group_standings/state/group_standings_providers.dart';
import 'live_mat_ties.dart';

/// «Tapiz 1 · Tapiz 2…» on a phone: a tap scrolls to that mat's card, its dot says how it is.
class MatJumps extends ConsumerWidget {
  const MatJumps({
    super.key,
    required this.eventId,
    required this.mats,
    required this.keys,
  });

  final String eventId;
  final List<MatOverview> mats;
  final Map<String, GlobalKey> keys;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = BracketyColors.of(context);
    bool tie(MatOverview m) => ref
        .watch(liveTiesProvider((eventId: eventId, mat: m.number)))
        .isNotEmpty;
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
                  : m.matchesInReview > 0 || m.matManager == null || tie(m)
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
            crossAxisAlignment: CrossAxisAlignment.start,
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
                    _SharedCategory(name: name, groups: list),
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

class _SharedCategory extends StatelessWidget {
  const _SharedCategory({required this.name, required this.groups});

  final String name;
  final List<GroupResult> groups;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(minWidth: 240, maxWidth: 320),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.xs,
      children: [
        Text(
          name,
          style: Theme.of(context).textTheme.titleSmall
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        for (final g in groups) _SharedRow(group: g),
      ],
    ),
  );
}
