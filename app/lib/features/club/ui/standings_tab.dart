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
import '../../league/state/league_providers.dart';

enum StandingsOrder { points, name }

/// Live scores per student, filtered by category and sorted by points or name.
class StandingsTab extends ConsumerStatefulWidget {
  const StandingsTab({super.key, required this.eventId});

  final String eventId;

  @override
  ConsumerState<StandingsTab> createState() => _StandingsTabState();
}

class _StandingsTabState extends ConsumerState<StandingsTab> {
  String? _categoryId;
  var _order = StandingsOrder.points;

  @override
  Widget build(BuildContext context) {
    final provider = standingsProvider(widget.eventId);
    final categories =
        ref.watch(eventSettingsProvider(widget.eventId)).value?.categories ??
        const <EventCategory>[];
    final global =
        ref.watch(leagueProvider(widget.eventId)).value?.globalStandings ??
        false;
    return AsyncView(
      value: ref.watch(provider),
      onRetry: () => ref.invalidate(provider),
      data: (standings) => _content(standings, categories, global),
    );
  }

  /// [global]: the league also shows every category together (F2-4); without it, one category at a time.
  Widget _content(
    List<StandingRow> standings,
    List<EventCategory> categories,
    bool global,
  ) {
    final l10n = AppLocalizations.of(context);
    final categoryId = categories.any((c) => c.id == _categoryId)
        ? _categoryId
        : global || categories.isEmpty
        ? null
        : categories.first.id;
    final rows = [
      for (final r in standings)
        if (categoryId == null || r.categoryId == categoryId) r,
    ];
    if (_order == StandingsOrder.name) {
      rows.sort(
        (a, b) => '${a.firstName} ${a.lastName}'.toLowerCase().compareTo(
          '${b.firstName} ${b.lastName}'.toLowerCase(),
        ),
      );
    }
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(AppSpacing.l),
          child: Wrap(
            spacing: AppSpacing.m,
            runSpacing: AppSpacing.s,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              // Expanded within a capped width: sized by its items it overflowed with text at 200 % (GR-11).
              ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppSizes.formMaxWidth,
                ),
                child: DropdownButton<String?>(
                  isExpanded: true,
                  itemHeight: null,
                  value: categoryId,
                  items: [
                    if (global)
                      DropdownMenuItem(child: Text(l10n.allCategories)),
                    for (final c in categories)
                      DropdownMenuItem(value: c.id, child: Text(c.name)),
                  ],
                  onChanged: (id) => setState(() => _categoryId = id),
                ),
              ),
              SegmentedButton<StandingsOrder>(
                segments: [
                  ButtonSegment(
                    value: StandingsOrder.points,
                    label: Text(l10n.sortByPoints),
                  ),
                  ButtonSegment(
                    value: StandingsOrder.name,
                    label: Text(l10n.sortByName),
                  ),
                ],
                selected: {_order},
                onSelectionChanged: (s) => setState(() => _order = s.single),
              ),
            ],
          ),
        ),
        Expanded(
          child: rows.isEmpty
              ? Center(child: Text(l10n.standingsEmpty))
              : ListView.builder(
                  padding: const EdgeInsets.only(bottom: AppSpacing.xl),
                  itemCount: rows.length,
                  itemBuilder: (context, i) =>
                      _StandingTile(eventId: widget.eventId, row: rows[i]),
                ),
        ),
      ],
    );
  }
}

class _StandingTile extends ConsumerWidget {
  const _StandingTile({required this.eventId, required this.row});

  final String eventId;
  final StandingRow row;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    // The place is within the category, so the category is said once, with it.
    final placeAge = l10n.placeInCategory(
      row.position,
      row.categoryName ?? l10n.noCategory,
      row.age,
    );
    // Grappling ranks by wins and classification points (FELODA), not by the points scored.
    final classification = row.classificationPoints;
    final detail = classification != null
        ? l10n.standingsWinsDetail(row.wins ?? 0, row.matchPoints, row.matches)
        : ref.watch(isCompetitionProvider(eventId))
        ? l10n.standingsMatchesDetail(row.matchPoints, row.matches)
        : l10n.standingsDetail(
            row.attendancePoints,
            row.matchPoints,
            row.matches,
          );
    return ListTile(
      onTap: () => showParticipantRecord(
        context,
        eventId: eventId,
        participantId: row.participantId,
        name: '${row.firstName} ${row.lastName}',
      ),
      leading: PlaceBadge(place: row.position),
      title: Text('${row.firstName} ${row.lastName}'),
      subtitle: Text(
        '${row.teamNumber == null ? placeAge : l10n.standingTeam(l10n.teamName(row.teamNumber!), placeAge)}\n'
        '$detail',
      ),
      isThreeLine: true,
      trailing: Text(
        classification == null
            ? l10n.standingsTotal(row.total)
            : l10n.standingsClassification(classification),
        style: Theme.of(context).textTheme.titleLarge,
      ),
    );
  }
}
