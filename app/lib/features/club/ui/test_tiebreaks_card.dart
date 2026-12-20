import 'package:flutter/material.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/podium_rules.dart';
import '../../match/data/scoring.dart';
import 'action_dialog.dart';
import 'participant_sheet_parts.dart' show SheetCard;
import 'podium_fields.dart';

/// A test's tiebreakers, in order, and its own ties rules if it has them.
class TestTiebreaksCard extends StatelessWidget {
  const TestTiebreaksCard({
    super.key,
    required this.tiebreaks,
    required this.tie,
    required this.onPick,
    required this.onTie,
  });

  final List<Tiebreak> tiebreaks;
  final PodiumRules? tie;
  final VoidCallback onPick;
  final ValueChanged<PodiumRules?> onTie;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SheetCard(
      title: l10n.testTiebreaks,
      children: [
        Text(
          tiebreaks.isEmpty
              ? l10n.testTiebreaksNone
              : [
                  for (final (i, t) in tiebreaks.indexed)
                    '${i + 1}. ${tiebreakName(l10n, t)}',
                ].join('\n'),
        ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: OutlinedButton(
            onPressed: onPick,
            child: Text(l10n.testTiebreakAdd),
          ),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.testOwnTies),
          subtitle: Text(
            tie == null ? l10n.testOwnTiesOff : l10n.testOwnTiesOn,
          ),
          value: tie != null,
          onChanged: (on) => onTie(on ? PodiumRules.standard : null),
        ),
        if (tie case final tie?) TieFields(value: tie, onChanged: onTie),
      ],
    );
  }
}
