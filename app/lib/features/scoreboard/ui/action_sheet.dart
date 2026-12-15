import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../match/data/match_state.dart';
import 'board_scale.dart';
import 'score_sheet.dart';
import 'scoreboard_text.dart';

/// Why [action] is locked, in words; null when it is not.
String? lockText(
  AppLocalizations l10n,
  ScoringAction action,
  ActionBlock? block,
) => switch (block?.lock) {
  null => null,
  ActionLock.requires => l10n.lockMissing(orList(l10n, block!.missing)),
  ActionLock.locked =>
    action.repeat == Repeat.until
        ? l10n.lockUntil(action.unlockedBy.join(', '))
        : l10n.lockOnce,
};

/// "+N for Lucía: what did they do?": one button per action worth [value], the locked ones
/// off with the reason. A centred dialog in two columns on a wide screen, a sheet from the
/// bottom on a phone (Raul, 2026-12-08: always asked, whatever the number of actions). The label
/// of the one chosen, or null when it is closed.
Future<String?> chooseAction(
  BuildContext context, {
  required int value,
  required String cornerTitle,
  required CompetitorColor color,
  required List<ScoringAction> actions,
  required Map<String, ActionBlock> locks,
}) {
  final l10n = AppLocalizations.of(context);
  final k = BoardScale.of(context);
  Widget choices(BuildContext context, int columns) {
    final buttons = [
      for (final a in actions)
        _Choice(
          value: value,
          action: a,
          color: color,
          scale: k,
          lock: lockText(l10n, a, locks[a.label]),
        ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s * k,
      children: [
        Text(
          l10n.chooseActionTitle(value, cornerTitle),
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(fontSize: 22 * k),
        ),
        Text(
          l10n.chooseActionHint,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontSize: 15 * k,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        SizedBox(height: AppSpacing.xs * k),
        for (var i = 0; i < buttons.length; i += columns)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.s * k,
              children: [
                for (var j = i; j < i + columns; j++)
                  Expanded(
                    child: j < buttons.length
                        ? buttons[j]
                        : const SizedBox.shrink(),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  if (MediaQuery.sizeOf(context).width < _dialogFrom) {
    return showScoreSheet<String>(
      context,
      (context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s,
        children: [
          choices(context, 1),
          TextButton(
            style: TextButton.styleFrom(
              minimumSize: const Size(0, AppSizes.touchTarget),
            ),
            onPressed: () => Navigator.of(context).pop(),
            child: Text(CoreLocalizations.of(context).cancel),
          ),
        ],
      ),
    );
  }
  return showDialog<String>(
    context: context,
    builder: (context) => Dialog(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 560 * k),
        child: SingleChildScrollView(
          padding: EdgeInsets.all(AppSpacing.l * k),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.m * k,
            children: [
              choices(context, actions.length > 1 ? 2 : 1),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    minimumSize: Size(120 * k, AppSizes.touchTarget * k),
                    textStyle: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontSize: 17 * k),
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(CoreLocalizations.of(context).cancel),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// From this width the actions open in a dialog instead of a sheet.
const _dialogFrom = 720.0;

/// "+2 Derribo" in the corner's colour; a locked one outlined, with the padlock and why.
class _Choice extends StatelessWidget {
  const _Choice({
    required this.value,
    required this.action,
    required this.color,
    required this.scale,
    this.lock,
  });

  final int value;
  final ScoringAction action;
  final CompetitorColor color;
  final double scale;
  final String? lock;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final k = scale;
    final lock = this.lock;
    final height = AppSizes.scoreTouchTarget * k;
    if (lock != null) return _locked(text, lock, height);
    return FilledButton(
      style: FilledButton.styleFrom(
        backgroundColor: color.color,
        foregroundColor: color.onColor,
        minimumSize: Size(0, height),
        padding: EdgeInsets.symmetric(horizontal: AppSpacing.m * k),
        alignment: AlignmentDirectional.centerStart,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.m),
        ),
      ),
      onPressed: () => Navigator.of(context).pop(action.label),
      child: Row(
        spacing: AppSpacing.m * k,
        children: [
          Text(
            '+$value',
            style: text.headlineMedium?.copyWith(
              color: color.onColor,
              fontSize: 34 * k,
              height: 1,
            ),
          ),
          Flexible(
            child: Text(
              action.label,
              style: text.titleLarge?.copyWith(
                color: color.onColor,
                fontSize: 20 * k,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Off, with the padlock and why: "Hasta Montada o un reinicio".
  Widget _locked(TextTheme text, String lock, double height) {
    final k = scale;
    return OutlinedButton.icon(
      style: OutlinedButton.styleFrom(
        minimumSize: Size(0, height),
        alignment: AlignmentDirectional.centerStart,
      ),
      onPressed: null,
      icon: Icon(Icons.lock_outline, size: 24 * k),
      label: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '+$value ${action.label}',
            style: text.titleMedium?.copyWith(fontSize: 17 * k),
          ),
          Text(lock, style: text.bodyMedium?.copyWith(fontSize: 15 * k)),
        ],
      ),
    );
  }
}
