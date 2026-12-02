import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

import '../../../l10n/gen/app_localizations.dart';
import 'dashed_border.dart';

/// [+N|−N] as in Raul's design (option B): two equal white buttons in the corner's colour.
/// [labels]: what the value is for, said to screen readers and in the tooltip; null for tambo.
/// [lock]: why none of the value's actions can be scored now: the + shows a padlock on a
/// dashed outline, and the − still corrects.
class PointPair extends StatelessWidget {
  const PointPair({
    super.key,
    required this.value,
    required this.labels,
    required this.cornerLabel,
    required this.color,
    required this.height,
    required this.onAdd,
    required this.onRemove,
    this.lock,
  });

  final int value;
  final String? labels;
  final String cornerLabel;
  final CompetitorColor color;
  final double height;
  final VoidCallback? onAdd;
  final VoidCallback? onRemove;
  final String? lock;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final labels = this.labels;
    final removeLabel = l10n.removePointsFor(value, cornerLabel);
    return Row(
      spacing: AppSpacing.xs,
      children: [
        Expanded(
          child: lock == null
              ? _big(
                  context,
                  text: '+$value',
                  tooltip: labels,
                  semantics: labels == null
                      ? l10n.addPointFor(cornerLabel)
                      : l10n.addPointsFor(value, cornerLabel, labels),
                  onPressed: onAdd,
                )
              : _locked(l10n),
        ),
        Expanded(
          child: _big(
            context,
            text: '−$value',
            tooltip: removeLabel,
            semantics: removeLabel,
            onPressed: onRemove,
          ),
        ),
      ],
    );
  }

  Widget _big(
    BuildContext context, {
    required String text,
    required String? tooltip,
    required String semantics,
    required VoidCallback? onPressed,
  }) {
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
        textStyle: Theme.of(context).textTheme.headlineMedium,
      ),
      onPressed: onPressed,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(text, maxLines: 1, semanticsLabel: semantics),
      ),
    );
    return tooltip == null
        ? button
        : Tooltip(message: tooltip, excludeFromSemantics: true, child: button);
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
                    Icon(Icons.lock_outline, color: color.onColor),
                    Text(
                      '+$value',
                      style: TextStyle(
                        color: color.onColor,
                        fontSize: 24,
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
