import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/mat_overview.dart';
import 'day_timeline.dart';

/// On a phone: each mat with its end and its groups in order; the played ones folded into a line.
class MatAgenda extends StatelessWidget {
  const MatAgenda({super.key, required this.mats});

  final List<MatOverview> mats;

  @override
  Widget build(BuildContext context) {
    final rows = mats.where((m) => m.timeline.isNotEmpty).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, mat) in rows.indexed) ...[
          if (i > 0) const Divider(height: AppSpacing.xl),
          MatForecast(mat: mat),
        ],
      ],
    );
  }
}

/// One mat's day as a list: what it played, what is under way and what follows, with its end.
/// [inCard]: inside the mat's own card, so titled «Previsión» instead of with the mat.
class MatForecast extends StatelessWidget {
  const MatForecast({super.key, required this.mat, this.inCard = false});

  final MatOverview mat;
  final bool inCard;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final time = DateFormat.Hm(Localizations.localeOf(context).toLanguageTag());
    final done = mat.timeline.where((s) => s.state == StretchState.done);
    final ahead = mat.timeline.where((s) => s.state != StretchState.done);
    final busy = mat.matchInProgress || mat.pendingMatches > 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MergeSemantics(
          child: Row(
            spacing: AppSpacing.m,
            children: [
              Text(
                inCard ? l10n.liveForecast : l10n.matTitle(mat.number),
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              // The end on the right; it wraps there when the text is large.
              Expanded(
                child: Text(
                  busy
                      ? l10n.liveAgendaEnds(time.format(mat.estimatedEnd))
                      : l10n.liveStateDone,
                  textAlign: TextAlign.end,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (done.isNotEmpty)
          _AgendaLine(
            icon: Icons.check_circle_outline,
            title: l10n.liveAgendaDone(done.length),
            muted: true,
          ),
        for (final s in ahead)
          _AgendaLine(
            icon: s.state == StretchState.live
                ? Icons.play_circle
                : Icons.schedule,
            title: stretchName(l10n, s),
            detail:
                '${stretchStateText(l10n, s.state)}, ${l10n.liveAgendaTimes(time.format(s.from), time.format(s.to))}',
            trailing: l10n.liveOf(s.played, s.matches),
            strong: s.state == StretchState.live,
          ),
      ],
    );
  }
}

class _AgendaLine extends StatelessWidget {
  const _AgendaLine({
    required this.icon,
    required this.title,
    this.detail,
    this.trailing,
    this.muted = false,
    this.strong = false,
  });

  final IconData icon;
  final String title;
  final String? detail;
  final String? trailing;
  final bool muted;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = muted
        ? theme.colorScheme.onSurfaceVariant
        : theme.colorScheme.onSurface;
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.only(top: AppSpacing.s),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(width: AppSpacing.s),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: color,
                      fontWeight: strong ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                  if (detail != null)
                    Text(
                      detail!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
            if (trailing != null) ...[
              const SizedBox(width: AppSpacing.s),
              Text(trailing!, style: theme.textTheme.bodySmall),
            ],
          ],
        ),
      ),
    );
  }
}
