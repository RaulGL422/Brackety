import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../match/data/match_view.dart';

/// Back to the start position (grappling): the actions locked until another one are free again.
class ResetButton extends StatelessWidget {
  const ResetButton({super.key, required this.view, required this.onAction});

  final MatchView view;
  final void Function(MatchAction action) onAction;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ink = Theme.of(context).colorScheme.onSurface;
    final scoring =
        view.started && view.endReason == null && view.review == null;
    return Tooltip(
      message: l10n.positionReset,
      excludeFromSemantics: true,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          foregroundColor: ink,
          side: BorderSide(color: ink, width: 2),
          minimumSize: const Size(56, 56),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
        ),
        onPressed: scoring ? () => onAction(MatchAction.positionReset) : null,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.replay),
              Text(
                l10n.positionResetShort,
                style: const TextStyle(fontSize: 11),
                semanticsLabel: l10n.positionReset,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
