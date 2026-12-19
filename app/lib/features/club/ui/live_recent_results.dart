import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/status_tag.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/mat_overview.dart';
import '../../match/data/match_view.dart' show EndReason;
import '../../match/ui/timeline_list.dart' show endLabel;
import '../../match/ui/winner_tag.dart';
import 'live_mat_card.dart' show matchGroupName, matchTestName;

/// The last finished matches of every mat, newest first: who won beside each name, as on the mat
/// manager's board and the group sheet, so a disqualification or a decided tie reads right.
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

  /// Null: every mat.
  int? _mat;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final all = [
      for (final m in widget.mats)
        for (final r in m.recent) (mat: m.number, result: r),
    ]..sort((a, b) => b.result.finishedAt.compareTo(a.result.finishedAt));
    final mats = {for (final r in all) r.mat}.toList()..sort();
    final results = [
      for (final r in all)
        if (_mat == null || r.mat == _mat) r,
    ];
    void pick(int? mat) => setState(() {
      _mat = mat;
      _shown = _step;
    });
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
            if (mats.length > 1)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.l,
                  AppSpacing.s,
                  AppSpacing.l,
                  0,
                ),
                child: Wrap(
                  spacing: AppSpacing.s,
                  runSpacing: AppSpacing.s,
                  children: [
                    ChoiceChip(
                      label: Text(l10n.liveRecentAllMats),
                      selected: _mat == null,
                      onSelected: (_) => pick(null),
                    ),
                    for (final mat in mats)
                      ChoiceChip(
                        label: Text(l10n.matShort(mat)),
                        selected: _mat == mat,
                        onSelected: (_) => pick(mat),
                      ),
                  ],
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
    final scheme = theme.colorScheme;
    final time = DateFormat.Hm(Localizations.localeOf(context).toLanguageTag());
    final m = result.match;
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    final length =
        '${result.length.inMinutes}:${(result.length.inSeconds % 60).toString().padLeft(2, '0')}';
    final disqualified = switch (result.disqualified) {
      CompetitorSide.red => m.red,
      CompetitorSide.blue => m.blue,
      null => null,
    };
    final tag = switch (result.endReason) {
      _ when disqualified != null => StatusTag(
        icon: Icons.block,
        label: l10n.liveTagDisqualified,
        fill: scheme.errorContainer,
        ink: scheme.onErrorContainer,
      ),
      EndReason.matManager => StatusTag(
        icon: Icons.gavel,
        label: l10n.liveTagMatManager,
        fill: scheme.secondaryContainer,
        ink: scheme.onSecondaryContainer,
      ),
      _ => null,
    };
    final how = [
      if (disqualified != null)
        l10n.liveResultDisqualified(disqualified)
      else if (result.winner == null)
        l10n.liveResultDraw
      else if (result.endReason != null)
        endLabel(l10n, result.endReason),
      l10n.liveResultLength(length),
    ].join(' · ');
    return MergeSemantics(
      child: InkWell(
        onTap: result.matchId == null
            ? null
            : () => context.push('/club/matches/${result.matchId}'),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.l,
            vertical: AppSpacing.m,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.xs,
            children: [
              Wrap(
                spacing: AppSpacing.s,
                runSpacing: AppSpacing.xs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    time.format(result.finishedAt),
                    style: theme.textTheme.labelLarge,
                  ),
                  Text(l10n.matShort(mat), style: muted),
                  Text(matchGroupName(l10n, m), style: muted),
                  if (matchTestName(l10n, m) case final test?)
                    Text(test, style: muted),
                  ?tag,
                ],
              ),
              ResultLine(
                color: CompetitorColor.red.color,
                name: m.red,
                score: m.redScore,
                winner: result.winner == CompetitorSide.red,
              ),
              ResultLine(
                color: CompetitorColor.blue.color,
                name: m.blue,
                score: m.blueScore,
                winner: result.winner == CompetitorSide.blue,
              ),
              Text(how, style: muted),
            ],
          ),
        ),
      ),
    );
  }
}
