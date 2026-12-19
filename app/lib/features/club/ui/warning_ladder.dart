import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../league/ui/phase_fields.dart';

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
      children: [
        for (final (i, p) in points.indexed)
          if (lastDisqualifies && i == points.length - 1)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.testLadderRowDisqualifies(i + 1)),
              trailing: _remove(l10n, i),
            )
          else
            Row(
              children: [
                Expanded(
                  child: numberStepper(
                    context,
                    label: l10n.testLadderRow(i + 1),
                    hint: l10n.testLadderGives,
                    value: p,
                    max: 20,
                    onChanged: (v) => onChanged([
                      for (final (j, q) in points.indexed) j == i ? v : q,
                    ], lastDisqualifies),
                  ),
                ),
                _remove(l10n, i),
              ],
            ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            icon: const Icon(Icons.add),
            label: Text(l10n.testLadderAdd),
            onPressed: points.length >= maxSteps
                ? null
                : () => onChanged(_withNewStep(), lastDisqualifies),
          ),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.testLadderLastDisqualifies),
          value: lastDisqualifies,
          onChanged: (on) => onChanged(points, on),
        ),
        if (!lastDisqualifies)
          Text(l10n.testLadderRepeats, style: text.bodySmall),
        const SizedBox(height: AppSpacing.s),
        Text(summary(l10n, points, lastDisqualifies), style: text.bodyMedium),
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

  Widget _remove(AppLocalizations l10n, int i) => IconButton(
    tooltip: l10n.testLadderRemove,
    icon: const Icon(Icons.delete_outline),
    onPressed: points.length <= 1
        ? null
        : () => onChanged([
            for (final (j, q) in points.indexed)
              if (j != i) q,
          ], lastDisqualifies),
  );
}
