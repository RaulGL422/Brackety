import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/medal.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/podium_rules.dart';
import '../../events/state/club_providers.dart';
import '../../group_standings/data/group_result.dart';
import '../../group_standings/data/group_standings.dart';
import '../../group_standings/state/group_standings_providers.dart';
import '../../group_standings/ui/standings_table.dart';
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
        // A search looks in every category; without one, the chosen category, else the first
        // with a tie to settle, else the first.
        final searching = widget.query.isNotEmpty;
        final category = categories.containsKey(_category)
            ? _category!
            : (groups.where((g) => g.pendingTie != null).firstOrNull ??
                      groups.first)
                  .categoryId;
        final shown = [
          for (final g in groups)
            if (searching
                ? g.rows.any((r) => _matches(r, widget.query))
                : g.categoryId == category)
              g,
        ];
        final inCategory = [
          for (final g in groups)
            if (g.categoryId == category) g,
        ];
        final rules = settings == null
            ? null
            : settings.categories
                      .where((c) => c.id == category)
                      .firstOrNull
                      ?.podium ??
                  settings.podium;
        return ListView(
          padding: EdgeInsets.all(widget.pad),
          children: [
            if (!searching && categories.length > 1) ...[
              Wrap(
                spacing: AppSpacing.s,
                runSpacing: AppSpacing.s,
                children: [
                  for (final MapEntry(key: id, value: name)
                      in categories.entries)
                    ChoiceChip(
                      label: Text(name),
                      selected: id == category,
                      onSelected: (_) => setState(() => _category = id),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.l),
            ],
            if (!searching)
              _CategoryHeading(
                name: categories[category]!,
                groups: inCategory,
                rules: rules,
              ),
            if (shown.isEmpty)
              Padding(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Text(l10n.resultsNoMatch, textAlign: TextAlign.center),
              )
            else
              LayoutBuilder(
                builder: (context, box) {
                  final columns = (box.maxWidth / 380).floor().clamp(1, 3);
                  final each =
                      (box.maxWidth - (columns - 1) * AppSpacing.l) / columns;
                  return Wrap(
                    spacing: AppSpacing.l,
                    runSpacing: AppSpacing.l,
                    children: [
                      for (final g in shown)
                        SizedBox(
                          width: each,
                          child: _GroupCard(
                            eventId: widget.eventId,
                            group: g,
                            withCategory: searching,
                          ),
                        ),
                    ],
                  );
                },
              ),
          ],
        );
      },
    );
  }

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

class _GroupCard extends StatelessWidget {
  const _GroupCard({
    required this.eventId,
    required this.group,
    required this.withCategory,
  });

  final String eventId;
  final GroupResult group;

  /// In a search, whose category it is.
  final bool withCategory;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = BracketyColors.of(context);
    final pending = group.pendingTie;
    final medals = [
      for (final r in group.rows)
        if (r.place > 0) r,
    ];
    final title = withCategory
        ? l10n.resultsGroupOf(group.groupNumber, group.categoryName ?? '')
        : l10n.resultsGroup(group.groupNumber);
    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.m),
        side: BorderSide(
          color: pending != null
              ? colors.warning
              : theme.colorScheme.outlineVariant,
          width: pending != null ? 2 : 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.l),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // The state beside the title, or under it when there is no room.
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.s,
              runSpacing: AppSpacing.xs,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                _StateChip(group: group),
              ],
            ),
            if (group.state == GroupState.live)
              Text(
                l10n.resultsProvisional,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            const SizedBox(height: AppSpacing.s),
            if (group.state == GroupState.todo)
              Text(l10n.resultsNotStarted)
            else
              ..._rows(context, medals, pending),
          ],
        ),
      ),
    );
  }

  // The tied ones of a tie that waits give way to the box that settles it, where they stood.
  List<Widget> _rows(
    BuildContext context,
    List<ResultRow> medals,
    PendingTie? pending,
  ) {
    final rows = <Widget>[];
    var boxed = false;
    for (final r in medals) {
      if (pending == null || !r.tied) {
        rows.add(_MedalRow(row: r));
      } else if (!boxed) {
        boxed = true;
        rows.add(_TieBox(eventId: eventId, group: group, pending: pending));
      }
    }
    return rows;
  }
}

class _StateChip extends StatelessWidget {
  const _StateChip({required this.group});

