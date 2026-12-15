import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/podium_rules.dart';
import '../../events/state/club_providers.dart';
import '../../group_standings/data/group_result.dart';
import '../../group_standings/state/group_standings_providers.dart';
import 'group_result_card.dart';
import 'podium_fields.dart';

/// «Resultados», por grupos: one category at a time, each group with its medals so far, how far
/// it is and, once over, the tie that waits and the way to settle it.
class GroupResultsView extends ConsumerStatefulWidget {
  const GroupResultsView({
    super.key,
    required this.eventId,
    required this.query,
    required this.pad,
  });

  final String eventId;

  /// Lower case; empty shows every group of the category.
  final String query;
  final double pad;

  @override
  ConsumerState<GroupResultsView> createState() => _GroupResultsViewState();
}

class _GroupResultsViewState extends ConsumerState<GroupResultsView> {
  String? _category;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final provider = groupResultsProvider(widget.eventId);
    final settings = ref.watch(eventSettingsProvider(widget.eventId)).value;
    return AsyncView(
      value: ref.watch(provider),
      onRetry: () => ref.invalidate(provider),
      data: (groups) {
        if (groups.isEmpty) {
          return _NoGroups(eventId: widget.eventId, pad: widget.pad);
        }
        final categories = <String, String>{
          for (final g in groups) g.categoryId: g.categoryName ?? '',
        };
        final searching = widget.query.isNotEmpty;
        final category = _shownCategory(groups, categories);
        final shown = [
          for (final g in groups)
            if (searching ? _found(g) : g.categoryId == category) g,
        ];
        return ListView(
          padding: EdgeInsets.all(widget.pad),
          children: [
            if (!searching && categories.length > 1)
              _CategoryChips(
                categories: categories,
                selected: category,
                onSelected: (id) => setState(() => _category = id),
              ),
            if (!searching)
              _CategoryHeading(
                name: categories[category]!,
                groups: [
                  for (final g in groups)
                    if (g.categoryId == category) g,
                ],
                rules: settings?.podiumOf(category),
              ),
            if (shown.isEmpty)
              Padding(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Text(l10n.resultsNoMatch, textAlign: TextAlign.center),
              )
            else
              _CardGrid(
                children: [
                  for (final g in shown)
                    GroupResultCard(
                      eventId: widget.eventId,
                      group: g,
                      withCategory: searching,
                    ),
                ],
              ),
          ],
        );
      },
    );
  }

  /// The one chosen, else the first with a tie to settle, else the first.
  String _shownCategory(
    List<GroupResult> groups,
    Map<String, String> categories,
  ) => categories.containsKey(_category)
      ? _category!
      : (groups.where((g) => g.pendingTie != null).firstOrNull ?? groups.first)
            .categoryId;

  bool _found(GroupResult group) =>
      group.rows.any((r) => _matches(r, widget.query));

  static bool _matches(ResultRow row, String query) =>
      row.name.toLowerCase().contains(query) ||
      row.members.any((m) => m.toLowerCase().contains(query));
}

class _CategoryHeading extends StatelessWidget {
  const _CategoryHeading({
    required this.name,
    required this.groups,
    required this.rules,
  });

  final String name;
  final List<GroupResult> groups;
  final PodiumRules? rules;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final done = groups.where((g) => g.state == GroupState.done).length;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.m),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AppSpacing.m,
        runSpacing: AppSpacing.xs,
        children: [
          Semantics(
            header: true,
            child: Text(
              name,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Text(
            rules == null
                ? l10n.resultsGroupsDone(done, groups.length)
                : l10n.resultsGroupsDonePodium(
                    done,
                    groups.length,
                    podiumSummary(l10n, rules!),
                  ),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryChips extends StatelessWidget {
  const _CategoryChips({
    required this.categories,
    required this.selected,
    required this.onSelected,
  });

  /// Id and name.
  final Map<String, String> categories;
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.l),
    child: Wrap(
      spacing: AppSpacing.s,
      runSpacing: AppSpacing.s,
      children: [
        for (final MapEntry(key: id, value: name) in categories.entries)
          ChoiceChip(
            label: Text(name),
            selected: id == selected,
            onSelected: (_) => onSelected(id),
          ),
      ],
    ),
  );
}

/// Up to three columns of cards, as many as fit at 380 each.
class _CardGrid extends StatelessWidget {
  const _CardGrid({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final columns = (box.maxWidth / 380).floor().clamp(1, 3);
      final each = (box.maxWidth - (columns - 1) * AppSpacing.l) / columns;
      return Wrap(
        spacing: AppSpacing.l,
        runSpacing: AppSpacing.l,
        children: [for (final c in children) SizedBox(width: each, child: c)],
      );
    },
  );
}

/// Before any group: what fills this tab, and where groups are made.
class _NoGroups extends StatelessWidget {
  const _NoGroups({required this.eventId, required this.pad});

  final String eventId;
  final double pad;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: EdgeInsets.all(pad),
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.l,
            vertical: AppSpacing.xxl,
          ),
          child: Column(
            spacing: AppSpacing.m,
            children: [
              CircleAvatar(
                radius: 36,
                backgroundColor: theme.colorScheme.surfaceContainerHighest,
                child: Icon(
                  Icons.grid_view,
                  size: 32,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              Semantics(
                header: true,
                child: Text(
                  l10n.resultsNoGroupsTitle,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: Text(
                  l10n.resultsNoGroupsBody,
                  textAlign: TextAlign.center,
                ),
              ),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, AppSizes.touchTarget),
                ),
                icon: const Icon(Icons.grid_view),
                label: Text(l10n.resultsNoGroupsAction),
                onPressed: () => context.push('/events/$eventId/categories'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
