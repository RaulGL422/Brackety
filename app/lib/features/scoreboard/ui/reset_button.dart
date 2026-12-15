import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../match/data/match_view.dart';
import 'board_scale.dart';

/// Back to the start position (grappling): the actions locked until another one are free again.
/// [wide]: the icon beside the whole name (the landscape column); otherwise over "Reiniciar".
class ResetButton extends StatelessWidget {
  const ResetButton({
    super.key,
    required this.view,
    required this.onAction,
    this.wide = false,
  });

  final MatchView view;
  final void Function(MatchAction action) onAction;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ink = Theme.of(context).colorScheme.onSurface;
    final k = BoardScale.of(context);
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
          child: wide
              ? Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: AppSpacing.s,
                  children: [
                    Icon(Icons.replay, size: 24 * k),
                    Text(
                      l10n.positionReset,
                      style: TextStyle(
                        fontSize: 17 * k,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.replay),
                    Text(
                      l10n.positionResetShort,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                      semanticsLabel: l10n.positionReset,
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
