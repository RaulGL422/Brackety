import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../match/data/match_view.dart';
import '../../match/data/scoring.dart';
import 'dashed_border.dart';
import 'score_sheet.dart';

/// What the warnings sheet chose: the action and its reason; with [ask], the reason is still to
/// be written (another reason, one hand, a disqualification).
typedef WarnChoice = ({MatchAction action, String? reason, bool ask});

/// "Avisos para Hugo" (Raul's design): the event's reasons as buttons, a warning at one tap;
/// what it costs said first; the disqualification apart, dashed. Null when closed.
Future<WarnChoice?> showWarnings(
  BuildContext context, {
  required Corner corner,
  required String name,
  required Scoring scoring,
  required List<String> reasons,
}) {
  final l10n = AppLocalizations.of(context);
  final next = corner.warnings + 1;
  final points = scoring.warningPointsFor(next);
  final hint = next == scoring.warningsToDisqualify
      ? l10n.warnHintDisqualifies
      : points > 0
      ? l10n.warnHintPoints(points)
      : l10n.warnHintNone;
  return showScoreSheet<WarnChoice>(
    context,
    (context) => _Sheet(
      title: l10n.warnSheetTitle(name),
      hint: hint,
      reasons: reasons,
      oneHand: corner.oneHandRule && scoring.oneHandWarnings,
      disqualifyLabel: l10n.warnDisqualify(name),
    ),
  );
}

class _Sheet extends StatelessWidget {
  const _Sheet({
    required this.title,
    required this.hint,
    required this.reasons,
    required this.oneHand,
    required this.disqualifyLabel,
  });

  final String title;
  final String hint;
  final List<String> reasons;
  final bool oneHand;
  final String disqualifyLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final ink = Theme.of(context).colorScheme.onSurface;
    void pick(MatchAction action, {String? reason, bool ask = false}) =>
        Navigator.of(context).pop((action: action, reason: reason, ask: ask));
    final outline = OutlinedButton.styleFrom(
      minimumSize: const Size(0, 56),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s),
      side: BorderSide(color: ink, width: 2),
    );
    Widget reason(String label, VoidCallback onPressed) => OutlinedButton(
      style: outline,
      onPressed: onPressed,
      child: Text(label, textAlign: TextAlign.center),
    );
    final buttons = [
      for (final r in reasons)
        reason(r, () => pick(MatchAction.warning, reason: r)),
      reason(l10n.warnOtherReason, () => pick(MatchAction.warning, ask: true)),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s,
      children: [
        Text(title, style: text.titleLarge),
        Text(hint, style: text.bodyMedium),
        // Two a row, as in the design; each as tall as its longest reason needs.
        for (var i = 0; i < buttons.length; i += 2)
          _pair(buttons[i], i + 1 < buttons.length ? buttons[i + 1] : null),
        if (oneHand)
          reason(
            l10n.warnOneHand,
            () => pick(MatchAction.oneHandWarning, ask: true),
          ),
        DashedBorder(
          color: ink,
          child: TextButton(
            style: TextButton.styleFrom(
              minimumSize: const Size(0, 56),
              foregroundColor: ink,
            ),
            onPressed: () => pick(MatchAction.disqualification, ask: true),
            child: Text(disqualifyLabel),
          ),
        ),
        TextButton(
          style: TextButton.styleFrom(
            minimumSize: const Size(0, AppSizes.touchTarget),
          ),
          onPressed: () => Navigator.of(context).pop(),
          child: Text(CoreLocalizations.of(context).close),
        ),
      ],
    );
  }

  Widget _pair(Widget first, Widget? second) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s,
      children: [
        Expanded(child: first),
        Expanded(child: second ?? const SizedBox.shrink()),
      ],
    ),
  );
}
