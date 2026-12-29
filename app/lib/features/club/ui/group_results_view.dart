import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/event_settings.dart';
import '../../events/data/podium_rules.dart';
import '../../events/state/club_providers.dart';
import '../../events/state/events_providers.dart';
import '../../group_standings/data/group_result.dart';
import '../../group_standings/state/group_remarks.dart';
import '../../group_standings/state/group_standings_providers.dart';
import 'group_result_card.dart';
import 'group_results_parts.dart';
import 'podium_fields.dart';

/// «Resultados», por grupos: one category at a time, each group with its medals so far, how far
/// it is and, once over, the tie that waits and the way to settle it. A group opens its sheet
/// (`GroupSheet`): beside the list on a wide window, on its own page otherwise. The medal table
/// sees only the medals.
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

  /// The group whose sheet is open beside the list.
  String? _open;

  static const _sideBySide = 1100.0;
  static const _sheetWidth = 460.0;

  void _openGroup(GroupResult group, {required bool wide}) {
    if (wide) {
      setState(() => _open = group.groupId);
    } else {
      context.push(
        '/events/${widget.eventId}/groups/${group.groupId}/standings',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final provider = groupResultsProvider(widget.eventId);
    final settings = ref.watch(eventSettingsProvider(widget.eventId)).value;
    return AsyncView(
      value: ref.watch(provider),
      onRetry: () => ref.invalidate(provider),
      data: (groups) {
        if (groups.isEmpty) return _empty();
        final categories = <String, String>{
          for (final g in groups) g.categoryId: g.categoryName ?? '',
        };
        final searching = widget.query.isNotEmpty;
        final category = _shownCategory(groups, categories);
        final shown = [
          for (final g in groups)
            if (searching ? _found(g) : g.categoryId == category) g,
        ];
        final podiumsOnly = ref.watch(seesOnlyPodiumsProvider(widget.eventId));
        final manages = ref.watch(canRemarkProvider(widget.eventId));
        return LayoutBuilder(
          builder: (context, box) {
            final wide = box.maxWidth >= _sideBySide;
            final open = wide
                ? groups.where((g) => g.groupId == _open).firstOrNull
                : null;
            final list = _list(
              context,
              l10n,
              settings,
              groups,
              categories,
              category,
              shown,
              searching: searching,
              card: (g) => GroupResultCard(
                eventId: widget.eventId,
                group: g,
                withCategory: searching,
                onOpen: podiumsOnly ? null : () => _openGroup(g, wide: wide),
                selected: g.groupId == open?.groupId,
                numbers: !podiumsOnly,
                manages: manages,
              ),
            );
            return open == null ? list : _beside(list, open);
          },
        );
      },
    );
  }

  Widget _empty() => NoGroupsYet(
    eventId: widget.eventId,
    pad: widget.pad,
    makesGroups:
        ref.watch(myEventProvider(widget.eventId)).value?.clubChanges ?? false,
  );

  Widget _beside(Widget list, GroupResult open) => Row(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Expanded(child: list),
      const VerticalDivider(width: 1),
      SizedBox(
        width: _sheetWidth,
        child: GroupSidePanel(
          eventId: widget.eventId,
          group: open,
          onClose: () => setState(() => _open = null),
        ),
      ),
    ],
  );

  Widget _list(
    BuildContext context,
    AppLocalizations l10n,
    EventSettings? settings,
    List<GroupResult> groups,
    Map<String, String> categories,
    String category,
    List<GroupResult> shown, {
    required bool searching,
    required Widget Function(GroupResult) card,
  }) => ListView(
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
        _CardGrid(children: [for (final g in shown) card(g)]),
    ],
  );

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
