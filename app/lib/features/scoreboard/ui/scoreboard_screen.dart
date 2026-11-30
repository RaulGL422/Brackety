import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/keep_screen_on.dart';
import '../../../core/reason_dialog.dart';
import '../../../core/up_button.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../match/data/match_state.dart';
import '../../match/data/match_view.dart';
import '../../match/ui/fighter_text.dart';
import '../../match/ui/mat_label.dart';
import '../../match/ui/timeline_list.dart';
import '../../match/ui/undo_text.dart';
import '../../offline/state/board_providers.dart';
import '../../offline/ui/sync_status_icon.dart';
import '../state/bell.dart';
import '../state/match_controller.dart';
import 'clock_bar.dart';
import 'corner_buttons.dart';
import 'corner_panel.dart';
import 'final_score.dart';
import 'match_corrections.dart';
import 'undo_reset_buttons.dart';

/// How long the "undone" message stays.
const undoneNotice = Duration(seconds: 3);

/// The referee's scoreboard for one tambo match: clock, both corners, undo and finish.
class ScoreboardScreen extends ConsumerWidget {
  const ScoreboardScreen({super.key, required this.matchId});

  final String matchId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final provider = matchControllerProvider(matchId);
    final match = ref.watch(provider);
    final view = match.value;
    final fallback = view == null
        ? '/'
        : view.matId == null
        ? '/'
        : '/mats/${view.matId}?number=${view.matNumber}';
    void leave() => _leave(context, ref, fallback);
    // Any tap opens the browser's audio, so the bells that come later by themselves sound.
    return Listener(
      onPointerUp: (_) => ref.read(bellProvider).unlock(),
      // Leaving a match whose time is over finishes it, as the button does: going back by
      // mistake must not leave it open on the mat.
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) leave();
        },
        // The device's theme (Raul, 2026-11-30): the corners keep red and blue at full strength.
        child: KeepScreenOn(
          child: Scaffold(
            appBar: AppBar(
              leading: UpButton(
                label: view == null
                    ? l10n.eventsTitle
                    : matLabel(l10n, view.matNumber),
                fallback: fallback,
                onPressed: leave,
              ),
              leadingWidth: UpButton.leadingWidth(context),
              title: view == null ? null : _Title(view: view),
              actions: [
                const SyncStatusIcon(),
                if (view != null && view.started && !view.finished)
                  IconButton(
                    tooltip: l10n.cancelMatch,
                    icon: const Icon(Icons.block),
                    onPressed: () => cancelMatch(context, ref, matchId),
                  ),
                if (view != null)
                  IconButton(
                    tooltip: l10n.timeline,
                    icon: const Icon(Icons.history),
                    onPressed: () => _showTimeline(context, view),
                  ),
              ],
            ),
            body: Column(
              children: [
                Expanded(
                  child: AsyncView(
                    value: match,
                    onRetry: () => ref.invalidate(provider),
                    data: (view) => view.finished
                        ? _Finished(
                            view: view,
                            onReopen: () => reopenMatch(context, ref, matchId),
                          )
                        : _Live(
                            view: view,
                            locks: ref.read(provider.notifier).locks,
                            onAction:
                                (action, {side, points = 1, finish, reason}) =>
                                    _act(
                                      context,
                                      ref,
                                      view,
                                      action,
                                      side: side,
                                      points: points,
                                      finish: finish,
                                      reason: reason,
                                    ),
                            onAdjust: (delta) => _send(
                              context,
                              ref,
                              MatchAction.clockAdjust,
                              delta: delta,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _leave(
    BuildContext context,
    WidgetRef ref,
    String fallback,
  ) async {
    final provider = matchControllerProvider(matchId);
    final view = ref.read(provider).value;
    if (view != null &&
        !view.finished &&
        view.review == null &&
        matchOver(view, ref.read(provider.notifier).remainingNow())) {
      await _act(context, ref, view, MatchAction.finish);
      // Refused: stay, the toast says why.
      if (!context.mounted || ref.read(provider).value?.finished != true) {
        return;
      }
    }
    UpButton.go(context, fallback);
  }

  Future<void> _act(
    BuildContext context,
    WidgetRef ref,
    MatchView view,
    MatchAction action, {
    Side? side,
    int points = 1,
    String? finish,
    String? reason,
  }) async {
    final l10n = AppLocalizations.of(context);
    // A win at once ends the match: said out loud first. The finish's name is its reason.
    if (side != null &&
        (action == MatchAction.submission ||
            action == MatchAction.extraTime ||
            action == MatchAction.refereeDecision)) {
      final cornerTitle = view.corner(side).title(l10n);
      final what =
          finish ??
          (action == MatchAction.refereeDecision
              ? l10n.endReferee
              : l10n.tlExtraTime);
      final confirmed = await confirmAction(
        context,
        title: l10n.winConfirmTitle(what),
        body: l10n.winConfirmBody(cornerTitle),
        confirmLabel: l10n.winConfirm,
      );
      if (!confirmed || !context.mounted) return;
      reason = finish;
    } else if (side != null &&
        action != MatchAction.point &&
        action != MatchAction.pointRemoved) {
      final label = switch (action) {
        MatchAction.oneHandWarning => l10n.actionOneHand,
        MatchAction.disqualification => l10n.actionDisqualify,
        _ => l10n.actionWarning,
      };
      reason = await askReason(
        context,
        title: l10n.reasonTitle(label, view.corner(side).title(l10n)),
        confirmLabel: action == MatchAction.disqualification
            ? l10n.reasonApplyDisqualify
            : l10n.reasonApplyWarning,
        destructive: action == MatchAction.disqualification,
        suggestions: action == MatchAction.oneHandWarning
            ? const []
            : view.warningReasons,
      );
      if (reason == null || !context.mounted) return;
    }
    await _send(
      context,
      ref,
      action,
      side: side,
      reason: reason,
      points: points,
      undoing: action == MatchAction.undo ? view.lastUndoable : null,
    );
    // The match is over: the mat board must show the next recommendation.
    if (action == MatchAction.finish && view.matId != null) {
      ref.invalidate(matBoardProvider(view.matId!));
      ref.invalidate(cachedBoardProvider(view.matId!));
    }
  }

  Future<void> _send(
    BuildContext context,
    WidgetRef ref,
    MatchAction action, {
    Side? side,
    String? reason,
    Duration? delta,
    int points = 1,
    TimelineEntry? undoing,
  }) async {
    final l10n = AppLocalizations.of(context);
    final toasts = Toasts.of(context);
    final refused = await ref
        .read(matchControllerProvider(matchId).notifier)
        .send(action, side: side, reason: reason, delta: delta, points: points);
    if (refused != null) {
      toasts.show(_refusalText(l10n, refused), kind: ToastKind.error);
    } else if (undoing != null) {
      toasts.show(
        l10n.undoneWhat(undoTarget(l10n, undoing)),
        duration: undoneNotice,
      );
    }
  }

  static String _refusalText(AppLocalizations l10n, ActionRefusal refusal) =>
      switch (refusal.local) {
        null => l10n.actionRefused(refusal.detail ?? ''),
        MatchRefusal.finished => l10n.refusalFinished,
        MatchRefusal.over => l10n.refusalOver,
        MatchRefusal.notStarted => l10n.refusalNotStarted,
        MatchRefusal.running => l10n.refusalRunning,
        MatchRefusal.notRunning => l10n.refusalNotRunning,
        MatchRefusal.nothingToUndo => l10n.refusalNothingToUndo,
        MatchRefusal.notOver => l10n.refusalNotOver,
        MatchRefusal.notFinished => l10n.refusalNotFinished,
        MatchRefusal.notForAge => l10n.refusalNotForAge,
        MatchRefusal.inReview => l10n.refusalInReview,
        MatchRefusal.matBusy => l10n.refusalMatBusy,
        MatchRefusal.resting => l10n.refusalResting,
        MatchRefusal.noPoints => l10n.refusalNoPoints,
        MatchRefusal.clockRunning => l10n.refusalClockRunning,
        MatchRefusal.clockLimit => l10n.refusalClockLimit,
        MatchRefusal.notInThisSport => l10n.refusalNotInThisSport,
        MatchRefusal.invalidValue => l10n.refusalInvalidValue,
        MatchRefusal.noExtraTime => l10n.refusalNoExtraTime,
        MatchRefusal.extraTimePending => l10n.refusalExtraTimePending,
        MatchRefusal.reasonNeeded => l10n.refusalReasonNeeded,
        MatchRefusal.locked => l10n.refusalLocked,
        MatchRefusal.missingRequired => l10n.refusalMissingRequired,
        MatchRefusal.noRefereeDecision => l10n.refusalNoRefereeDecision,
        MatchRefusal.refereePending => l10n.refusalRefereePending,
      };

  void _showTimeline(BuildContext context, MatchView view) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        builder: (_, controller) => TimelineList(
          view: view,
          controller: controller,
          markNextUndo: true,
        ),
      ),
    );
  }
}

/// Portrait: the controls on top and the corners stacked. Landscape (wider than tall: phone
/// on its side, tablet, desktop): red | controls | blue.
class _Live extends StatelessWidget {
  const _Live({
    required this.view,
    required this.locks,
    required this.onAction,
    required this.onAdjust,
  });

  final MatchView view;

  /// The actions each corner cannot score now (MatchController.locks).
  final Map<String, ActionLock> Function(Side side) locks;
  final void Function(
    MatchAction action, {
    Side? side,
    int points,
    String? finish,
    String? reason,
  })
  onAction;
  final void Function(Duration delta) onAdjust;

  /// Share of the height the clock takes in portrait.
  static const _clockShare = 0.11;

  /// Below this a corner cannot take a third row of buttons and still show the score (GR-1).
  static const _shortCorner = 320.0;

  @override
  Widget build(BuildContext context) {
    final locked = view.review != null;
    // Nothing scores before the clock was first started (decided with Raul, 2026-11-06).
    final scoring = view.endReason == null && !locked && view.started;
    // The last action's point, once the clock shows 0:00 (F1-3).
    final overtime = view.endReason == EndReason.time && !locked;
    Widget corner(Side side, {required bool short}) => Expanded(
      child: CornerPanel(
        side: side,
        corner: view.corner(side),
        buttons: CornerButtons(
          side: side,
          corner: view.corner(side),
          scoring: view.scoring,
          extraTimeDue: view.needsExtraTime && !locked,
          refereeDue: view.needsRefereeDecision && !locked,
          locks: locks(side),
          short: short,
          canPoint: scoring || overtime,
          canSanction: scoring,
          // A correction: also once the time or the points ended it, not after a disqualification.
          canRemove:
              !locked &&
              view.started &&
              view.endReason != EndReason.disqualification &&
              view.corner(side).points > 0,
          onPoint: (value, reason) => onAction(
            MatchAction.point,
            side: side,
            points: value,
            reason: reason,
          ),
          onRemovePoint: (value) =>
              onAction(MatchAction.pointRemoved, side: side, points: value),
          onChoice: (choice) =>
              onAction(choice.action, side: side, finish: choice.finish),
        ),
      ),
    );
    return Column(
      children: [
        if (locked) const _ReviewBanner(),
        Expanded(
          child: LayoutBuilder(
            builder: (context, size) {
              final landscape = size.maxWidth > size.maxHeight;
              // About each corner's height: stacked in portrait, under the clock.
              final short =
                  (landscape ? size.maxHeight : size.maxHeight / 3) <
                  _shortCorner;
              if (landscape) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    corner(Side.red, short: short),
                    Expanded(
                      child: ClockBar(
                        view: view,
                        onAction: onAction,
                        onAdjust: onAdjust,
                      ),
                    ),
                    corner(Side.blue, short: short),
                  ],
                );
              }
              // Red, the clock's strip, blue, and undo at the foot, under the thumb.
              return Column(
                children: [
                  corner(Side.red, short: short),
                  ClockBar(
                    view: view,
                    onAction: onAction,
                    onAdjust: onAdjust,
                    clockHeight: size.maxHeight * _clockShare,
                  ),
                  corner(Side.blue, short: short),
                  Padding(
                    padding: const EdgeInsets.all(AppSpacing.s),
                    child: SizedBox(
                      height: AppSizes.scoreTouchTarget,
                      width: double.infinity,
                      child: UndoButton(view: view, onAction: onAction),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

/// Mat and group; with a test (Trofeo de Navidad), its name first, as the referee plays it.
class _Title extends StatelessWidget {
  const _Title({required this.view});

  final MatchView view;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final where = l10n.scoreboardTitle(
      matLabel(l10n, view.matNumber),
      view.groupNumber,
    );
    final test = view.test;
    if (test == null) return Text(where);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Shrunk, never cut: "…de pie" and "…en suelo" differ only at the end.
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Text(test, maxLines: 1),
        ),
        Text(
          where,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}

/// The club has to review this match: the referee waits.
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
                AppLocalizations.of(context).reviewBannerReferee,
                style: TextStyle(color: colors.onWarningContainer),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The result, then the timeline: side by side in landscape.
class _Finished extends StatelessWidget {
  const _Finished({required this.view, required this.onReopen});

  final MatchView view;

  /// Always offered: the server says no while another match is on the mat.
  final VoidCallback onReopen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final summary = SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.l),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.m,
        children: [
          Text(
            l10n.matchFinished,
            style: Theme.of(context).textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),
          FinalScore(view: view),
          // Side by side: on a short phone a second row went under the timeline, out of sight.
          Row(
            spacing: AppSpacing.s,
            children: [
              Expanded(
                child: FilledButton.icon(
                  icon: const Icon(Icons.arrow_back),
                  label: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(l10n.backToMat),
                  ),
                  onPressed: () => context.canPop()
                      ? context.pop()
                      : context.go('/mats/${view.matId}'),
                ),
              ),
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.lock_open),
                  label: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(l10n.reopenMatch),
                  ),
                  onPressed: onReopen,
                ),
              ),
            ],
          ),
        ],
      ),
    );
    return LayoutBuilder(
      builder: (context, size) => size.maxWidth > size.maxHeight
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: summary),
                const VerticalDivider(width: 1),
                Expanded(child: TimelineList(view: view)),
              ],
            )
          : Column(
              children: [
                Flexible(child: summary),
                const Divider(height: 1),
                Expanded(child: TimelineList(view: view)),
              ],
            ),
    );
  }
}
