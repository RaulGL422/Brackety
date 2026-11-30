import 'dart:async';

import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../match/data/match_view.dart';
import '../state/bell.dart';
import '../state/match_controller.dart';
import 'clock_adjust_sheet.dart';
import 'recent_actions.dart';
import 'reset_button.dart';
import 'scoreboard_text.dart';
import 'strip_buttons.dart';

/// The last seconds show in the warning colour, and the clapper knocks once when they start.
const clockWarningFrom = Duration(seconds: 10);

/// Below this height the landscape column has no room for the last actions.
const _recentMinHeight = 560.0;

/// The strip's height in portrait, as in Raul's design.
const stripHeight = 72.0;

/// The clock's controls as in Raul's design (2026-11-30): the clock and what to know about it
/// on the left; Reset (grappling), the one action the moment asks for (Empezar, Seguir,
/// Parar, Finalizar, Siguiente combate) and "…" (adjust the clock, cancel) on the right.
/// [portrait]: a strip between the corners; otherwise a column between them, with the last
/// actions under it when there is room.
class ClockBar extends ConsumerStatefulWidget {
  const ClockBar({
    super.key,
    required this.view,
    required this.onAction,
    required this.onAdjust,
    required this.onCancel,
    required this.onNext,
    this.portrait = true,
    this.footer,
  });

  final MatchView view;
  final void Function(MatchAction action) onAction;
  final void Function(Duration delta) onAdjust;
  final VoidCallback onCancel;

  /// Finished: back to the mat, which shows the next match.
  final VoidCallback onNext;
  final bool portrait;

  /// In landscape, the foot goes under the controls.
  final Widget? footer;

  @override
  ConsumerState<ClockBar> createState() => _ClockBarState();
}

class _ClockBarState extends ConsumerState<ClockBar> {
  late final Timer _ticker;
  var _warned = false;

  @override
  void initState() {
    super.initState();
    // Only this bar repaints several times a second, not the whole scoreboard.
    _ticker = Timer.periodic(const Duration(milliseconds: 200), (_) {
      final controller = ref.read(
        matchControllerProvider(widget.view.id).notifier,
      );
      final left = controller.remainingNow();
      if (widget.view.running && widget.view.timed && left == Duration.zero) {
        controller.timeUp();
      }
      _warnTenSeconds(left);
      setState(() {});
    });
  }

  // Once per run into the last 10 s; more time on the clock (undo, adjustment) arms it again.
  void _warnTenSeconds(Duration left) {
    if (left > clockWarningFrom) {
      _warned = false;
    } else if (widget.view.running &&
        left > Duration.zero &&
        widget.view.endReason == null &&
        !_warned) {
      _warned = true;
      ref.read(bellProvider).play(BellSound.tenSeconds);
    }
  }

  @override
  void dispose() {
    _ticker.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final view = widget.view;
    final left = ref
        .read(matchControllerProvider(view.id).notifier)
        .remainingNow();
    final over = matchOver(view, left);
    final note = stripNote(AppLocalizations.of(context), view, over: over);
    final clock = _Clock(
      view: view,
      left: left,
      over: over,
      fill: !widget.portrait,
    );
    final buttons = [
      if (view.scoring.hasPositionReset && !view.finished)
        SizedBox(
          width: 56,
          child: ResetButton(view: view, onAction: widget.onAction),
        ),
      ?MainButton.of(view, over, widget.onAction, widget.onNext),
      if (view.started && !view.finished)
        MoreButton(
          adjustable: _adjustable(view, left),
          onAdjust: () => showClockAdjust(
            context,
            matchId: view.id,
            onAdjust: widget.onAdjust,
          ),
          onCancel: widget.onCancel,
        ),
    ];
    if (widget.portrait) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.l),
        child: SizedBox(
          height: stripHeight,
          child: Row(
            spacing: AppSpacing.s,
            children: [
              Expanded(
                child: _ClockAndNote(clock: clock, note: note),
              ),
              for (final b in buttons) SizedBox(height: 56, child: b),
            ],
          ),
        ),
      );
    }
    return _column(clock, note, buttons);
  }

  // Landscape: the clock as big as the column allows, the buttons and the foot under it, and
  // the last actions when there is room.
  Widget _column(Widget clock, String? note, List<Widget> buttons) => Padding(
    padding: const EdgeInsets.all(AppSpacing.m),
    child: LayoutBuilder(
      builder: (context, size) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s,
        children: [
          Expanded(child: clock),
          if (note != null)
            Text(
              note,
              textAlign: TextAlign.center,
              maxLines: size.maxHeight < _recentMinHeight ? 1 : 3,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          SizedBox(
            height: 56,
            child: Row(
              spacing: AppSpacing.s,
              children: [
                for (final b in buttons)
                  b is MainButton ? Expanded(child: b) : b,
              ],
            ),
          ),
          ?widget.footer,
          if (size.maxHeight >= _recentMinHeight)
            RecentActions(view: widget.view),
        ],
      ),
    ),
  );

  // Only on a stopped clock of a match that the points or a disqualification did not end.
  static bool _adjustable(MatchView view, Duration left) =>
      view.timed &&
      view.started &&
      view.review == null &&
      (!view.running || left == Duration.zero) &&
      (view.endReason == null || view.endReason == EndReason.time);
}

/// The clock big and, under it, the note ("Reloj parado", "Empate: decide el árbitro"…).
class _ClockAndNote extends StatelessWidget {
  const _ClockAndNote({required this.clock, required this.note});

  final Widget clock;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final note = this.note;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Flexible(child: clock),
        if (note != null)
          Text(
            note,
            // Two lines fit the strip only with the text at its normal size.
            maxLines: MediaQuery.textScalerOf(context).scale(13) > 18 ? 1 : 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
      ],
    );
  }
}

class _Clock extends StatelessWidget {
  const _Clock({
    required this.view,
    required this.left,
    required this.over,
    this.fill = false,
  });

  final MatchView view;
  final Duration left;
  final bool over;

  /// Landscape: as big as the column allows, centred; the strip keeps it to its left.
  final bool fill;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final ending = view.timed && !over && left <= clockWarningFrom;
    final label = view.finished
        ? l10n.clockFinished
        : view.timed
        ? clockLabel(left)
        : '—';
    return FittedBox(
      fit: fill ? BoxFit.contain : BoxFit.scaleDown,
      alignment: fill ? Alignment.center : AlignmentDirectional.centerStart,
      child: Text(
        label,
        semanticsLabel: view.timed || view.finished ? null : l10n.clockUntimed,
        style: text.displayMedium?.copyWith(
          height: 1,
          color: ending ? BracketyColors.of(context).warning : null,
        ),
      ),
    );
  }
}

/// Time or points ended it: only finishing is left.
bool matchOver(MatchView view, Duration left) =>
    view.endReason != null ||
    (view.timed && view.running && left == Duration.zero);

/// "2:41". Seconds round up, so 0:00 only shows when the time is really over.
String clockLabel(Duration left) {
  final seconds = (left.inMilliseconds / 1000).ceil();
  return '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
}
