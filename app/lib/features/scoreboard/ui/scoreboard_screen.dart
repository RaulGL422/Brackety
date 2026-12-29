import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/keep_screen_on.dart';
import '../../../core/reason_dialog.dart';
import '../../../core/up_button.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../events/state/events_providers.dart';
import '../../events/ui/blocked_event.dart';
import '../../match/data/match_state.dart';
import '../../match/data/match_view.dart';
import '../../match/ui/fighter_text.dart';
import '../../match/ui/mat_label.dart';
import '../../match/ui/timeline_list.dart';
import '../../match/ui/undo_text.dart';
import '../../offline/state/board_providers.dart';
import '../../offline/ui/blocked_pending.dart';
import '../../offline/ui/sync_status_icon.dart';
import '../../rulebook/documents_ui.dart';
import '../state/bell.dart';
import '../state/match_controller.dart';
import 'board_scale.dart';
import 'clock_bar.dart';
import 'live_board.dart';
import 'match_corrections.dart';
import 'match_watch.dart';
import 'scoreboard_band.dart';
import 'test_change_notice.dart';
import 'warnings_sheet.dart';

/// How long the "undone" message stays.
const undoneNotice = Duration(seconds: 3);

/// The mat manager's scoreboard for one match, from before the start to after the end (Raul's
/// mobile design, option B, 2026-11-30): the band, both corners, the clock's strip and the foot.
class ScoreboardScreen extends ConsumerWidget {
  const ScoreboardScreen({super.key, required this.matchId});

  final String matchId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = matchControllerProvider(matchId);
    final match = ref.watch(provider);
    final view = match.value;
    final fallback = view == null
        ? '/'
        : view.matId == null
        ? '/'
        : '/mats/${view.matId}?number=${view.matNumber}';
    void leave() => _leave(context, ref, fallback);
    final blocked = switch (view?.eventId) {
      final eventId? => ref.watch(eventBlockedProvider(eventId)),
      null => false,
    };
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
          child: BoardScale(
            factor: BoardScale.fit(MediaQuery.sizeOf(context)),
            child: BlockedEventFrame(
              eventId: view?.eventId,
              child: Scaffold(
                appBar: _band(context, ref, view, fallback, leave, blocked),
                body: Column(
                  children: [
                    BlockedPending(eventId: view?.eventId),
                    Expanded(
                      child: AsyncView(
                        value: match,
                        onRetry: () => ref.invalidate(provider),
                        data: (view) => blocked
                            ? MatchWatch(view: view, follow: false)
                            : TestChangeNotice(
                                view: view,
                                child: _board(context, ref, view, leave),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _board(
    BuildContext context,
    WidgetRef ref,
    MatchView view,
    VoidCallback leave,
  ) => LiveBoard(
    view: view,
    locks: ref.read(matchControllerProvider(matchId).notifier).locks,
    onAction: (action, {side, points = 1, finish, reason}) async {
      await _act(
        context,
        ref,
        view,
        action,
        side: side,
        points: points,
        finish: finish,
        reason: reason,
      );
      // Finalizar is confirmed first: then straight back to the mat, no «Siguiente combate» on
      // top (Raul, 2026-12-10). Refused: stay, the toast says why.
      final finished =
          ref.read(matchControllerProvider(matchId)).value?.finished ?? false;
      if (action == MatchAction.finish && finished && context.mounted) {
        leave();
      }
    },
    onAdjust: (delta) =>
        _send(context, ref, MatchAction.clockAdjust, delta: delta),
    onFlag: (side) => _warn(context, ref, view, side),
    onNext: leave,
    onReopen: () => reopenMatch(context, ref, matchId),
  );

  // The band on top: back to the mat, where and which match, sync state, the timeline and "…"
  // with the cancel, away from the foot's buttons (TN-6).
  PreferredSizeWidget _band(
    BuildContext context,
    WidgetRef ref,
    MatchView? view,
    String fallback,
    VoidCallback leave,
    bool blocked,
  ) {
    final l10n = AppLocalizations.of(context);
    final k = BoardScale.fit(MediaQuery.sizeOf(context));
    return AppBar(
      backgroundColor: BracketyColors.of(context).band,
      foregroundColor: BracketyColors.of(context).onBand,
      toolbarHeight: 64 * k,
      iconTheme: IconThemeData(size: 24 * k),
      actionsIconTheme: IconThemeData(size: 24 * k),
      leading: UpButton(
        label: view == null ? l10n.eventsTitle : matLabel(l10n, view.matNumber),
        fallback: fallback,
        onPressed: leave,
      ),
      leadingWidth: UpButton.leadingWidth(context),
      titleSpacing: 0,
      title: view == null ? null : BandTitle(view: view),
      actions: [
        if (view?.eventId case final eventId?)
          DocumentsButton(eventId: eventId, test: view!.test),
        const SyncStatusIcon(),
        if (view != null)
          IconButton(
            tooltip: l10n.timeline,
            icon: const Icon(Icons.history),
            onPressed: () => _showTimeline(context, view),
          ),
        if (view != null && view.started && !view.finished && !blocked)
          PopupMenuButton<void>(
            tooltip: l10n.bandMore,
            icon: const Icon(Icons.more_horiz),
            itemBuilder: (_) => [
              PopupMenuItem(
                onTap: () => cancelMatch(context, ref, matchId),
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.block),
                  title: Text(l10n.cancelMatch),
                ),
              ),
            ],
          ),
      ],
    );
  }

  Future<void> _leave(
    BuildContext context,
    WidgetRef ref,
    String fallback,
  ) async {
    final provider = matchControllerProvider(matchId);
    final view = ref.read(provider).value;
    final blocked =
        view?.eventId != null && ref.read(eventBlockedProvider(view!.eventId!));
    if (view != null &&
        !blocked &&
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
            action == MatchAction.matManagerDecision)) {
      final cornerTitle = view.corner(side).title(l10n);
      final what =
          finish ??
          (action == MatchAction.matManagerDecision
              ? l10n.endMatManager
              : l10n.tlExtraTime);
      final confirmed = await confirmAction(
        context,
        title: l10n.winConfirmTitle(what),
        body: l10n.winConfirmBody(cornerTitle),
        confirmLabel: l10n.winConfirm,
      );
      if (!confirmed || !context.mounted) return;
      reason = finish;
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

  /// The flag: the warnings sheet; a reason picked there is sent at once, another one (and a
  /// one-hand warning or a disqualification) is written first.
  Future<void> _warn(
    BuildContext context,
    WidgetRef ref,
    MatchView view,
    Side side,
  ) async {
    final l10n = AppLocalizations.of(context);
    final corner = view.corner(side);
    final choice = await showWarnings(
      context,
      corner: corner,
      name: corner.label(l10n),
      scoring: view.scoring,
      reasons: view.warningReasons,
    );
    if (choice == null || !context.mounted) return;
    var reason = choice.reason;
    if (choice.ask) {
      final action = choice.action;
      reason = await askReason(
        context,
        title: l10n.reasonTitle(switch (action) {
          MatchAction.oneHandWarning => l10n.actionOneHand,
          MatchAction.disqualification => l10n.actionDisqualify,
          _ => l10n.actionWarning,
        }, corner.title(l10n)),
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
    await _send(context, ref, choice.action, side: side, reason: reason);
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
        MatchRefusal.noMatManagerDecision => l10n.refusalNoMatManagerDecision,
        MatchRefusal.matManagerPending => l10n.refusalMatManagerPending,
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
