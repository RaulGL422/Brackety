import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../match/data/match_view.dart';
import '../../match/ui/undo_text.dart';
import '../state/match_controller.dart';
import 'clock_bar.dart';
import 'score_sheet.dart';

/// What the referee can add to or take from the stopped clock.
const clockAdjustSteps = [
  Duration(seconds: -10),
  Duration(seconds: -1),
  Duration(seconds: 1),
  Duration(seconds: 10),
];

/// "Ajustar el reloj", from the strip's "…": the clock as it is now and the four steps. It
/// follows the match, so each step shows at once.
Future<void> showClockAdjust(
  BuildContext context, {
  required String matchId,
  required void Function(Duration delta) onAdjust,
}) => showScoreSheet<void>(
  context,
  (context) => Consumer(
    builder: (context, ref, _) {
      final provider = matchControllerProvider(matchId);
      final view = ref.watch(provider).value;
      if (view == null) return const SizedBox.shrink();
      final left = ref.read(provider.notifier).remainingNow();
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s,
        children: [
          Text(
            AppLocalizations.of(context).adjustClock,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          Text(
            clockLabel(left),
            style: Theme.of(context).textTheme.displaySmall,
            textAlign: TextAlign.center,
          ),
          ClockAdjust(view: view, left: left, onAdjust: onAdjust),
        ],
      );
    },
  ),
);

/// -10 s, -1 s, +1 s, +10 s on the stopped clock. A step that would leave the clock at 0 or
/// beyond the match length is off.
class ClockAdjust extends StatelessWidget {
  const ClockAdjust({
    super.key,
    required this.view,
    required this.left,
    required this.onAdjust,
  });

  final MatchView view;
  final Duration left;
  final void Function(Duration delta) onAdjust;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    bool allowed(Duration delta) =>
        delta.isNegative ? left + delta > Duration.zero : left < view.length;
    return Semantics(
      container: true,
      label: l10n.clockAdjustHint,
      child: Row(
        spacing: AppSpacing.xs,
        children: [
          for (final delta in clockAdjustSteps)
            Expanded(
              child: Tooltip(
                message: l10n.clockAdjustTooltip(signedSeconds(delta)),
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 56),
                    padding: EdgeInsets.zero,
                  ),
                  onPressed: allowed(delta) ? () => onAdjust(delta) : null,
                  child: FittedBox(
                    child: Text(l10n.clockAdjustBy(signedSeconds(delta))),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
