import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/medal.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/event_category.dart';
import '../../events/data/standing_row.dart';
import '../../events/state/club_providers.dart';
import '../../events/state/events_providers.dart';
import '../../events/ui/participant_record_sheet.dart';
import '../../exports/data/export_models.dart';
import '../../exports/ui/export_screen.dart';
import '../../group_standings/data/podium.dart';
import '../../group_standings/state/group_standings_providers.dart';
import '../../group_standings/ui/podiums_screen.dart';
import '../../league/state/league_providers.dart';

/// How «Resultados» reads: the podium of each finished group (a competition by groups, like the
/// Trofeo), each category's ranking, or the league's global one.
enum ResultsView { groups, categories, global }

/// «Resultados» (docs/producto/panel-club-rediseno.md, 8): what matters of the event at a glance,
/// in the view that fits it, a search by name and one action, exporting the standings to measure.
class ResultsTab extends ConsumerStatefulWidget {
  const ResultsTab({super.key, required this.eventId});

  final String eventId;

  @override
  ConsumerState<ResultsTab> createState() => _ResultsTabState();
}

class _ResultsTabState extends ConsumerState<ResultsTab> {
  ResultsView? _view;
  var _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final competition = ref.watch(isCompetitionProvider(widget.eventId));
    final global =
        ref.watch(leagueProvider(widget.eventId)).value?.globalStandings ??
        false;
    final views = [
      if (competition) ResultsView.groups,
      ResultsView.categories,
      if (global) ResultsView.global,
    ];
    final view = views.contains(_view) ? _view! : views.first;
    return LayoutBuilder(
      builder: (context, box) {
        final pad = box.maxWidth >= 900 ? AppSpacing.xl : AppSpacing.l;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(pad, AppSpacing.l, pad, 0),
              child: Wrap(
                spacing: AppSpacing.m,
                runSpacing: AppSpacing.m,
                crossAxisAlignment: WrapCrossAlignment.center,
                alignment: WrapAlignment.spaceBetween,
                children: [
                  if (views.length > 1)
                    SegmentedButton<ResultsView>(
                      showSelectedIcon: false,
                      segments: [
                        for (final v in views)
                          ButtonSegment(
                            value: v,
                            icon: Icon(switch (v) {
                              ResultsView.groups => Icons.emoji_events_outlined,
                              ResultsView.categories => Icons.category_outlined,
                              ResultsView.global => Icons.public,
                            }),
                            label: Text(switch (v) {
                              ResultsView.groups => l10n.resultsByGroup,
                              ResultsView.categories => l10n.resultsByCategory,
                              ResultsView.global => l10n.resultsGlobal,
                            }),
                          ),
                      ],
                      selected: {view},
                      onSelectionChanged: (s) =>
                          setState(() => _view = s.single),
                    ),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 360),
                    child: TextField(
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.search),
                        hintText: l10n.resultsSearch,
                        isDense: true,
                      ),
                      onChanged: (q) =>
                          setState(() => _query = q.trim().toLowerCase()),
                    ),
                  ),
                  // Downloads are files: the web saves them, as the CSVs (only to measure here).
                  if (kIsWeb)
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, AppSizes.touchTarget),
                      ),
                      icon: const Icon(Icons.file_download_outlined),
                      label: Text(l10n.resultsExport),
                      onPressed: () => openExport(
                        context,
                        widget.eventId,
                        ExportPreset.standings,
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: switch (view) {
                ResultsView.groups => _Groups(
                  eventId: widget.eventId,
                  query: _query,
                  pad: pad,
                ),
                _ => _Standings(
                  eventId: widget.eventId,
                  query: _query,
                  global: view == ResultsView.global,
                  pad: pad,
                ),
              },
            ),
          ],
        );
      },
    );
  }
}

/// Cards side by side as many as fit, one column on a phone.
class _Cards extends StatelessWidget {
  const _Cards({required this.children, required this.pad, this.width = 420});

