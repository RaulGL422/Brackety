import 'dart:async';

import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../match/data/match_view.dart';
import '../state/bell.dart';
import '../state/match_controller.dart';
import 'board_scale.dart';
import 'clock_adjust_sheet.dart';
import 'dashed_border.dart';
import 'recent_actions.dart';
import 'reset_button.dart';
import 'scoreboard_text.dart';

/// The last seconds show in the warning colour, and the clapper knocks once when they start.
const clockWarningFrom = Duration(seconds: 10);

/// Below this height the landscape column has no room for the last actions.
const _recentMinHeight = 560.0;

/// The strip's height in portrait, as in Raul's design.
const stripHeight = 72.0;

/// The clock as in Raul's design (TN-6, option 1, 2026-11-30): the clock and what to know about
/// it on the left, Reset (grappling) on the right; the stopped clock is tapped to adjust it.
/// The moment's action lives in the foot. [portrait]: a strip between the corners; otherwise
/// a column between them, with the foot and the last actions under it when there is room.
class ClockBar extends ConsumerStatefulWidget {
  const ClockBar({
    super.key,
    required this.view,
    required this.onAction,
    required this.onAdjust,
    this.portrait = true,
    this.footer,
  });

  final MatchView view;
  final void Function(MatchAction action) onAction;
  final void Function(Duration delta) onAdjust;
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
    final l10n = AppLocalizations.of(context);
    final over = matchOver(view, left);
    final adjustable = _adjustable(view, left);
    // Stopped by the mat manager: the note says the clock can be tapped.
    final note = adjustable && view.endReason == null
        ? l10n.clockTapToAdjust
        : stripNote(l10n, view, over: over);
    final clock = _Clock(
      view: view,
      left: left,
      over: over,
      fill: !widget.portrait,
    );
    final reset = view.scoring.hasPositionReset && !view.finished
        ? ResetButton(
            view: view,
            onAction: widget.onAction,
            wide: !widget.portrait,
          )
        : null;
    final clockArea = _ClockAndNote(
      clock: clock,
      note: note,
      label: l10n.clockAdjustNow(clockLabel(left)),
      centred: !widget.portrait,
      onTap: adjustable
          ? () => showClockAdjust(
              context,
              matchId: view.id,
              onAdjust: widget.onAdjust,
            )
          : null,
    );
    if (widget.portrait) {
      final k = BoardScale.of(context);
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.l),
        child: SizedBox(
          height: stripHeight * k,
          child: Row(
            spacing: AppSpacing.s,
            children: [
              Expanded(child: clockArea),
              if (reset != null)
                SizedBox(width: 84 * k, height: 56 * k, child: reset),
            ],
          ),
        ),
      );
    }
    return _column(clockArea, reset);
  }

  // Landscape: the clock on top, no taller than it reads well from afar; Reset under it, the
  // foot at the bottom and the last actions under it when there is room.
  Widget _column(Widget clockArea, Widget? reset) {
    final k = BoardScale.of(context);
    return Padding(
      padding: EdgeInsets.all(AppSpacing.m * k),
      child: LayoutBuilder(
        builder: (context, size) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.m * k,
          children: [
            Flexible(
              flex: 3,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxHeight: 200 * k),
                child: clockArea,
              ),
            ),
            if (reset != null) SizedBox(height: 56 * k, child: reset),
            const Spacer(),
            ?widget.footer,
            if (size.maxHeight >= _recentMinHeight)
              RecentActions(view: widget.view),
          ],
        ),
      ),
    );
  }

  // Only on a stopped clock of a match still open that the points or a disqualification did
  // not end.
  static bool _adjustable(MatchView view, Duration left) =>
      view.timed &&
      view.started &&
      !view.finished &&
      view.review == null &&
      (!view.running || left == Duration.zero) &&
      (view.endReason == null || view.endReason == EndReason.time);
}

/// The clock big and, under it, the note ("Reloj parado · toca para ajustar", "Empate: decide
/// el encargado"…). With [onTap] the stopped clock is a dashed button that opens the adjustment.
class _ClockAndNote extends StatelessWidget {
  const _ClockAndNote({
    required this.clock,
    required this.note,
    required this.label,
    required this.onTap,
    required this.centred,
  });

  final Widget clock;
  final String? note;

  /// Said by screen readers on the button: "Ajustar el reloj, ahora 0:24".
  final String label;
  final VoidCallback? onTap;

  /// Landscape: the clock fills the column, the note centred under it.
  final bool centred;

  @override
  Widget build(BuildContext context) {
    final note = this.note;
    final onTap = this.onTap;
    final scheme = Theme.of(context).colorScheme;
    final content = Column(
      crossAxisAlignment: centred
          ? CrossAxisAlignment.stretch
          : CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Flexible(child: clock),
        // Both give way when the column is short (large text): no overflow.
        if (note != null) Flexible(child: _note(context, note, scheme)),
      ],
    );
    if (onTap == null) return content;
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: DashedBorder(
        color: scheme.onSurface,
        child: InkWell(
          borderRadius: BorderRadius.circular(6),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.m,
              vertical: AppSpacing.xs,
            ),
            child: content,
          ),
        ),
      ),
    );
  }

  // With the pencil in front when a tap adjusts the clock.
  Widget _note(BuildContext context, String note, ColorScheme scheme) {
    final text = Text(
      note,
      textAlign: centred ? TextAlign.center : TextAlign.start,
      // Two lines fit the strip only with the text at its normal size.
      maxLines: MediaQuery.textScalerOf(context).scale(13) > 18 ? 1 : 2,
      overflow: TextOverflow.ellipsis,
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
        color: scheme.onSurfaceVariant,
        fontSize: (centred ? 15 : 13) * BoardScale.of(context),
      ),
    );
    if (onTap == null) return text;
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: centred
          ? MainAxisAlignment.center
          : MainAxisAlignment.start,
      spacing: AppSpacing.xs,
      children: [
        Icon(
          Icons.edit_outlined,
          size: 16 * BoardScale.of(context),
          color: scheme.onSurfaceVariant,
        ),
        Flexible(child: text),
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
    // No clock (a duel to N points): said in words, not a dash that reads as a missing time.
    if (!view.timed && !view.finished) {
      return FittedBox(
        fit: BoxFit.scaleDown,
        alignment: fill ? Alignment.center : AlignmentDirectional.centerStart,
        child: Text(
          l10n.clockUntimed,
          style: text.headlineLarge?.copyWith(
            height: 1.1,
            fontSize: (fill ? 40 : 32) * BoardScale.of(context),
          ),
        ),
      );
    }
    final label = view.finished ? l10n.clockFinished : clockLabel(left);
    return FittedBox(
      fit: fill ? BoxFit.contain : BoxFit.scaleDown,
      alignment: fill ? Alignment.center : AlignmentDirectional.centerStart,
      child: Text(
        label,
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
