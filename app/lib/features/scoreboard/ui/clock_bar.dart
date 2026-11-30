import 'dart:async';

import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../match/data/mat_board.dart';
import '../../match/data/match_view.dart';
import '../../match/ui/timeline_list.dart';
import '../../match/ui/undo_text.dart';
import '../state/bell.dart';
import '../state/match_controller.dart';
import 'recent_actions.dart';

/// The last seconds show in the warning colour, and the clapper knocks once when they start.
const clockWarningFrom = Duration(seconds: 10);

/// What the referee can add to or take from the stopped clock.
const clockAdjustSteps = [
  Duration(seconds: -10),
  Duration(seconds: -1),
  Duration(seconds: 1),
  Duration(seconds: 10),
];

/// Start/stop in the portrait strip: room for "Finalizar combate" on two lines.
const _stripButtonWidth = 150.0;

/// Below this height the landscape column has no room for the last actions.
const _recentMinHeight = 560.0;

/// The scoreboard's controls: big countdown, start/stop (finish once the match is over) and
/// undo saying what it undoes. With [clockHeight] the clock takes that height (portrait);
/// without it, all the room left (landscape, between the corners).
class ClockBar extends ConsumerStatefulWidget {
  const ClockBar({
    super.key,
    required this.view,
    required this.onAction,
    required this.onAdjust,
    this.clockHeight,
  });

  final MatchView view;
  final void Function(MatchAction action) onAction;
  final void Function(Duration delta) onAdjust;
  final double? clockHeight;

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
    final clock = _Clock(view: view, left: left, over: over);
    final clockButton = _ClockButton(
      view: view,
      over: over,
      onAction: widget.onAction,
    );
    final undo = UndoButton(view: view, onAction: widget.onAction);
    final reset = view.scoring.hasPositionReset
        ? _ResetButton(view: view, onAction: widget.onAction)
        : null;
    final adjust = _adjustable(view, left)
        ? _ClockAdjust(view: view, left: left, onAdjust: widget.onAdjust)
        : null;
    return Padding(
      padding: widget.clockHeight == null
          ? const EdgeInsets.all(AppSpacing.m)
          : const EdgeInsets.symmetric(
              horizontal: AppSpacing.m,
              vertical: AppSpacing.xs,
            ),
      child: LayoutBuilder(
        builder: (context, size) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.s,
          children: [
            // Portrait: a strip between the corners (Raul's design, 2026-11-30): the clock on the
            // left, start/stop and the reset on the right; undo goes to the foot. Fixed height, so
            // large text shrinks in it instead of taking the corners' (GR-1).
            if (widget.clockHeight case final height?) ...[
              SizedBox(
                height: height,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppSpacing.s,
                  children: [
                    Expanded(child: clock),
                    SizedBox(width: _stripButtonWidth, child: clockButton),
                    if (reset != null)
                      SizedBox(width: AppSizes.scoreTouchTarget, child: reset),
                  ],
                ),
              ),
              ?adjust,
            ] else ...[
              Expanded(child: clock),
              ?adjust,
              clockButton,
              ?reset,
              undo,
              if (size.maxHeight >= _recentMinHeight) RecentActions(view: view),
            ],
          ],
        ),
      ),
    );
  }

  // Only on a stopped clock of a match that the points or a disqualification did not end.
  static bool _adjustable(MatchView view, Duration left) =>
      view.timed &&
      view.started &&
      view.review == null &&
      (!view.running || left == Duration.zero) &&
      (view.endReason == null || view.endReason == EndReason.time);
}

