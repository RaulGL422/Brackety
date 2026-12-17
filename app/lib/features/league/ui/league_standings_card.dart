import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/medal.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/my_event.dart';
import '../../events/ui/participant_record_sheet.dart';
import '../../exports/data/export_models.dart';
import '../../exports/ui/export_screen.dart';
import '../data/league_models.dart';
import '../state/league_providers.dart';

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
          Wrap(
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
              if (kIsWeb) _Download(eventId: widget.eventId),
            ],
          ),
          const SizedBox(height: AppSpacing.m),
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
                for (final c in categories)
                  ChoiceChip(
                    label: Text(c),
                    selected: c == category,
                    onSelected: (_) => setState(() => _category = c),
                  ),
              ],
            ),
          ),
          AsyncView(
            value: ref.watch(provider),
            onRetry: () => ref.invalidate(provider),
            data: (standings) => _categories(context, standings, category),
          ),
        ],
      ),
    );
  }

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
          _Category(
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

/// A phase's cell: played (its points), absent («–») or still to play («·»).
sealed class _Cell {}

class _Played extends _Cell {
  _Played(this.points);

  final PhasePoints points;
}

class _Absent extends _Cell {}

class _Coming extends _Cell {}

class _Category extends StatelessWidget {
  const _Category({
    required this.eventId,
    required this.league,
    required this.name,
    required this.people,
    required this.phaseNumbers,
  });

  final String eventId;
  final League league;
  final String name;
  final List<LeagueStandingRow> people;
  final List<int> phaseNumbers;

  Podium get _podium =>
      league.categoryPodiums
          .where((c) => c.categoryName == name)
          .firstOrNull
          ?.podium ??
      league.podium;

  List<_Cell> _cells(LeagueStandingRow row) => [
    for (var n = 1; n <= league.phaseCount; n++)
      switch ((
        phaseNumbers.indexOf(n),
        league.phases.where((p) => p.number == n).firstOrNull?.state,
      )) {
        (-1, _) || (_, PhaseState.notStarted) || (_, null) => _Coming(),
        (final i, _) => switch (row.phasePoints[i]) {
          final p? => _Played(p),
          null => _Absent(),
        },
      },
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final wide = MediaQuery.sizeOf(context).width >= 720;
    final podium = _podium;
    final scored = people.any((r) => r.total > 0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(
            top: AppSpacing.l,
            bottom: AppSpacing.s,
          ),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.end,
            spacing: AppSpacing.m,
            children: [
              Text(
                l10n.leagueCategoryHeader(name, people.length),
                style: theme.textTheme.titleLarge,
              ),
              Text(
                l10n.leagueMedalsLine(
                  l10n.podiumPreset(
                    podium.firsts,
                    podium.seconds,
                    podium.thirds,
                  ),
                ),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        if (!scored)
          Container(
            padding: const EdgeInsets.all(AppSpacing.l),
            decoration: BoxDecoration(
              border: Border.all(color: theme.colorScheme.outlineVariant),
              borderRadius: BorderRadius.circular(AppRadius.l),
            ),
            child: Column(
              spacing: AppSpacing.xs,
              children: [
                Text(
                  l10n.leagueNoPointsYet,
                  style: theme.textTheme.titleMedium,
                  textAlign: TextAlign.center,
                ),
                Text(l10n.leagueNoPointsYetBody, textAlign: TextAlign.center),
              ],
            ),
          )
        else ...[
          _Header(league: league, wide: wide),
          for (final (i, row) in people.indexed)
            _Row(
              eventId: eventId,
              row: row,
              cells: _cells(row),
              wide: wide,
              // The last medal before someone without one: the podium's cut.
              cut:
                  row.medal != null &&
                  (i == people.length - 1 || people[i + 1].medal == null),
            ),
        ],
      ],
    );
  }
}

const _placeWidth = 64.0;
const _placeWidthNarrow = 40.0;
const _totalWidth = 80.0;
const _totalWidthNarrow = 48.0;
const _phaseWidthNarrow = 36.0;

class _Header extends StatelessWidget {
  const _Header({required this.league, required this.wide});

  final League league;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final style = theme.textTheme.labelLarge?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
      fontWeight: FontWeight.w700,
    );
    Widget cell(String text, {TextAlign align = TextAlign.center}) =>
        Text(text, style: style, textAlign: align);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.s),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: theme.colorScheme.onSurface, width: 2),
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: wide ? _placeWidth : _placeWidthNarrow,
            child: cell(wide ? l10n.leaguePlace : '#'),
          ),
          Expanded(
            flex: 3,
            child: cell(l10n.leaguePerson, align: TextAlign.start),
          ),
          for (var n = 1; n <= league.phaseCount; n++)
            wide
                ? Expanded(child: cell(l10n.setupPhaseN(n)))
                : SizedBox(
                    width: _phaseWidthNarrow,
                    child: cell(l10n.leaguePhaseShort(n)),
                  ),
          if (wide) Expanded(child: cell(l10n.leagueWarningsColumn)),
          SizedBox(
            width: wide ? _totalWidth : _totalWidthNarrow,
            child: cell(l10n.leagueTotal),
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.eventId,
    required this.row,
    required this.cells,
    required this.wide,
    required this.cut,
  });

  final String eventId;
  final LeagueStandingRow row;
  final List<_Cell> cells;
  final bool wide;
  final bool cut;

  String get _name => '${row.firstName} ${row.lastName}';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final sub = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final flag = _Flag.of(l10n, row);
    return InkWell(
      onTap: wide ? _record(context) : () => _detail(context),
      child: Container(
        constraints: const BoxConstraints(minHeight: AppSizes.touchTarget),
        padding: EdgeInsets.symmetric(
          vertical: wide ? AppSpacing.m : AppSpacing.s,
        ),
        decoration: BoxDecoration(
          border: Border(
            bottom: cut
                ? BorderSide(color: theme.colorScheme.onSurface, width: 3)
                : BorderSide(color: theme.colorScheme.outlineVariant),
          ),
        ),
        child: Row(
          children: [
            SizedBox(
              width: wide ? _placeWidth : _placeWidthNarrow,
              child: Center(
                child: _Place(row: row, size: wide ? 36 : 30),
              ),
            ),
            Expanded(
              flex: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _name,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (wide && row.organizationName != null)
                    Text(row.organizationName!, style: sub),
                  if (!wide && flag != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: flag,
                    ),
                ],
              ),
            ),
            for (final c in cells)
              wide
                  ? Expanded(child: _PhaseCell(cell: c, wide: true))
                  : SizedBox(
                      width: _phaseWidthNarrow,
                      child: _PhaseCell(cell: c, wide: false),
                    ),
            if (wide) Expanded(child: Center(child: flag)),
            SizedBox(
              width: wide ? _totalWidth : _totalWidthNarrow,
              child: Text(
                '${row.total}',
                textAlign: TextAlign.center,
                style:
                    (wide
                            ? theme.textTheme.headlineSmall
                            : theme.textTheme.titleLarge)
                        ?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Their record from the latest phase they are in, with the warnings of the whole league.
  VoidCallback? _record(BuildContext context) =>
      row.eventId == null || row.participantId == null
      ? null
      : () => showParticipantRecord(
          context,
          eventId: row.eventId!,
          participantId: row.participantId!,
          personId: row.personId,
          name: _name,
        );

  /// Narrow: the points of each phase in words, and their record from there.
  void _detail(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final record = _record(context);
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.l,
            0,
            AppSpacing.l,
            AppSpacing.l,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.s,
            children: [
              Text(_name, style: Theme.of(sheet).textTheme.titleLarge),
              if (row.organizationName case final o?) Text(o),
              for (final (i, c) in cells.indexed)
                switch (c) {
                  _Played(:final points) => Text(
                    l10n.leaguePhasePoints(
                      i + 1,
                      points.attendance + points.matches,
                      points.attendance,
                      points.matches,
                    ),
                  ),
                  _Absent() => Text(l10n.leaguePhaseAbsent(i + 1)),
                  _Coming() => Text(
                    '${l10n.setupPhaseN(i + 1)}: ${l10n.leaguePhaseTilePlanned}',
                  ),
                },
              ?_Flag.of(l10n, row),
              if (record != null)
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: TextButton(
                    onPressed: () {
                      Navigator.pop(sheet);
                      record();
                    },
                    child: Text(l10n.leagueSeeRecord),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Place extends StatelessWidget {
  const _Place({required this.row, required this.size});

  final LeagueStandingRow row;
  final double size;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final medal = row.medal;
    final metal = medal == null ? null : medalColor(medal);
    // With 0 points nobody has earned a place: before the first match all would share a "1".
    final disc = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: metal ?? scheme.surfaceContainerHighest,
        shape: BoxShape.circle,
      ),
      child: Text(
        row.total > 0 ? '${row.position}' : '–',
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w700,
          color: metal == null ? scheme.onSurface : Colors.black,
        ),
      ),
    );
    if (medal == null) return disc;
    final name = medalName(l10n, medal);
    return Tooltip(
      message: name,
      child: Semantics(label: name, child: disc),
    );
  }
}

class _PhaseCell extends StatelessWidget {
  const _PhaseCell({required this.cell, required this.wide});

  final _Cell cell;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final faint = theme.textTheme.bodyLarge?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final small = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final (big, below, style) = switch (cell) {
      _Played(:final points) => (
        '${points.attendance + points.matches}',
        '${points.attendance} + ${points.matches}',
        theme.textTheme.bodyLarge?.copyWith(
          fontWeight: wide ? FontWeight.w700 : null,
        ),
      ),
      _Absent() => ('–', l10n.leagueAbsent, faint),
      _Coming() => ('·', '', faint),
    };
    return Column(
      children: [
        Text(big, style: style, textAlign: TextAlign.center),
        if (wide && below.isNotEmpty)
          Text(below, style: small, textAlign: TextAlign.center),
      ],
    );
  }
}

/// Warnings (amber) or disqualifications (red) in the league, hard to miss; null without any.
class _Flag extends StatelessWidget {
  const _Flag({required this.label, required this.serious});

  static _Flag? of(AppLocalizations l10n, LeagueStandingRow row) =>
      row.disqualifications > 0
      ? _Flag(
          label: l10n.leagueDisqualifiedShort(row.disqualifications),
          serious: true,
        )
      : row.warnings > 0
      ? _Flag(label: l10n.leagueWarningsShort(row.warnings), serious: false)
      : null;

  final String label;
  final bool serious;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final colors = BracketyColors.of(context);
    final (fill, ink) = serious
        ? (scheme.errorContainer, scheme.onErrorContainer)
        : (colors.warningContainer, colors.onWarningContainer);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(AppRadius.s),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s,
          vertical: 2,
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelMedium
              ?.copyWith(color: ink, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
