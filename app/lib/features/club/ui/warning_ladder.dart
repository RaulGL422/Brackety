import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

import '../../../core/settings_style.dart';
import '../../../l10n/gen/app_localizations.dart';

/// What a test's warnings do, as a ladder: the 1.ª, the 2.ª… each with what it gives the rival,
/// and whether the last one disqualifies. The same data as `warningPoints` and
/// `warningsToDisqualify` of the scoring rules: with «la última descalifica» the ladder's length is
/// the warning that disqualifies; without it the list starts over after its last step.
class WarningLadder extends StatelessWidget {
  const WarningLadder({
    super.key,
    required this.points,
    required this.lastDisqualifies,
    required this.onChanged,
  });

  final List<int> points;
  final bool lastDisqualifies;
  final void Function(List<int> points, bool lastDisqualifies) onChanged;

  /// As the server allows (ScoringRules.warningPoints).
  static const maxSteps = 10;

  /// The ladder a test's rules draw: [disqualifyAt] steps when it disqualifies (the list cycling
  /// to fill them), else the list as it is.
  static (List<int>, bool) fromRules(List<int> points, int disqualifyAt) =>
      disqualifyAt > 0
      ? (
          [for (var i = 0; i < disqualifyAt; i++) points[i % points.length]],
          true,
        )
      : (points, false);

  static String summary(
    AppLocalizations l10n,
    List<int> points,
    bool lastDisqualifies,
  ) {
    final steps = [
      for (final (i, p) in points.indexed)
        if (lastDisqualifies && i == points.length - 1)
          l10n.testLadderDisqualifies(i + 1)
        else if (p == 0)
          l10n.testLadderStepNone(i + 1)
        else
          l10n.testLadderStep(i + 1, p),
    ];
    return l10n.testLadderSummary(steps.join('; '));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s,
      children: [
        for (final (i, p) in points.indexed) ...[
          const Divider(height: 1),
          _step(context, l10n, i, p),
        ],
        const Divider(height: 1),
        Wrap(
          spacing: AppSpacing.s,
          runSpacing: AppSpacing.s,
          children: [
            OutlinedButton(
              onPressed: points.length >= maxSteps
                  ? null
                  : () => onChanged(_withNewStep(), lastDisqualifies),
              child: Text(l10n.testLadderAdd),
            ),
            OutlinedButton(
              onPressed: points.length <= 1
                  ? null
                  : () => onChanged(
                      points.sublist(0, points.length - 1),
                      lastDisqualifies,
                    ),
              child: Text(l10n.testLadderRemove),
            ),
          ],
        ),
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          title: Text(l10n.testLadderLastDisqualifies),
          value: lastDisqualifies,
          onChanged: (on) => onChanged(points, on!),
        ),
        if (!lastDisqualifies)
          Text(l10n.testLadderRepeats, style: text.bodySmall),
        Container(
          padding: const EdgeInsets.all(AppSpacing.m),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(AppRadius.xl),
          ),
          child: Text(
            summary(l10n, points, lastDisqualifies),
            style: text.bodyMedium,
          ),
        ),
      ],
    );
  }

  /// «1.ª advertencia · El rival suma − 1 +», or the chip of the one that disqualifies.
  Widget _step(BuildContext context, AppLocalizations l10n, int i, int p) {
    final colors = BracketyColors.of(context);
    final disqualifies = lastDisqualifies && i == points.length - 1;
    return Wrap(
      spacing: AppSpacing.l,
      runSpacing: AppSpacing.s,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        SizedBox(
          width: 130,
          child: Text(
            l10n.testLadderRow(i + 1),
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
        if (disqualifies)
          Chip(
            backgroundColor: colors.warningContainer,
            side: BorderSide.none,
            shape: const StadiumBorder(),
            label: Text(
              l10n.testLadderDisqualification,
              style: TextStyle(
                color: colors.onWarningContainer,
                fontWeight: FontWeight.w700,
              ),
            ),
          )
        else
          PillStepper(
            label: l10n.testLadderGives,
            value: p,
            text: '$p',
            min: 0,
            max: 20,
            lessTooltip: l10n.testLadderLess(i + 1),
            moreTooltip: l10n.testLadderMore(i + 1),
            onChanged: (v) => onChanged([
              for (final (j, q) in points.indexed) j == i ? v : q,
            ], lastDisqualifies),
          ),
      ],
    );
  }

  /// A new step goes before the disqualifying one, repeating what the one before gave.
  List<int> _withNewStep() {
    final at = lastDisqualifies ? points.length - 1 : points.length;
    return [
      ...points.take(at),
      if (at > 0) points[at - 1] else 0,
      ...points.skip(at),
    ];
  }
}