/// -10 s, -1 s, +1 s, +10 s on the stopped clock. A step that would leave the clock at 0 or
/// beyond the match length is off.
class _ClockAdjust extends StatelessWidget {
  const _ClockAdjust({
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
                    minimumSize: const Size(0, AppSizes.touchTarget),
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

class _Clock extends StatelessWidget {
  const _Clock({required this.view, required this.left, required this.over});

  final MatchView view;
  final Duration left;
  final bool over;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final ending = view.timed && !over && left <= clockWarningFrom;
    return FittedBox(
      child: over
          ? Text(endLabel(l10n, view.endReason), style: text.headlineMedium)
          : !view.timed
          ? Text(l10n.clockUntimed, style: text.headlineMedium)
          : Text(
              clockLabel(left),
              style: text.displayLarge?.copyWith(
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

/// Start, stop or finish, by icon and word and without state colours: the colours on the
/// scoreboard are the competitors'. Stop is outlined, start and finish filled, so the button
/// also says whether the clock runs, and none looks like undo. In review
/// nothing is accepted.
class _ClockButton extends StatelessWidget {
  const _ClockButton({
    required this.view,
    required this.over,
    required this.onAction,
  });

  final MatchView view;
  final bool over;
  final void Function(MatchAction action) onAction;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final locked = view.review != null;
    final (action, icon, label, background, foreground) = over
        ? (
            MatchAction.finish,
            Icons.flag,
            l10n.finishMatch,
            scheme.primary,
            scheme.onPrimary,
          )
        : view.running
        ? (
            MatchAction.stop,
            Icons.pause,
            l10n.clockStop,
            Colors.transparent,
            scheme.onSurface,
          )
        : (
            MatchAction.start,
            Icons.play_arrow,
            view.status == MatchStatus.pending
                ? l10n.clockStart
                : l10n.clockResume,
            scheme.primary,
            scheme.onPrimary,
          );
    return FilledButton.icon(
      style: FilledButton.styleFrom(
        backgroundColor: background,
        foregroundColor: foreground,
        side: view.running && !over
            ? BorderSide(color: scheme.onSurface, width: 2)
            : null,
        iconSize: AppSizes.scoreIcon,
        minimumSize: const Size(0, AppSizes.scoreTouchTarget),
        textStyle: Theme.of(context).textTheme.titleLarge,
      ),
      icon: Icon(icon),
      // One word per line, shrunk only if a word still does not fit: wrapping by width broke
      // "Finalizar" in the middle on a narrow phone, and one shrunk line was too small to read.
      label: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(label.replaceFirst(' ', '\n'), textAlign: TextAlign.center),
      ),
      onPressed: locked ? null : () => onAction(action),
    );
  }
}

/// Undo and, under it, what it takes back. Tonal grey with its own text colour: the theme gives
/// filled buttons the action colour, which the plain text colour did not read on.
class UndoButton extends StatelessWidget {
  const UndoButton({super.key, required this.view, required this.onAction});

  final MatchView view;
  final void Function(MatchAction action) onAction;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final target = view.review == null ? view.lastUndoable : null;
    // "Deshacer" and, under it, exactly what it takes back and at which match time.
    return FilledButton.tonalIcon(
      style: FilledButton.styleFrom(
        backgroundColor: scheme.secondaryContainer,
        foregroundColor: scheme.onSecondaryContainer,
        minimumSize: const Size(0, AppSizes.scoreTouchTarget),
      ),
      icon: const Icon(Icons.undo),
      label: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.undo,
              style: text.titleMedium?.copyWith(
                color: target == null ? null : scheme.onSecondaryContainer,
              ),
              maxLines: 1,
            ),
            if (target != null)
              Text(
                l10n.undoDetail(
                  undoTarget(l10n, target),
                  clockText(target.clock),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
              ),
          ],
        ),
      ),
      onPressed: target == null ? null : () => onAction(MatchAction.undo),
    );
  }
}

/// Back to the start position (grappling): the actions locked until another one are free again.
class _ResetButton extends StatelessWidget {
  const _ResetButton({required this.view, required this.onAction});

  final MatchView view;
  final void Function(MatchAction action) onAction;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scoring =
        view.started && view.endReason == null && view.review == null;
    return Tooltip(
      message: l10n.positionReset,
      excludeFromSemantics: true,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(
            AppSizes.scoreTouchTarget,
            AppSizes.scoreTouchTarget,
          ),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
        ),
        onPressed: scoring ? () => onAction(MatchAction.positionReset) : null,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.replay),
            FittedBox(
              child: Text(
                l10n.positionResetShort,
                semanticsLabel: l10n.positionReset,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
