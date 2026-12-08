import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

import '../../../l10n/gen/app_localizations.dart';
import 'dashed_border.dart';

/// +N: the button pressed most, filled white in the corner's colour. [labels]: what the value
/// is for, said to screen readers and in the tooltip; null for tambo. [lock]: why none of the
/// value's actions can be scored now: a padlock on a dashed outline instead.
class AddPointButton extends StatelessWidget {
  const AddPointButton({
    super.key,
    required this.value,
    required this.labels,
    required this.cornerLabel,
    required this.color,
    required this.height,
    required this.onPressed,
    this.lock,
  });

  final int value;
  final String? labels;
  final String cornerLabel;
  final CompetitorColor color;
  final double height;
  final VoidCallback? onPressed;
  final String? lock;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final labels = this.labels;
    if (lock != null) return _locked(l10n);
    final button = FilledButton(
      style: FilledButton.styleFrom(
        backgroundColor: color.onColor,
        foregroundColor: color.color,
        disabledBackgroundColor: color.onColor.withValues(alpha: 0.38),
        disabledForegroundColor: color.color.withValues(alpha: 0.6),
        minimumSize: Size(0, height),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.m),
        ),
        textStyle: _numberStyle(context, height),
      ),
      onPressed: onPressed,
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
    return labels == null
        ? button
        : Tooltip(message: labels, excludeFromSemantics: true, child: button);
  }

  Widget _locked(AppLocalizations l10n) {
    final said = l10n.lockedAction('+$value ${labels ?? ''}'.trim(), lock!);
    return Tooltip(
      message: said,
      excludeFromSemantics: true,
      child: Semantics(
        label: said,
        button: true,
        enabled: false,
        excludeSemantics: true,
        child: DashedBorder(
          color: color.onColor,
          child: SizedBox(
            height: height,
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: AppSpacing.xs,
                  children: [
                    Icon(
                      Icons.lock_outline,
                      color: color.onColor,
                      size: height * 0.32,
                    ),
                    Text(
                      '+$value',
                      style: TextStyle(
                        color: color.onColor,
                        fontSize: height * 0.36,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// −N: a correction, so outlined and quieter than +N, and on its own row (or set apart) so a
/// hurried thumb does not take a point back by mistake.
class RemovePointButton extends StatelessWidget {
  const RemovePointButton({
    super.key,
    required this.value,
    required this.cornerLabel,
    required this.color,
    required this.height,
    required this.onPressed,
  });

  final int value;
  final String cornerLabel;
  final CompetitorColor color;
  final double height;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final said = AppLocalizations.of(context)
        .removePointsFor(value, cornerLabel);
    return Tooltip(
      message: said,
      excludeFromSemantics: true,
      child: OutlinedButton(
        style: cornerOutline(color, enabled: onPressed != null, height: height)
            .copyWith(
              textStyle: WidgetStatePropertyAll(
                _numberStyle(context, height * 0.85),
              ),
            ),
        onPressed: onPressed,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text('−$value', maxLines: 1, semanticsLabel: said),
        ),
      ),
    );
  }
}

/// The number on a point button, in proportion to the button.
TextStyle? _numberStyle(BuildContext context, double height) =>
    Theme.of(context).textTheme.headlineMedium
        ?.copyWith(fontSize: height * 0.5, height: 1);

/// The corner's quieter buttons (−N, Avisos): an outline in the corner's ink, faded when off.
ButtonStyle cornerOutline(
  CompetitorColor color, {
  required bool enabled,
  double height = 0,
}) => OutlinedButton.styleFrom(
  foregroundColor: color.onColor,
  disabledForegroundColor: color.onColor.withValues(alpha: 0.45),
  side: BorderSide(
    color: color.onColor.withValues(alpha: enabled ? 1 : 0.45),
    width: 2,
  ),
  minimumSize: Size(0, height),
  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(AppRadius.m),
  ),
);
