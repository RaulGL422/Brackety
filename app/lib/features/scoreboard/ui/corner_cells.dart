import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../match/data/match_view.dart';

/// "Gana Paula · por decisión del árbitro": the only button of a tie the referee settles.
class DecideButton extends StatelessWidget {
  const DecideButton({
    super.key,
    required this.color,
    required this.name,
    required this.how,
    required this.semantics,
    required this.onPressed,
  });

  final CompetitorColor color;
  final String name;
  final String how;
  final String semantics;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      label: semantics,
      excludeSemantics: true,
      child: FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: color.onColor,
          foregroundColor: color.color,
          minimumSize: const Size(0, 96),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.m),
          ),
        ),
        onPressed: onPressed,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l10n.decideWins(name), style: text.headlineMedium),
              Text(how, style: text.titleSmall),
            ],
          ),
        ),
      ),
    );
  }
}

/// A sport's finish that wins at once (grappling: Sumisión), white like the points.
class WinButton extends StatelessWidget {
  const WinButton({
    super.key,
    required this.color,
    required this.text,
    required this.semantics,
    required this.onPressed,
    this.square = false,
  });

  final CompetitorColor color;
  final String text;
  final String semantics;
  final VoidCallback? onPressed;

  /// A trophy alone, its name in the tooltip.
  final bool square;

  @override
  Widget build(BuildContext context) => square
      ? Tooltip(
          message: text,
          excludeFromSemantics: true,
          child: Semantics(
            label: semantics,
            button: true,
            excludeSemantics: true,
            child: _button(
              context,
              const Icon(Icons.emoji_events_outlined, size: 28),
            ),
          ),
        )
      : _button(
          context,
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(text, maxLines: 1, semanticsLabel: semantics),
          ),
        );

  Widget _button(BuildContext context, Widget child) => FilledButton(
    style: FilledButton.styleFrom(
      backgroundColor: color.onColor,
      foregroundColor: color.color,
      disabledBackgroundColor: color.onColor.withValues(alpha: 0.38),
      disabledForegroundColor: color.color.withValues(alpha: 0.6),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.m),
      ),
      textStyle: Theme.of(context).textTheme.headlineSmall,
    ),
    onPressed: onPressed,
    child: child,
  );
}

/// The flag: opens the warnings; how many the fighter has, under it.
class FlagButton extends StatelessWidget {
  const FlagButton({
    super.key,
    required this.corner,
    required this.color,
    required this.size,
    required this.label,
    required this.onPressed,
  });

  final Corner corner;
  final CompetitorColor color;
  final double size;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final count = corner.warnings + corner.oneHandWarnings;
    return SizedBox(
      width: size,
      child: Tooltip(
        message: label,
        excludeFromSemantics: true,
        child: Semantics(
          label: label,
          button: true,
          excludeSemantics: true,
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(
              foregroundColor: color.onColor,
              disabledForegroundColor: color.onColor.withValues(alpha: 0.38),
              side: BorderSide(
                color: color.onColor.withValues(
                  alpha: onPressed == null ? 0.38 : 1,
                ),
                width: 2,
              ),
              padding: EdgeInsets.zero,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.m),
              ),
            ),
            onPressed: onPressed,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.flag_outlined, size: 26),
                  if (count > 0)
                    Text(
                      '$count',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
