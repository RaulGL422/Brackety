import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../match/data/match_view.dart';
import 'board_scale.dart';
import 'dashed_border.dart';
import 'point_buttons.dart';

/// "Gana Paula · por decisión del encargado": the only button of a tie the mat manager settles.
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
              // The theme styles carry onSurface, which would hide the button's own ink in dark mode.
              Text(
                l10n.decideWins(name),
                style: text.headlineMedium?.copyWith(color: color.color),
              ),
              Text(how, style: text.titleSmall?.copyWith(color: color.color)),
            ],
          ),
        ),
      ),
    );
  }
}

/// A sport's finish that wins at once (grappling: Sumisión): a trophy and its name on a dashed
/// outline, apart from the solid +N, as the match's way out rather than a point.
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
  Widget build(BuildContext context) {
    final k = BoardScale.of(context);
    final ink = color.onColor.withValues(alpha: onPressed == null ? 0.45 : 1);
    final icon = Icon(Icons.emoji_events_outlined, size: 26 * k, color: ink);
    final style = Theme.of(context).textTheme.titleMedium
        ?.copyWith(color: ink, fontSize: 17 * k, fontWeight: FontWeight.w700);
    return Tooltip(
      message: text,
      excludeFromSemantics: true,
      child: Semantics(
        label: semantics,
        button: true,
        enabled: onPressed != null,
        excludeSemantics: true,
        child: DashedBorder(
          color: ink,
          radius: AppRadius.m,
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: BorderRadius.circular(AppRadius.m),
              onTap: onPressed,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.xs),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: square
                        ? icon
                        : Row(
                            mainAxisSize: MainAxisSize.min,
                            spacing: AppSpacing.s * k,
                            children: [
                              icon,
                              Text(text, style: style),
                            ],
                          ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The flag: opens the warnings. Always says "Avisos" and how many the fighter has: beside the
/// flag with room, under it on a narrow cell.
class FlagButton extends StatelessWidget {
  const FlagButton({
    super.key,
    required this.corner,
    required this.color,
    required this.label,
    required this.onPressed,
  });

  final Corner corner;
  final CompetitorColor color;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: label,
    excludeFromSemantics: true,
    child: Semantics(
      label: label,
      button: true,
      excludeSemantics: true,
      child: OutlinedButton(
        style: cornerOutline(color, enabled: onPressed != null),
        onPressed: onPressed,
        child: LayoutBuilder(builder: _content),
      ),
    ),
  );

  // The flag, "Avisos" and the count: in a row with room, stacked on a narrow cell.
  Widget _content(BuildContext context, BoxConstraints size) {
    final count = corner.warnings + corner.oneHandWarnings;
    final k = BoardScale.of(context);
    final ink = color.onColor.withValues(alpha: onPressed == null ? 0.45 : 1);
    final style = Theme.of(context).textTheme.titleMedium
        ?.copyWith(color: ink, fontSize: 17 * k, fontWeight: FontWeight.w700);
    final children = [
      Icon(Icons.flag_outlined, size: 28 * k, color: ink),
      Text(AppLocalizations.of(context).flagShort, style: style),
      if (count > 0) _Count(count: count, color: color, style: style),
    ];
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: size.maxWidth >= 96 * k
          ? Row(
              mainAxisSize: MainAxisSize.min,
              spacing: AppSpacing.s * k,
              children: children,
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 2 * k,
              children: children,
            ),
    );
  }
}

/// How many warnings: white on the corner's colour, so it reads as a number, not a word.
class _Count extends StatelessWidget {
  const _Count({required this.count, required this.color, this.style});

  final int count;
  final CompetitorColor color;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
    decoration: BoxDecoration(
      color: color.onColor,
      borderRadius: BorderRadius.circular(AppRadius.s),
    ),
    child: Text('$count', style: style?.copyWith(color: color.color)),
  );
}
