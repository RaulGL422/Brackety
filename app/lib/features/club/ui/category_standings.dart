import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/medal.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/event_category.dart';
import '../../events/data/standing_row.dart';
import '../../events/state/club_providers.dart';
import '../../events/state/events_providers.dart';
import '../../events/ui/participant_record_sheet.dart';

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

/// One card per category with its first three and the rest on demand; [global], every category in
/// one ranking. A search lists who matches, with their place.
class CategoryStandings extends ConsumerWidget {
  const CategoryStandings({
    super.key,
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
        if (query.isNotEmpty) return _search(l10n, ranked);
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
        return _byCategory(l10n, rows, categories);
      },
    );
  }

  /// Who matches the search, with their category and place.
  Widget _search(AppLocalizations l10n, List<StandingRow> ranked) {
    final found = [
      for (final r in ranked)
        if ('${r.firstName} ${r.lastName}'.toLowerCase().contains(query)) r,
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

  /// One card per category, in the event's order; rows of a category gone, at the end.
  Widget _byCategory(
    AppLocalizations l10n,
    List<StandingRow> rows,
    List<EventCategory> categories,
  ) {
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
          ListTile(
            title: Semantics(
              header: true,
              child: Text(
                widget.title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            trailing: Text(
              l10n.resultsPeople(rows.length),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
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
