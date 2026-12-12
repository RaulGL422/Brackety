import 'package:flutter/material.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../match/data/scoring.dart';

/// "+3 Montada lateral", and how often and after what, when it has limits.
class TestActionTile extends StatelessWidget {
  const TestActionTile({
    super.key,
    required this.action,
    required this.onTap,
    required this.onRemove,
  });

  final ScoringAction action;
  final VoidCallback onTap;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final limits = [
      if (action.repeat == Repeat.once) l10n.lockOnce,
      if (action.repeat == Repeat.until)
        action.unlockedBy.isEmpty
            ? l10n.repeatUntil
            : l10n.lockUntil(action.unlockedBy.join(', ')),
      if (action.requires.isNotEmpty)
        l10n.lockRequires(action.requires.join(', ')),
    ];
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text('+${action.value} ${action.label}'),
      subtitle: limits.isEmpty ? null : Text(limits.join('\n')),
      onTap: onTap,
      trailing: IconButton(
        tooltip: l10n.actionRemove,
        icon: const Icon(Icons.delete_outline),
        onPressed: onRemove,
      ),
    );
  }
}
