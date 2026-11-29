import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../match/data/match_state.dart';

/// Why [action] is locked, in words; null when it is not.
String? lockText(
  AppLocalizations l10n,
  ScoringAction action,
  ActionLock? lock,
) => switch (lock) {
  null => null,
  ActionLock.requires => l10n.lockRequires(action.requires.join(', ')),
  ActionLock.locked =>
    action.repeat == Repeat.until
        ? l10n.lockUntil(action.unlockedBy.join(', '))
        : l10n.lockOnce,
};

/// "+N for Lucía: what did they do?": one button per action worth [value], the locked ones
/// off with the reason. The label of the one chosen, or null when the sheet is closed.
Future<String?> chooseAction(
  BuildContext context, {
  required int value,
  required String cornerTitle,
  required CompetitorColor color,
  required List<ScoringAction> actions,
  required Map<String, ActionLock> locks,
}) {
  final l10n = AppLocalizations.of(context);
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.m,
          0,
          AppSpacing.m,
          AppSpacing.m,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.s,
          children: [
            Text(
              l10n.chooseActionTitle(value, cornerTitle),
              style: Theme.of(context).textTheme.titleLarge,
            ),
            for (final a in actions)
              _Choice(
                action: a,
                color: color,
                lock: lockText(l10n, a, locks[a.label]),
              ),
            TextButton(
              style: TextButton.styleFrom(
                minimumSize: const Size(0, AppSizes.touchTarget),
              ),
              onPressed: () => Navigator.of(context).pop(),
              child: Text(CoreLocalizations.of(context).cancel),
            ),
          ],
        ),
      ),
    ),
  );
}

class _Choice extends StatelessWidget {
  const _Choice({required this.action, required this.color, this.lock});

  final ScoringAction action;
  final CompetitorColor color;
  final String? lock;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final lock = this.lock;
    if (lock != null) {
      return OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, AppSizes.scoreTouchTarget),
          alignment: AlignmentDirectional.centerStart,
        ),
        onPressed: null,
        icon: const Icon(Icons.lock_outline),
        label: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(action.label, style: text.titleMedium),
            Text(lock, style: text.bodyMedium),
          ],
        ),
      );
    }
    return FilledButton(
      style: FilledButton.styleFrom(
        backgroundColor: color.color,
        foregroundColor: color.onColor,
        minimumSize: const Size(0, AppSizes.scoreTouchTarget),
        alignment: AlignmentDirectional.centerStart,
        textStyle: text.titleLarge,
      ),
      onPressed: () => Navigator.of(context).pop(action.label),
      child: Text(action.label),
    );
  }
}
