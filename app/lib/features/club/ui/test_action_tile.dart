import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../match/data/scoring.dart';

/// «Montada lateral · 3 · Quitar», and how often and after what, when it has limits.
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
      title: Text(action.label),
      subtitle: limits.isEmpty ? null : Text(limits.join('\n')),
      onTap: onTap,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.m,
        children: [
          Text(
            '${action.value}',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          IconButton.outlined(
            tooltip: l10n.actionRemove,
            icon: const Icon(Icons.delete_outline),
            onPressed: onRemove,
          ),
        ],
      ),
    );
  }
}
