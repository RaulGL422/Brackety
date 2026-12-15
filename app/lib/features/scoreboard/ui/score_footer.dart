import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../match/data/match_view.dart';
import '../../match/ui/undo_text.dart';
import 'board_scale.dart';
import 'scoreboard_text.dart';
import 'strip_buttons.dart';

/// The foot (TN-6, option 1, Raul 2026-11-30): what the mat manager needs to read ("Último: +1
/// Derribar, Lucía", "Llama a los dos al tapiz"…) and, under it, the moment's action on the
/// left and the correction always on the right, where the thumb goes by habit: Deshacer while
/// it goes on (off before the start); Corregir on a tie waiting for the mat manager ([onCorrect]:
/// the points again) and once finished ([onReopen]). [stacked]: the column beside the corners
/// with height to spare: the action big and the correction under it, both full width (Raul,
/// 2026-12-08).
class ScoreFooter extends StatelessWidget {
  const ScoreFooter({
    super.key,
    required this.view,
    required this.over,
    required this.onAction,
    required this.onNext,
    required this.onCorrect,
    required this.onReopen,
    this.stacked = false,
  });

  final MatchView view;
  final bool over;
  final void Function(MatchAction action) onAction;
  final VoidCallback onNext;
  final VoidCallback onCorrect;
  final VoidCallback onReopen;
  final bool stacked;

  /// The foot's height in portrait: two lines of text and the buttons.
  static const height = 108.0;

  (String, IconData, VoidCallback?, String?) _correction(
    AppLocalizations l10n,
  ) {
    if (view.finished) {
      return (l10n.correct, Icons.edit_outlined, onReopen, l10n.reopenMatch);
    }
    if (view.needsMatManagerDecision || view.needsExtraTime) {
      return (l10n.correct, Icons.edit_outlined, onCorrect, null);
    }
    final target = view.started && view.review == null
        ? view.lastUndoable
        : null;
    return (
      l10n.undo,
      Icons.undo,
      target == null ? null : () => onAction(MatchAction.undo),
      target == null
          ? null
          : l10n.undoDetail(undoTarget(l10n, target), clockText(target.clock)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final k = BoardScale.of(context);
    final text = footerText(l10n, view, over: over);
    final main = MainButton.of(view, over, onAction, onNext);
    final (label, icon, onPressed, semantics) = _correction(l10n);
    final correction = _Correction(
      label: label,
      icon: icon,
      semantics: semantics,
      onPressed: onPressed,
    );
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: stacked ? 0 : AppSpacing.s),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: (stacked ? AppSpacing.s : AppSpacing.xs) * k,
        children: [
          if (text.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
              child: Text(
                text,
                maxLines: MediaQuery.textScalerOf(context).scale(14) > 20
                    ? 1
                    : 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontSize: (stacked ? 16 : 14) * k,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          if (stacked) ...[
            ?main?.withHeight(80 * k),
            SizedBox(height: 60 * k, child: correction),
          ] else
            SizedBox(
              height: footButtonHeight * k,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.s,
                children: [
                  Expanded(
                    child:
                        main?.withHeight(footButtonHeight * k) ??
                        const SizedBox.shrink(),
                  ),
                  SizedBox(width: 140 * k, child: correction),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Deshacer or Corregir: an icon before its word, outlined.
class _Correction extends StatelessWidget {
  const _Correction({
    required this.label,
    required this.icon,
    required this.semantics,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final String? semantics;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final k = BoardScale.of(context);
    return OutlinedButton(
      style: OutlinedButton.styleFrom(
        backgroundColor: scheme.surfaceContainerLow,
        foregroundColor: scheme.onSurface,
        side: BorderSide(
          color: scheme.onSurface.withValues(
            alpha: onPressed == null ? 0.38 : 1,
          ),
          width: 2,
        ),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      ),
      onPressed: onPressed,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.s,
          children: [
            Icon(icon, size: 24 * k),
            Text(
              label,
              semanticsLabel: semantics,
              style: TextStyle(fontSize: 17 * k, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}
