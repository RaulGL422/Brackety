import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../match/data/match_view.dart';
import 'score_sheet.dart';
import 'scoreboard_text.dart';

/// "¿Finalizar el combate?" (TN-6, option 1): who wins and how, before the one step that only
/// Corregir takes back. True to finish.
Future<bool> confirmFinish(BuildContext context, MatchView view) async {
  final l10n = AppLocalizations.of(context);
  final winner = view.winner;
  final finished = await showScoreSheet<bool>(context, (context) {
    final text = Theme.of(context).textTheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s,
      children: [
        Text(l10n.finishConfirmTitle, style: text.titleLarge),
        Text(resultNote(l10n, view), style: text.bodyLarge),
        Text(
          l10n.finishConfirmNote,
          style: text.bodyMedium?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(0, 60)),
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(
            winner == null
                ? l10n.stripFinish
                : l10n.finishConfirmWins(shortName(l10n, view.corner(winner))),
          ),
        ),
        TextButton(
          style: TextButton.styleFrom(minimumSize: const Size(0, 52)),
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.finishConfirmBack),
        ),
      ],
    );
  });
  return finished ?? false;
}
