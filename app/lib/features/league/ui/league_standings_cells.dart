import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

import '../../../core/medal.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../data/league_models.dart';

/// A phase's cell: played (its points), absent («–») or still to play («·»).
sealed class LeagueCell {}

class PlayedCell extends LeagueCell {
  PlayedCell(this.points);

  final PhasePoints points;
}

class AbsentCell extends LeagueCell {}

class ComingCell extends LeagueCell {}

class LeaguePlace extends StatelessWidget {
  const LeaguePlace({super.key, required this.row, required this.size});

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

class LeaguePhaseCell extends StatelessWidget {
  const LeaguePhaseCell({super.key, required this.cell, required this.wide});

  final LeagueCell cell;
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
      PlayedCell(:final points) => (
        '${points.attendance + points.matches}',
        '${points.attendance} + ${points.matches}',
        theme.textTheme.bodyLarge?.copyWith(
          fontWeight: wide ? FontWeight.w700 : null,
        ),
      ),
      AbsentCell() => ('–', l10n.leagueAbsent, faint),
      ComingCell() => ('·', '', faint),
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
class LeagueFlag extends StatelessWidget {
  const LeagueFlag({super.key, required this.label, required this.serious});

  static LeagueFlag? of(AppLocalizations l10n, LeagueStandingRow row) =>
      row.disqualifications > 0
      ? LeagueFlag(
          label: l10n.leagueDisqualifiedShort(row.disqualifications),
          serious: true,
        )
      : row.warnings > 0
      ? LeagueFlag(
          label: l10n.leagueWarningsShort(row.warnings),
          serious: false,
        )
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
