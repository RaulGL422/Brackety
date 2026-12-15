import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/mat_overview.dart';
import 'day_timeline.dart';

/// Played: grey; under way: ink with how much of it is done; to play: an outline.
class TimelineBar extends StatelessWidget {
  const TimelineBar({super.key, required this.stretch});

  final Stretch stretch;

  /// Fill, text and outline.
  (Color, Color, Color?) _colors(ColorScheme scheme) => switch (stretch.state) {
    StretchState.done => (
      scheme.surfaceContainerHighest,
      scheme.onSurfaceVariant,
      null,
    ),
    StretchState.live => (scheme.onSurface, scheme.surface, null),
    StretchState.todo => (
      scheme.surface,
      scheme.onSurface,
      scheme.onSurfaceVariant,
    ),
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final colors = BracketyColors.of(context);
    final (fill, ink, border) = _colors(scheme);
    final progress = stretch.matches == 0
        ? 0.0
        : stretch.played / stretch.matches;
    return Tooltip(
      message:
          '${stretchName(l10n, stretch)}\n${stretchStateText(l10n, stretch.state)}, ${l10n.liveOf(stretch.played, stretch.matches)}',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.s),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(AppRadius.s),
            border: border == null
                ? null
                : Border.all(color: border, width: 1.5),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (stretch.state == StretchState.live)
                Align(
                  alignment: AlignmentDirectional.bottomStart,
                  child: FractionallySizedBox(
                    widthFactor: progress,
                    heightFactor: 0.18,
                    child: ColoredBox(color: colors.actionContainer),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    stretchName(l10n, stretch),
                    maxLines: 1,
                    overflow: TextOverflow.clip,
                    softWrap: false,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: ink,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class TimelineLegend extends StatelessWidget {
  const TimelineLegend({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    Widget swatch(Color fill, Color? border, String label) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 20,
          height: 12,
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(AppRadius.s),
            border: border == null
                ? null
                : Border.all(color: border, width: 1.5),
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
    return ExcludeSemantics(
      child: Wrap(
        spacing: AppSpacing.l,
        runSpacing: AppSpacing.xs,
        children: [
          swatch(scheme.surfaceContainerHighest, null, l10n.liveLegendDone),
          swatch(scheme.onSurface, null, l10n.liveLegendLive),
          swatch(scheme.surface, scheme.onSurfaceVariant, l10n.liveLegendTodo),
        ],
      ),
    );
  }
}
