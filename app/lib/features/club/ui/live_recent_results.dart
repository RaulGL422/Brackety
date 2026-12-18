import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/mat_overview.dart';

/// The day: its state and since when, matches disputed of all, the expected end and the mats in
/// use; finishing it (or reopening it) closes the card, away from what is touched often.
class RecentResults extends StatefulWidget {
  const RecentResults({super.key, required this.mats});

  final List<MatOverview> mats;

  @override
  State<RecentResults> createState() => _RecentResultsState();
}

class _RecentResultsState extends State<RecentResults> {
  /// Five at first so the cards below stay in reach; «Ver más» adds five (Raul, 2026-12-15).
  static const _step = 5;
  var _shown = _step;

  @override
  Widget build(BuildContext context) {
    final mats = widget.mats;
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final results = [
      for (final m in mats)
        for (final r in m.recent) (mat: m.number, result: r),
    ]..sort((a, b) => b.result.finishedAt.compareTo(a.result.finishedAt));
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.l),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.l),
              child: Semantics(
                header: true,
                child: Text(
                  l10n.liveRecentTitle,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.s),
            if (results.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.l),
                child: Text(
                  l10n.liveRecentEmpty,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            for (final (i, r) in results.take(_shown).indexed) ...[
              if (i > 0) const Divider(height: 1),
              _ResultRow(mat: r.mat, result: r.result),
            ],
            if (results.length > _shown) ...[
              const Divider(height: 1),
              TextButton.icon(
                style: TextButton.styleFrom(alignment: Alignment.centerLeft),
                onPressed: () => setState(() => _shown += _step),
                icon: const Icon(Icons.expand_more),
                label: Text(l10n.liveRecentMore(results.length - _shown)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ResultRow extends StatelessWidget {
  const _ResultRow({required this.mat, required this.result});

  final int mat;
  final MatResult result;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final time = DateFormat.Hm(Localizations.localeOf(context).toLanguageTag());
    final m = result.match;
    final redWon = result.winner == CompetitorSide.red;
    final (winner, loser, high, low) = redWon || result.winner == null
        ? (m.red, m.blue, m.redScore, m.blueScore)
        : (m.blue, m.red, m.blueScore, m.redScore);
    final length =
        '${result.length.inMinutes}:${(result.length.inSeconds % 60).toString().padLeft(2, '0')}';
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return MergeSemantics(
      child: ListTile(
        minLeadingWidth: 56,
        onTap: result.matchId == null
            ? null
            : () => context.push('/club/matches/${result.matchId}'),
        leading: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              time.format(result.finishedAt),
              style: theme.textTheme.labelLarge,
            ),
            Text(l10n.matShort(mat), style: muted),
          ],
        ),
        title: Text(
          result.winner == null ? l10n.liveResultDraw(winner, loser) : winner,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Text(
          [
            if (result.winner != null) l10n.liveResultBeat(loser),
            l10n.liveResultLength(length),
          ].join('\n'),
          style: muted,
        ),
        trailing: Text(
          '$high–$low',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
