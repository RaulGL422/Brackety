import 'package:flutter/material.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/settings_input.dart';

/// A test's warning reasons: the event's, or its own list typed one per line.
class TestReasonFields extends StatelessWidget {
  const TestReasonFields({
    super.key,
    required this.own,
    required this.controller,
    required this.eventReasons,
    required this.onOwn,
  });

  final bool own;
  final TextEditingController controller;
  final List<String> eventReasons;
  final ValueChanged<bool> onOwn;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.testOwnReasons),
          subtitle: Text(own ? l10n.testOwnReasonsOn : l10n.testOwnReasonsOff),
          value: own,
          onChanged: onOwn,
        ),
        if (own)
          TextFormField(
            controller: controller,
            decoration: InputDecoration(
              labelText: l10n.testReasons,
              helperText: l10n.testReasonsHint,
              helperMaxLines: 3,
            ),
            minLines: 3,
            maxLines: 10,
            validator: (v) {
              final reasons = reasonLines(v ?? '');
              return reasons.length > 20 || reasons.any((r) => r.length > 60)
                  ? l10n.testReasonsInvalid
                  : null;
            },
          )
        else
          Text(
            eventReasons.join(' · '),
            style: Theme.of(context).textTheme.bodySmall,
          ),
      ],
    );
  }
}
