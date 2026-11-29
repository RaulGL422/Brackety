import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../match/data/match_view.dart';
import '../../match/ui/undo_text.dart';

/// The last referee actions, newest first; the one Undo takes back is marked.
class RecentActions extends StatelessWidget {
  const RecentActions({super.key, required this.view});

  final MatchView view;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final target = view.lastUndoable;
    final recent = view.timeline.reversed
        .where((e) => !e.automatic && e.action != MatchAction.undo)
        .take(3)
        .toList();
    if (recent.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.recentActions, style: text.labelMedium),
        for (final e in recent)
          Row(
            spacing: AppSpacing.s,
            children: [
              Text(clockText(e.clock), style: text.bodySmall),
              Expanded(
                child: Text(
                  _label(l10n, e),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: e.id != null && e.id == target?.id
                      ? text.bodyMedium?.copyWith(fontWeight: FontWeight.bold)
                      : text.bodyMedium?.copyWith(
                          decoration: e.undone
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                ),
              ),
              if (e.id != null && e.id == target?.id)
                const Icon(Icons.undo, size: 18),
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
