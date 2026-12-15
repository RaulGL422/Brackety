import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../match/data/match_view.dart';
import '../../match/ui/undo_text.dart';
import 'board_scale.dart';

/// The last mat manager actions, newest first; the one Undo takes back is marked.
class RecentActions extends StatelessWidget {
  const RecentActions({super.key, required this.view});

  final MatchView view;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final k = BoardScale.of(context);
    final row = text.bodyLarge?.copyWith(fontSize: 15 * k);
    final target = view.lastUndoable;
    final recent = view.timeline.reversed
        .where((e) => !e.automatic && e.action != MatchAction.undo)
        .take(3)
        .toList();
    if (recent.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.xs * k,
      children: [
        Text(
          l10n.recentActions,
          style: text.labelLarge?.copyWith(
            fontSize: 14 * k,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        for (final e in recent)
          Row(
            spacing: AppSpacing.m * k,
            children: [
              Text(
                clockText(e.clock),
                style: row?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              Expanded(
                child: Text(
                  _label(l10n, e),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: e.id != null && e.id == target?.id
                      ? row?.copyWith(fontWeight: FontWeight.bold)
                      : row?.copyWith(
                          decoration: e.undone
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                ),
              ),
              if (e.id != null && e.id == target?.id)
                Icon(Icons.undo, size: 20 * k),
            ],
          ),
      ],
    );
  }

  static String _label(AppLocalizations l10n, TimelineEntry e) =>
      switch (e.action) {
        MatchAction.start => l10n.tlStart,
        MatchAction.stop => l10n.tlStop,
        MatchAction.finish => l10n.tlFinish,
        _ => undoTarget(l10n, e),
      };
}
