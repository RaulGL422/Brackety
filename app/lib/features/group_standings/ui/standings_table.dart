import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../events/state/events_providers.dart';
import '../data/group_standings.dart';

/// A group's table: place, name, and three numbers in labelled columns, the tied ones marked: wins,
/// points and warnings in a league's phase; wins, losses and warnings in a competition, where the
/// points add up to nothing (Raul, 2026-12-19). With [onTap] each row opens the student's
/// warnings and notes; [selectedId] is the one open.
class StandingsTable extends ConsumerWidget {
  const StandingsTable({
    super.key,
    required this.eventId,
    required this.rows,
    this.onTap,
    this.selectedId,
  });

  final String eventId;
  final List<StandingsRow> rows;
  final ValueChanged<StandingsRow>? onTap;
  final String? selectedId;

  static const _place = 56.0;
  static const _number = 36.0;
  // Room for the flag of a warning away from any match.
  static const _warnings = _number + 16;

  Widget _head(AppLocalizations l10n, ThemeData theme, bool points) {
    final head = theme.textTheme.labelMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    Widget column(String short, String full, {double width = _number}) =>
        SizedBox(
          width: width,
          child: Tooltip(
            message: full,
            child: Semantics(
              label: full,
              excludeSemantics: true,
              child: Text(short, style: head, textAlign: TextAlign.end),
            ),
          ),
        );
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Row(
        children: [
          SizedBox(
            width: _place,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(l10n.standingsColPlace, style: head),
            ),
          ),
          Expanded(child: Text(l10n.standingsColName, style: head)),
          column(l10n.standingsColWins, l10n.standingsColWinsFull),
          if (points)
            column(l10n.standingsColPoints, l10n.standingsColPointsFull)
          else
            column(l10n.standingsColLosses, l10n.standingsColLossesFull),
          column(
            l10n.standingsColWarnings,
            l10n.standingsColWarningsFull,
            width: _warnings,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final points = !ref.watch(isCompetitionProvider(eventId));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _head(l10n, theme, points),
        for (final (i, row) in rows.indexed) ...[
          if (i > 0) const Divider(height: 1),
          _Row(
            row: row,
            points: points,
            onTap: onTap == null ? null : () => onTap!(row),
            selected: row.competitorId == selectedId,
          ),
        ],
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.row,
    required this.points,
    this.onTap,
    this.selected = false,
  });

  final StandingsRow row;
  final bool points;
  final VoidCallback? onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final name = row.teamNumber == null
        ? row.name
        : l10n.teamName(row.teamNumber!);
    return Semantics(
      label: [
        l10n.standingsPlace(row.position),
        name,
        if (points)
          l10n.standingsLine(row.wins, row.points, row.warnings)
        else
          l10n.standingsLineCompetition(row.wins, row.losses, row.warnings),
        if (row.offMatchWarnings > 0) l10n.standingsOffMatchLegend,
        if (row.note) l10n.standingsNoteLegend,
        if (row.tied) l10n.standingsTied,
        if (row.decided) l10n.standingsDecided,
      ].join('. '),
      button: onTap != null,
      selected: selected,
      excludeSemantics: true,
      child: Material(
        color: selected
            ? BracketyColors.of(context).actionContainer
            : Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.s),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.s),
          child: _line(context, l10n, theme, name),
        ),
      ),
    );
  }

  Widget _line(
    BuildContext context,
    AppLocalizations l10n,
    ThemeData theme,
    String name,
  ) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: AppSizes.touchTarget),
    child: Row(
      children: [
        SizedBox(
          width: StandingsTable._place,
          child: Text(
            l10n.standingsPlace(row.position),
            style: theme.textTheme.titleMedium,
          ),
        ),
        Expanded(
          child: _Name(row: row, name: name),
        ),
        _Number(row.wins),
        _Number(points ? row.points : row.losses),
        _Number(
          row.warnings,
          width: StandingsTable._warnings,
          flagged: row.offMatchWarnings > 0,
        ),
      ],
    ),
  );
}

/// The name, «desempatado» when the mat manager or a match placed it, the note's pencil and the tie.
class _Name extends StatelessWidget {
  const _Name({required this.row, required this.name});

  final StandingsRow row;
  final String name;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Row(
      spacing: AppSpacing.xs,
      children: [
        Flexible(
          child: Text(
            name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodyLarge,
          ),
        ),
        if (row.decided)
          Flexible(
            child: Text(
              l10n.standingsDecided,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        if (row.note)
          Icon(
            Icons.edit_note,
            size: 18,
            color: BracketyColors.of(context).action,
          ),
        if (row.tied)
          Tooltip(
            message: l10n.standingsTied,
            child: Icon(
              Icons.balance,
              size: 18,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
      ],
    );
  }
}

/// A figure of the table, right-aligned with even digits so the columns line up.
class _Number extends StatelessWidget {
  const _Number(
    this.value, {
    this.width = StandingsTable._number,
    this.flagged = false,
  });

  final int value;
  final double width;

  /// Some of them away from any match.
  final bool flagged;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    child: Row(
      mainAxisAlignment: MainAxisAlignment.end,
      spacing: 2,
      children: [
        if (flagged)
          Icon(Icons.flag, size: 14, color: BracketyColors.of(context).warning),
        Text(
          '$value',
          textAlign: TextAlign.end,
          style: Theme.of(context).textTheme.bodyLarge
              ?.copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
        ),
      ],
    ),
  );
}