  final List<Widget> children;
  final double pad;
  final double width;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final room = box.maxWidth - 2 * pad;
      final columns = (room / width).floor().clamp(1, 4);
      final each = (room - (columns - 1) * AppSpacing.l) / columns;
      return SingleChildScrollView(
        padding: EdgeInsets.all(pad),
        child: Wrap(
          spacing: AppSpacing.l,
          runSpacing: AppSpacing.l,
          children: [for (final c in children) SizedBox(width: each, child: c)],
        ),
      );
    },
  );
}

class _Empty extends StatelessWidget {
  const _Empty({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Text(text, textAlign: TextAlign.center),
    ),
  );
}

/// Each finished group's podium, the latest first; a search keeps the groups with that name.
class _Groups extends ConsumerWidget {
  const _Groups({
    required this.eventId,
    required this.query,
    required this.pad,
  });

  final String eventId;
  final String query;
  final double pad;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final provider = podiumsProvider(eventId);
    return AsyncView(
      value: ref.watch(provider),
      onRetry: () => ref.invalidate(provider),
      data: (podiums) {
        final shown = [
          for (final p in podiums)
            if (query.isEmpty || p.places.any((x) => _matches(x, query))) p,
        ];
        if (podiums.isEmpty) return _Empty(text: l10n.podiumsEmpty);
        if (shown.isEmpty) return _Empty(text: l10n.resultsNoMatch);
        return _Cards(
          pad: pad,
          children: [for (final p in shown) PodiumCard(podium: p)],
        );
      },
    );
  }

  static bool _matches(PodiumPlace place, String query) =>
      place.name.toLowerCase().contains(query) ||
      place.members.any((m) => m.toLowerCase().contains(query));
}

/// One card per category with its first three and the rest on demand; [global], every category in
/// one ranking. A search lists who matches, with their place.
class _Standings extends ConsumerWidget {
  const _Standings({
    required this.eventId,
    required this.query,
    required this.global,
    required this.pad,
  });

  final String eventId;
  final String query;
  final bool global;
  final double pad;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final provider = standingsProvider(eventId);
    final categories =
        ref.watch(eventSettingsProvider(eventId)).value?.categories ??
        const <EventCategory>[];
    return AsyncView(
      value: ref.watch(provider),
      onRetry: () => ref.invalidate(provider),
      data: (rows) {
        if (rows.isEmpty) return _Empty(text: l10n.standingsEmpty);
        final ranked = global ? _globalRanking(rows) : rows;
        if (query.isNotEmpty) {
          final found = [
            for (final r in ranked)
              if ('${r.firstName} ${r.lastName}'.toLowerCase().contains(query))
                r,
          ];
          if (found.isEmpty) return _Empty(text: l10n.resultsNoMatch);
          return ListView(
            padding: EdgeInsets.all(pad),
            children: [
              Card(
                margin: EdgeInsets.zero,
                child: Column(
                  children: [
                    for (final r in found)
                      _Row(eventId: eventId, row: r, showCategory: true),
                  ],
                ),
              ),
            ],
          );
        }
        if (global) {
          return _Cards(
            pad: pad,
            width: 720,
            children: [
              _CategoryCard(
                eventId: eventId,
                title: l10n.resultsGlobal,
                rows: ranked,
                showCategory: true,
              ),
            ],
          );
        }
        final byCategory = <String?, List<StandingRow>>{};
        for (final r in rows) {
          (byCategory[r.categoryId] ??= []).add(r);
        }
        final order = [
          for (final c in categories)
            if (byCategory.containsKey(c.id)) c.id,
          for (final id in byCategory.keys)
            if (!categories.any((c) => c.id == id)) id,
        ];
        return _Cards(
          pad: pad,
          children: [
            for (final id in order)
              _CategoryCard(
                eventId: eventId,
                title: byCategory[id]!.first.categoryName ?? l10n.noCategory,
                rows: byCategory[id]!,
              ),
          ],
        );
      },
    );
  }

  /// Everyone by their total, ties sharing the place.
  static List<StandingRow> _globalRanking(List<StandingRow> rows) {
    final sorted = [...rows]..sort((a, b) => b.total.compareTo(a.total));
    return [
      for (final (i, r) in sorted.indexed)
        StandingRow(
          position: i > 0 && sorted[i - 1].total == r.total
              ? sorted.indexWhere((x) => x.total == r.total) + 1
              : i + 1,
          participantId: r.participantId,
          firstName: r.firstName,
          lastName: r.lastName,
          age: r.age,
          attendancePoints: r.attendancePoints,
          matchPoints: r.matchPoints,
          total: r.total,
          matches: r.matches,
          categoryId: r.categoryId,
          categoryName: r.categoryName,
          teamNumber: r.teamNumber,
          wins: r.wins,
          classificationPoints: r.classificationPoints,
        ),
    ];
  }
}