  final GroupResult group;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = BracketyColors.of(context);
    final (text, icon, background, foreground) = switch ((
      group.state,
      group.pendingTie,
    )) {
      (_, final PendingTie _) => (
        l10n.resultsStateTie,
        Icons.balance,
        colors.warningContainer,
        colors.onWarningContainer,
      ),
      (GroupState.done, _) => (
        l10n.resultsStateDone,
        Icons.check,
        colors.successContainer,
        colors.onSuccessContainer,
      ),
      (GroupState.live, _) => (
        l10n.resultsStateLive(group.played, group.matches),
        Icons.sports_kabaddi_outlined,
        theme.colorScheme.primaryContainer,
        theme.colorScheme.onPrimaryContainer,
      ),
      (GroupState.todo, _) => (
        l10n.resultsStateTodo,
        Icons.schedule,
        theme.colorScheme.surfaceContainerHighest,
        theme.colorScheme.onSurface,
      ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppRadius.s),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.xs,
        children: [
          Icon(icon, size: 16, color: foreground),
          Flexible(
            child: Text(
              text,
              style: theme.textTheme.labelMedium?.copyWith(
                color: foreground,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MedalRow extends StatelessWidget {
  const _MedalRow({required this.row});

  final ResultRow row;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final name = row.teamNumber == null
        ? row.name
        : l10n.teamName(row.teamNumber!);
    final under = [
      if (row.members.isNotEmpty) row.members.join(', '),
      ?row.club,
    ].join('. ');
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        spacing: AppSpacing.m,
        children: [
          PlaceBadge(place: row.place),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (under.isNotEmpty)
                  Text(
                    under,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Where the tied ones stand: who they are, what waits and the action that settles it.
class _TieBox extends StatelessWidget {
  const _TieBox({
    required this.eventId,
    required this.group,
    required this.pending,
  });

  final String eventId;
  final GroupResult group;
  final PendingTie pending;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = BracketyColors.of(context);
    final tied = group.tied;
    final names = [
      for (final r in tied)
        r.teamNumber == null ? r.name : l10n.teamName(r.teamNumber!),
    ];
    final place = tied.first.position;
    final ref = (eventId: eventId, groupId: group.groupId);
    return Container(
      margin: const EdgeInsets.symmetric(vertical: AppSpacing.s),
      padding: const EdgeInsets.all(AppSpacing.m),
      decoration: BoxDecoration(
        color: colors.warningContainer,
        borderRadius: BorderRadius.circular(AppRadius.s),
      ),
      child: DefaultTextStyle.merge(
        style: TextStyle(color: colors.onWarningContainer),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.s,
          children: [
            Text(switch (pending) {
              PendingTie.decide => l10n.resultsTieDecide(
                _list(l10n, names),
                place,
              ),
              PendingTie.match => l10n.resultsTieMatch(
                _list(l10n, names),
                place,
              ),
              PendingTie.matchRunning => l10n.tiebreakMatchRunning,
            }),
            switch (pending) {
              PendingTie.decide => Align(
                alignment: AlignmentDirectional.centerStart,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, AppSizes.touchTarget),
                  ),
                  onPressed: () => _decide(context, ref, names, tied, place),
                  child: Text(l10n.resultsTieDecideAction(place)),
                ),
              ),
              PendingTie.match => Align(
                alignment: AlignmentDirectional.centerStart,
                child: TiebreakMatchButton(group: ref),
              ),
              PendingTie.matchRunning => const SizedBox.shrink(),
            },
          ],
        ),
      ),
    );
  }

  static String _list(AppLocalizations l10n, List<String> names) =>
      names.length < 2
      ? names.join()
      : l10n.listTwo(names.sublist(0, names.length - 1).join(', '), names.last);

  Future<void> _decide(
    BuildContext context,
    GroupRef ref,
    List<String> names,
    List<ResultRow> tied,
    int place,
  ) => showDialog<void>(
    context: context,
    builder: (dialog) {
      final l10n = AppLocalizations.of(dialog);
      return AlertDialog(
        scrollable: true,
        title: Text(l10n.resultsTieDecideAction(place)),
        content: SizedBox(
          width: 420,
          child: TieOrder(
            group: ref,
            showTitle: false,
            tied: [
              for (final (i, r) in tied.indexed)
                (id: r.competitorId, name: names[i]),
            ],
            onSaved: () => Navigator.of(dialog).pop(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(),
            child: Text(CoreLocalizations.of(dialog).cancel),
          ),
        ],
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
