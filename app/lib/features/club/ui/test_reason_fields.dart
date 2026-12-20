import 'package:flutter/material.dart';

import '../../../l10n/gen/app_localizations.dart';
import 'choice_tile.dart';
import 'reason_tags.dart';

/// A test's warning reasons: the event's, or its own as tags, with the event's too if it says so.
class TestReasonFields extends StatelessWidget {
  const TestReasonFields({
    super.key,
    required this.own,
    required this.reasons,
    required this.general,
    required this.eventReasons,
    required this.onOwn,
    required this.onReasons,
    required this.onGeneral,
  });

  final bool own;
  final List<String> reasons;
  final bool general;
  final List<String> eventReasons;
  final ValueChanged<bool> onOwn;
  final ValueChanged<List<String>> onReasons;
  final ValueChanged<bool> onGeneral;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.testReasons, style: theme.textTheme.titleMedium),
        TwoChoices(
          first: l10n.testReasonsEvent,
          firstHint: l10n.testOwnReasonsOff,
          other: l10n.testOwnReasons,
          otherHint: l10n.testOwnReasonsOn,
          second: own,
          onChanged: onOwn,
        ),
        if (own) ...[
          ReasonTags(reasons: reasons, onChanged: onReasons),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: Text(l10n.testReasonsAlsoGeneral),
            subtitle: Text(eventReasons.join(' · ')),
            value: general,
            onChanged: (on) => onGeneral(on!),
          ),
        ] else
          Text(eventReasons.join(' · '), style: theme.textTheme.bodySmall),
      ],
    );
  }
}