class _CategoryCard extends StatefulWidget {
  const _CategoryCard({
    required this.eventId,
    required this.title,
    required this.rows,
    this.showCategory = false,
  });

  final String eventId;
  final String title;
  final List<StandingRow> rows;
  final bool showCategory;

  @override
  State<_CategoryCard> createState() => _CategoryCardState();
}

class _CategoryCardState extends State<_CategoryCard> {
  static const _top = 3;
  var _all = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final rows = widget.rows;
    final shown = _all ? rows : rows.take(_top).toList();
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.l,
              AppSpacing.l,
              AppSpacing.l,
              AppSpacing.xs,
            ),
            child: MergeSemantics(
              child: Row(
                children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        widget.title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  Text(
                    l10n.resultsPeople(rows.length),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
          for (final r in shown)
            _Row(
              eventId: widget.eventId,
              row: r,
              showCategory: widget.showCategory,
            ),
          if (rows.length > _top)
            Padding(
              padding: const EdgeInsets.all(AppSpacing.s),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  style: TextButton.styleFrom(
                    minimumSize: const Size(0, AppSizes.touchTarget),
                  ),
                  icon: Icon(_all ? Icons.expand_less : Icons.expand_more),
                  label: Text(
                    _all
                        ? l10n.resultsShowLess
                        : l10n.resultsShowAll(rows.length),
                  ),
                  onPressed: () => setState(() => _all = !_all),
                ),
              ),
            )
          else
            const SizedBox(height: AppSpacing.s),
        ],
      ),
    );
  }
}

/// The place, the name and the figure that ranks them, with its unit; tapping opens their matches.
class _Row extends ConsumerWidget {
  const _Row({
    required this.eventId,
    required this.row,
    this.showCategory = false,
  });

  final String eventId;
  final StandingRow row;
  final bool showCategory;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final name = '${row.firstName} ${row.lastName}';
    final classification = row.classificationPoints;
    final figure = classification == null
        ? l10n.standingsTotal(row.total)
        : l10n.standingsClassification(classification);
    final detail = [
      if (showCategory) row.categoryName ?? l10n.noCategory,
      if (row.teamNumber case final team?) l10n.teamName(team),
      classification != null
          ? l10n.standingsWinsDetail(
              row.wins ?? 0,
              row.matchPoints,
              row.matches,
            )
          : ref.watch(isCompetitionProvider(eventId))
          ? l10n.standingsMatchesDetail(row.matchPoints, row.matches)
          : l10n.standingsDetail(
              row.attendancePoints,
              row.matchPoints,
              row.matches,
            ),
    ];
    return ListTile(
      minTileHeight: 64,
      leading: PlaceBadge(place: row.position),
      title: Text(
        name,
        style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w700),
      ),
      subtitle: Text(detail.join('\n')),
      trailing: Text(
        figure,
        style: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w700,
        ),
      ),
      onTap: () => showParticipantRecord(
        context,
        eventId: eventId,
        participantId: row.participantId,
        name: name,
      ),
    );
  }
}
