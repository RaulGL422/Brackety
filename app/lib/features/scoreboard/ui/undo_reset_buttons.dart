import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../match/data/match_view.dart';
import '../../match/ui/undo_text.dart';

/// Undo and, under it, what it takes back. Tonal grey with its own text colour: the theme gives
/// filled buttons the action colour, which the plain text colour did not read on.
class UndoButton extends StatelessWidget {
  const UndoButton({super.key, required this.view, required this.onAction});

  final MatchView view;
  final void Function(MatchAction action) onAction;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final target = view.review == null ? view.lastUndoable : null;
    // "Deshacer" and, under it, exactly what it takes back and at which match time.
    return FilledButton.tonalIcon(
      style: FilledButton.styleFrom(
        backgroundColor: scheme.secondaryContainer,
        foregroundColor: scheme.onSecondaryContainer,
        minimumSize: const Size(0, AppSizes.scoreTouchTarget),
      ),
      icon: const Icon(Icons.undo),
      label: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.undo,
              style: text.titleMedium?.copyWith(
                color: target == null ? null : scheme.onSecondaryContainer,
              ),
              maxLines: 1,
            ),
            if (target != null)
              Text(
                l10n.undoDetail(
                  undoTarget(l10n, target),
                  clockText(target.clock),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
              ),
          ],
        ),
      ),
      onPressed: target == null ? null : () => onAction(MatchAction.undo),
    );
  }
}

/// Back to the start position (grappling): the actions locked until another one are free again.
class ResetButton extends StatelessWidget {
  const ResetButton({super.key, required this.view, required this.onAction});

  final MatchView view;
  final void Function(MatchAction action) onAction;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scoring =
        view.started && view.endReason == null && view.review == null;
    return Tooltip(
      message: l10n.positionReset,
      excludeFromSemantics: true,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(
            AppSizes.scoreTouchTarget,
            AppSizes.scoreTouchTarget,
          ),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
        ),
        onPressed: scoring ? () => onAction(MatchAction.positionReset) : null,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.replay),
            FittedBox(
              child: Text(
                l10n.positionResetShort,
                semanticsLabel: l10n.positionReset,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
