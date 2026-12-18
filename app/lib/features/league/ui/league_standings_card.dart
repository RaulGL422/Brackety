import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../exports/data/export_models.dart';
import '../../exports/ui/export_screen.dart';
import '../data/league_models.dart';
import '../state/league_providers.dart';
import 'league_standings_table.dart';

/// The points of every phase added up, one category at a time: medals, the podium's cut (a thick
/// line), warnings and disqualifications. Narrow, only the points of each phase; a tap says how.
class LeagueStandingsCard extends ConsumerStatefulWidget {
  const LeagueStandingsCard({
    super.key,
    required this.eventId,
    required this.league,
  });

  final String eventId;
  final League league;

  @override
  ConsumerState<LeagueStandingsCard> createState() =>
      _LeagueStandingsCardState();
}

class _LeagueStandingsCardState extends ConsumerState<LeagueStandingsCard> {
  String? _category;

  League get league => widget.league;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final wide = MediaQuery.sizeOf(context).width >= 720;
    final categories = league.categoryNames;
    // Without the global standings there is no "all": the first category until one is picked.
    final category = categories.contains(_category)
        ? _category
        : league.globalStandings || categories.isEmpty
        ? null
        : categories.first;
    final provider = leagueStandingsProvider(widget.eventId);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: wide ? AppSpacing.l : AppSpacing.s,
        vertical: wide ? AppSpacing.l : AppSpacing.m,
      ),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border.all(color: theme.colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(AppRadius.l),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Title(eventId: widget.eventId, league: league),
          const SizedBox(height: AppSpacing.m),
          _chips(l10n, category),
          AsyncView(
            value: ref.watch(provider),
            onRetry: () => ref.invalidate(provider),
            data: (standings) => _categories(context, standings, category),
          ),
        ],
      ),
    );
  }

  Widget _chips(AppLocalizations l10n, String? category) =>
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          spacing: AppSpacing.s,
          children: [
            if (league.globalStandings)
              ChoiceChip(
                label: Text(l10n.allCategories),
                selected: category == null,
                onSelected: (_) => setState(() => _category = null),
              ),
            for (final c in league.categoryNames)
              ChoiceChip(
                label: Text(c),
                selected: c == category,
                onSelected: (_) => setState(() => _category = c),
              ),
          ],
        ),
      );

  Widget _categories(
    BuildContext context,
    LeagueStandings standings,
    String? category,
  ) {
    final l10n = AppLocalizations.of(context);
    final rows = [
      for (final r in standings.rows)
        if (category == null || r.categoryName == category) r,
    ];
    if (rows.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(AppSpacing.l),
        child: Text(l10n.standingsEmpty, textAlign: TextAlign.center),
      );
    }
    // Places count within each category, so each goes under its own heading.
    final byCategory = <String, List<LeagueStandingRow>>{};
    for (final r in rows) {
      byCategory
          .putIfAbsent(r.categoryName ?? l10n.noCategory, () => [])
          .add(r);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final MapEntry(key: name, value: people) in byCategory.entries)
          LeagueCategoryTable(
            eventId: widget.eventId,
            league: league,
            name: name,
            people: people,
            phaseNumbers: standings.phaseNumbers,
          ),
        Padding(
          padding: const EdgeInsets.only(top: AppSpacing.m),
          child: Text(
            l10n.leagueStandingsLegend,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      ],
    );
  }
}

/// «Clasificación», how it adds up and its downloads.
class _Title extends StatelessWidget {
  const _Title({required this.eventId, required this.league});

  final String eventId;
  final League league;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      spacing: AppSpacing.m,
      runSpacing: AppSpacing.s,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              child: Text(
                l10n.leagueStandingsTitle,
                style: theme.textTheme.headlineMedium,
              ),
            ),
            Text(
              l10n.leagueStandingsAbout(league.attendancePoints),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        // Downloads, like the phase's, only on the web.
        if (kIsWeb) _Download(eventId: eventId),
      ],
    );
  }
}

class _Download extends StatelessWidget {
  const _Download({required this.eventId});

  final String eventId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return MenuAnchor(
      menuChildren: [
        for (final (preset, icon, label) in [
          (
            ExportPreset.league,
            Icons.table_chart_outlined,
            l10n.leagueStandingsCsv,
          ),
          (
            ExportPreset.leagueByCategory,
            Icons.folder_zip_outlined,
            l10n.leagueStandingsByCategory,
          ),
          (
            ExportPreset.leaguePdf,
            Icons.picture_as_pdf_outlined,
            l10n.leagueStandingsPdf,
          ),
        ])
          MenuItemButton(
            leadingIcon: Icon(icon),
            onPressed: () => openExport(context, eventId, preset),
            child: Text(label),
          ),
      ],
      builder: (context, menu, _) => OutlinedButton.icon(
        icon: const Icon(Icons.download_outlined),
        label: Text(l10n.leagueDownload),
        onPressed: () => menu.isOpen ? menu.close() : menu.open(),
      ),
    );
  }
}
