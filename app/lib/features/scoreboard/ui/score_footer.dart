import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../match/data/match_view.dart';
import '../../match/ui/undo_text.dart';
import 'scoreboard_text.dart';

/// The foot of Raul's design (2026-11-30): what the referee needs to read ("Último: +1
/// Derribar, Lucía", "Llama a los dos al tapiz"…) and the correction at hand: Deshacer while
/// it goes on; Corregir on a tie waiting for the referee ([onCorrect]: the points again) and
/// once finished ([onReopen]).
class ScoreFooter extends StatelessWidget {
  const ScoreFooter({
    super.key,
    required this.view,
    required this.over,
    required this.onUndo,
    required this.onCorrect,
    required this.onReopen,
  });

  final MatchView view;
  final bool over;
  final VoidCallback onUndo;
  final VoidCallback onCorrect;
  final VoidCallback onReopen;

  // Corregir once finished or on a tie for the referee; Deshacer while it goes on, saying
  // what it takes back; nothing before the start.
  (String?, VoidCallback?, String?) _action(AppLocalizations l10n) {
    if (view.finished) return (l10n.correct, onReopen, l10n.reopenMatch);
    if (view.needsRefereeDecision || view.needsExtraTime) {
      return (l10n.correct, onCorrect, null);
    }
    if (!view.started) return (null, null, null);
    final target = view.review == null ? view.lastUndoable : null;
    return (
      l10n.undo,
      target == null ? null : onUndo,
      target == null
          ? null
          : l10n.undoDetail(undoTarget(l10n, target), clockText(target.clock)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final text = footerText(l10n, view, over: over);
    final (label, onPressed, semantics) = _action(l10n);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s),
      child: Material(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppRadius.m),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.m,
              AppSpacing.xs,
              AppSpacing.s,
              AppSpacing.xs,
            ),
            child: Row(
              spacing: AppSpacing.s,
              children: [
                Expanded(
                  child: Text(
                    text,
                    maxLines: MediaQuery.textScalerOf(context).scale(14) > 20
                        ? 1
                        : 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
                if (label != null) _button(scheme, label, onPressed, semantics),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _button(
    ColorScheme scheme,
    String label,
    VoidCallback? onPressed,
    String? semantics,
  ) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 140),
    child: OutlinedButton(
      style: OutlinedButton.styleFrom(
        foregroundColor: scheme.onSurface,
        side: BorderSide(
          color: scheme.onSurface.withValues(
            alpha: onPressed == null ? 0.38 : 1,
          ),
          width: 2,
        ),
        minimumSize: const Size(0, AppSizes.touchTarget),
      ),
      onPressed: onPressed,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(label, semanticsLabel: semantics),
      ),
    ),
  );
}
