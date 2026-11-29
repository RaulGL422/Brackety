import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

import '../../../l10n/gen/app_localizations.dart';

/// [+N|−N] side by side: the − outlined and narrower, so it is not pressed instead of the +.
/// [labels]: what the value is for, said to screen readers and in the tooltip; null for tambo.
/// [lock]: why none of the value's actions can be scored now; the + then shows a padlock
/// instead of looking merely off, and the − still corrects.
class PointPair extends StatelessWidget {
  const PointPair({
    super.key,
    required this.value,
    required this.labels,
    required this.cornerLabel,
    required this.color,
    required this.height,
    required this.style,
    required this.onAdd,
    required this.onRemove,
    this.lock,
  });

  final int value;
  final String? labels;
  final String cornerLabel;
  final CompetitorColor color;
  final double height;
  final ButtonStyle style;
  final VoidCallback? onAdd;
  final VoidCallback? onRemove;
  final String? lock;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final removeLabel = l10n.removePointsFor(value, cornerLabel);
    final enabled = onRemove != null;
    return Row(
      spacing: AppSpacing.xs,
      children: [
        Expanded(flex: 3, child: _add(context, l10n)),
        Expanded(
          flex: 2,
          child: Tooltip(
            message: removeLabel,
            excludeFromSemantics: true,
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: color.onColor,
                disabledForegroundColor: color.onColor.withValues(alpha: 0.38),
                side: BorderSide(
                  color: color.onColor.withValues(alpha: enabled ? 1 : 0.38),
                  width: 2,
                ),
                minimumSize: Size(0, height),
                padding: EdgeInsets.zero,
                textStyle: Theme.of(context).textTheme.headlineSmall,
              ),
              onPressed: onRemove,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  '−$value',
                  maxLines: 1,
                  semanticsLabel: removeLabel,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _add(BuildContext context, AppLocalizations l10n) {
    final labels = this.labels;
    final lock = this.lock;
    if (lock != null) {
      final said = l10n.lockedAction('+$value ${labels ?? ''}'.trim(), lock);
      // Dashed would need a painter: a full-strength outline and a padlock say "not yet".
      return Tooltip(
        message: said,
        excludeFromSemantics: true,
        child: Semantics(
          label: said,
          button: true,
          enabled: false,
          excludeSemantics: true,
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              disabledForegroundColor: color.onColor,
              side: BorderSide(color: color.onColor, width: 2),
              minimumSize: Size(0, height),
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
              textStyle: Theme.of(context).textTheme.headlineSmall,
            ),
            onPressed: null,
            icon: const Icon(Icons.lock_outline),
            label: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text('+$value', maxLines: 1),
            ),
          ),
        ),
      );
    }
    final button = FilledButton(
      style: style,
      onPressed: onAdd,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          '+$value',
          maxLines: 1,
          semanticsLabel: labels == null
              ? l10n.addPointFor(cornerLabel)
              : l10n.addPointsFor(value, cornerLabel, labels),
        ),
      ),
    );
    return labels == null ? button : Tooltip(message: labels, child: button);
  }
}
