import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../match/data/match_view.dart';
import '../../match/ui/undo_text.dart';
import '../state/match_controller.dart';
import 'clock_bar.dart';
import 'score_sheet.dart';

/// What the mat manager can add to or take from the stopped clock.
const clockAdjustSteps = [
  Duration(seconds: -10),
  Duration(seconds: -1),
  Duration(seconds: 1),
  Duration(seconds: 10),
];

/// "Ajustar el reloj", from a tap on the stopped clock (TN-6, option 1): the steps add up on
/// the sheet and only "Hecho" sends them, as one adjustment; Cancelar leaves the clock alone.
Future<void> showClockAdjust(
  BuildContext context, {
  required String matchId,
  required void Function(Duration delta) onAdjust,
}) => showScoreSheet<void>(
  context,
  (context) => _ClockAdjustSheet(matchId: matchId, onAdjust: onAdjust),
);

class _ClockAdjustSheet extends ConsumerStatefulWidget {
  const _ClockAdjustSheet({required this.matchId, required this.onAdjust});

  final String matchId;
  final void Function(Duration delta) onAdjust;

  @override
  ConsumerState<_ClockAdjustSheet> createState() => _ClockAdjustSheetState();
}

class _ClockAdjustSheetState extends ConsumerState<_ClockAdjustSheet> {
  var _delta = Duration.zero;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final provider = matchControllerProvider(widget.matchId);
    final view = ref.watch(provider).value;
    if (view == null) return const SizedBox.shrink();
    final now = ref.read(provider.notifier).remainingNow();
    final shown = now + _delta;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s,
      children: [
        Text(l10n.adjustClock, style: text.titleLarge),
        Text(
          l10n.clockAdjustRules,
          style: text.bodyMedium?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        Text(
          clockLabel(shown),
          style: text.displayMedium,
          textAlign: TextAlign.center,
        ),
        ClockAdjust(
          view: view,
          left: shown,
          onAdjust: (step) => setState(() => _delta += step),
        ),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(0, 60)),
          onPressed: () {
            if (_delta != Duration.zero) widget.onAdjust(_delta);
            Navigator.of(context).pop();
          },
          child: Text(l10n.clockAdjustDone(clockLabel(now), clockLabel(shown))),
        ),
        TextButton(
          style: TextButton.styleFrom(minimumSize: const Size(0, 52)),
          onPressed: () => Navigator.of(context).pop(),
          child: Text(CoreLocalizations.of(context).cancel),
        ),
      ],
    );
  }
}

/// -10 s, -1 s, +1 s, +10 s on the stopped clock. A step that would leave the clock at 0 or
/// past the match length is off.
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
    bool allowed(Duration delta) => delta.isNegative
        ? left + delta > Duration.zero
        : left + delta <= view.length;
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
