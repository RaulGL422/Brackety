import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/my_event.dart';
import '../../events/ui/participant_record_sheet.dart';
import '../data/league_models.dart';
import 'league_standings_cells.dart';

class LeagueCategoryTable extends StatelessWidget {
  const LeagueCategoryTable({
    super.key,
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

  List<LeagueCell> _cells(LeagueStandingRow row) => [
    for (var n = 1; n <= league.phaseCount; n++)
      switch ((
        phaseNumbers.indexOf(n),
        league.phases.where((p) => p.number == n).firstOrNull?.state,
      )) {
        (-1, _) || (_, PhaseState.notStarted) || (_, null) => ComingCell(),
        (final i, _) => switch (row.phasePoints[i]) {
          final p? => PlayedCell(p),
          null => AbsentCell(),
        },
      },
  ];

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 720;
    final scored = people.any((r) => r.total > 0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _heading(context),
        if (!scored)
          _empty(context)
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

  Widget _heading(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final podium = _podium;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.l, bottom: AppSpacing.s),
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
              l10n.podiumPreset(podium.firsts, podium.seconds, podium.thirds),
            ),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  /// Before the first match ends nobody has points: no places yet.
  Widget _empty(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Container(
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
  final List<LeagueCell> cells;
  final bool wide;
  final bool cut;

  String get _name => '${row.firstName} ${row.lastName}';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final flag = LeagueFlag.of(AppLocalizations.of(context), row);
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
                child: LeaguePlace(row: row, size: wide ? 36 : 30),
              ),
            ),
            Expanded(flex: 3, child: _person(context, flag)),
            for (final c in cells)
              wide
                  ? Expanded(child: LeaguePhaseCell(cell: c, wide: true))
                  : SizedBox(
                      width: _phaseWidthNarrow,
                      child: LeaguePhaseCell(cell: c, wide: false),
                    ),
            if (wide) Expanded(child: Center(child: flag)),
            SizedBox(
              width: wide ? _totalWidth : _totalWidthNarrow,
              child: _total(context),
            ),
          ],
        ),
      ),
    );
  }

  /// Their name; wide, their club; narrow, their warnings below.
  Widget _person(BuildContext context, Widget? flag) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _name,
          style: theme.textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        if (wide && row.organizationName != null)
          Text(
            row.organizationName!,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        if (!wide && flag != null)
          Padding(padding: const EdgeInsets.only(top: 2), child: flag),
      ],
    );
  }

  Widget _total(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Text(
      '${row.total}',
      textAlign: TextAlign.center,
      style: (wide ? text.headlineSmall : text.titleLarge)?.copyWith(
        fontWeight: FontWeight.w700,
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
                  PlayedCell(:final points) => Text(
                    l10n.leaguePhasePoints(
                      i + 1,
                      points.attendance + points.matches,
                      points.attendance,
                      points.matches,
                    ),
                  ),
                  AbsentCell() => Text(l10n.leaguePhaseAbsent(i + 1)),
                  ComingCell() => Text(
                    '${l10n.setupPhaseN(i + 1)}: ${l10n.leaguePhaseTilePlanned}',
                  ),
                },
              ?LeagueFlag.of(l10n, row),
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
