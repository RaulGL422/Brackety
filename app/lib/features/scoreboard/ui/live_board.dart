import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../match/data/match_state.dart';
import '../../match/data/match_view.dart';
import 'board_scale.dart';
import 'clock_bar.dart';
import 'corner_buttons.dart';
import 'corner_panel.dart';
import 'finish_confirm.dart';
import 'score_footer.dart';
import 'scoreboard_text.dart';

/// What the board asks the screen to do: an action, with its corner, points and reason.
typedef BoardAction = void Function(
  MatchAction action, {
  Side? side,
  int points,
  String? finish,
  String? reason,
});

/// The scoreboard as in Raul's design (2026-11-30), from before the start to after the end:
/// red, the clock's strip, blue and the foot, in portrait. Landscape (a phone on its side, a
/// tablet, a computer): red | the strip as a column, with the foot | blue. Finalizar asks
/// first (TN-6).
class LiveBoard extends StatefulWidget {
  const LiveBoard({
    super.key,
    required this.view,
    required this.locks,
    required this.onAction,
    required this.onAdjust,
    required this.onFlag,
    required this.onNext,
    required this.onReopen,
  });

  final MatchView view;

  /// The actions each corner cannot score now (MatchController.locks).
  final Map<String, ActionBlock> Function(Side side) locks;
  final BoardAction onAction;
  final void Function(Duration delta) onAdjust;
  final void Function(Side side) onFlag;
  final VoidCallback onNext;
  final VoidCallback onReopen;

  @override
  State<LiveBoard> createState() => _LiveBoardState();
}

class _LiveBoardState extends State<LiveBoard> {
  /// On a tie waiting for the mat manager, "Corregir" brings the points back: one was missing.
  var _correcting = false;

  /// Below this a corner side by side (a phone on its side) has no height for tall buttons and
  /// the score (GR-1).
  static const _shortCorner = 420.0;

  /// Below this the corner keeps its height for the score, not why each point was scored.
  static const _reasonsFrom = 400.0;

  /// From this height the landscape column stacks the foot's buttons, big.
  static const _stackedFootFrom = 520.0;

  @override
  Widget build(BuildContext context) {
    final view = widget.view;
    final locked = view.review != null;
    final over = view.endReason != null;
    ScoreFooter footer({required bool stacked}) => ScoreFooter(
      view: view,
      over: over,
      stacked: stacked,
      onAction: _foot,
      onNext: widget.onNext,
      onCorrect: () => setState(() => _correcting = !_correcting),
      onReopen: widget.onReopen,
    );
    return Column(
      children: [
        if (locked) const _ReviewBanner(),
        Expanded(
          child: LayoutBuilder(
            builder: (context, size) => _layout(
              size,
              // A phone on its side has no height for the stacked foot.
              footer(
                stacked:
                    size.maxWidth > size.maxHeight &&
                    size.maxHeight >= _stackedFootFrom,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _foot(MatchAction action) async {
    if (action == MatchAction.finish &&
        !await confirmFinish(context, widget.view)) {
      return;
    }
    widget.onAction(action);
  }

  Widget _layout(BoxConstraints size, Widget footer) {
    final landscape = size.maxWidth > size.maxHeight;
    final k = BoardScale.of(context);
    final cornerHeight = landscape
        ? size.maxHeight
        : (size.maxHeight - (stripHeight + ScoreFooter.height) * k) / 2;
    // Upright, a corner is wider than tall: the buttons in two rows, Avisos and the finishes at
    // their ends; a phone on its side has little height too.
    final short = !landscape || cornerHeight < _shortCorner;
    final reasons = cornerHeight >= _reasonsFrom;
    Widget corner(Side side) =>
        Expanded(child: _corner(side, short, reasons, landscape && short));
    Widget strip({required bool portrait}) => ClockBar(
      view: widget.view,
      portrait: portrait,
      footer: portrait ? null : footer,
      onAction: widget.onAction,
      onAdjust: widget.onAdjust,
    );
    if (landscape) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.s),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            corner(Side.red),
            SizedBox(
              width: (size.maxWidth * 0.3).clamp(280, 460),
              child: strip(portrait: false),
            ),
            corner(Side.blue),
          ],
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.s),
      child: Column(
        spacing: AppSpacing.s,
        children: [
          corner(Side.red),
          strip(portrait: true),
          corner(Side.blue),
          footer,
        ],
      ),
    );
  }

  Widget _corner(Side side, bool short, bool reasons, bool scoreBeside) {
    final view = widget.view;
    final corner = view.corner(side);
    final locked = view.review != null;
    final pending = !view.started && !view.finished;
    // Nothing scores before the clock was first started (decided with Raul, 2026-11-06).
    final scoring = view.endReason == null && !locked && view.started;
    // The last action's point, once the clock shows 0:00 (F1-3).
    final overtime = view.endReason == EndReason.time && !locked;
    final deciding = !locked && !_correcting;
    return CornerPanel(
      side: side,
      corner: corner,
      winner: view.finished && view.winner == side,
      reasons: reasons ? pointReasons(view, side) : const [],
      scoreBeside: scoreBeside,
      note: pending
          ? restNote(AppLocalizations.of(context), corner, DateTime.now())
          : null,
      buttons: pending || view.finished
          ? null
          : CornerButtons(
              side: side,
              corner: corner,
              scoring: view.scoring,
              extraTimeDue: view.needsExtraTime && deciding,
              matManagerDue: view.needsMatManagerDecision && deciding,
              locks: widget.locks(side),
              short: short,
              canPoint: scoring || overtime,
              canSanction: scoring,
              canWarn: scoring || overtime,
              // A correction: also once the time or the points ended it, not after a
              // disqualification.
              canRemove:
                  !locked &&
                  view.started &&
                  view.endReason != EndReason.disqualification &&
                  corner.points > 0,
              onPoint: (value, reason) => widget.onAction(
                MatchAction.point,
                side: side,
                points: value,
                reason: reason,
              ),
              onRemovePoint: (value) => widget.onAction(
                MatchAction.pointRemoved,
                side: side,
                points: value,
              ),
              onChoice: (choice) => widget.onAction(
                choice.action,
                side: side,
                finish: choice.finish,
              ),
              onFlag: () => widget.onFlag(side),
            ),
    );
  }
}

/// The club has to review this match: the mat manager waits.
class _ReviewBanner extends StatelessWidget {
  const _ReviewBanner();

  @override
  Widget build(BuildContext context) {
    final colors = BracketyColors.of(context);
    return Material(
      color: colors.warningContainer,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.m),
        child: Row(
          children: [
            Icon(Icons.gavel, color: colors.onWarningContainer),
            const SizedBox(width: AppSpacing.s),
            Expanded(
              child: Text(
                AppLocalizations.of(context).reviewBannerMatManager,
                style: TextStyle(color: colors.onWarningContainer),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
