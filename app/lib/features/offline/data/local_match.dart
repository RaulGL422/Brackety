import '../../match/data/mat_board.dart';
import '../../match/data/match_state.dart';
import '../../match/data/match_view.dart';
import '../../match/data/offline_op.dart';

/// A match as the device shows it: the last view from the server with the queued actions
/// replayed on top, the way the server will apply them (`MatchWriter.append`).
class LocalMatch {
  LocalMatch._(this.view, this._state, this._lastAt);

  /// [pending]: this match's queued actions, in order; [now]: the corrected device time.
  /// [heldForReview]: a 409 said so before any view with the review came.
  factory LocalMatch.project(
    MatchView server,
    List<OfflineOp> pending,
    DateTime now, {
    bool heldForReview = false,
  }) {
    // The server's timeline already says what is undone, so its undos are not needed again.
    final entries = <MatchEntry>[
      for (final (i, e) in server.timeline.indexed)
        if (e.action != MatchAction.undo && !e.undone)
          MatchEntry(
            id: e.id ?? 'server-$i',
            action: e.action,
            side: e.side,
            at: e.at,
            delta: e.delta ?? Duration.zero,
            value: e.points,
            reason: e.reason,
          ),
    ];
    final timeline = [...server.timeline];
    var lastAt = server.timeline.lastOrNull?.at;
    MatchState replay() => MatchState.replay(
      length: server.length,
      pointsLimit: server.pointsLimit,
      scoring: server.scoring,
      entries: entries,
    );
    for (final op in pending) {
      final at = lastAt != null && op.at.isBefore(lastAt) ? lastAt : op.at;
      final before = replay();
      // The server would put the match in review; the device just leaves it out.
      if (before.refuse(
            op.action,
            at,
            side: op.side,
            delta: op.delta ?? Duration.zero,
            value: op.points,
            reason: op.reason,
          ) !=
          null) {
        continue;
      }
      entries.add(
        MatchEntry(
          id: op.opId,
          action: op.action,
          side: op.side,
          at: at,
          delta: op.delta ?? Duration.zero,
          value: op.points,
          reason: op.reason,
          target: op.action == MatchAction.undo
              ? before.lastUndoable!.id
              : null,
        ),
      );
      timeline.add(
        TimelineEntry(
          id: op.opId,
          opId: op.opId,
          action: op.action,
          side: op.side,
          reason: op.reason,
          delta: op.delta,
          points: op.points,
          at: at,
          clock: before.elapsedAt(at),
          automatic: false,
          undone: false,
          gaveRivalPoint: false,
          overtime:
              op.action == MatchAction.point &&
              before.remainingAt(at) == Duration.zero,
        ),
      );
      lastAt = at;
      // Points or a disqualification stop the clock, as the server does.
      final after = replay();
      final end = after.endReason(at);
      if (end != null && end != EndReason.time && after.isRunning(at)) {
        entries.add(
          MatchEntry(id: 'stop-${op.opId}', action: MatchAction.stop, at: at),
        );
        timeline.add(
          TimelineEntry(
            id: 'stop-${op.opId}',
            action: MatchAction.stop,
            at: at,
            clock: after.elapsedAt(at),
            automatic: true,
            undone: false,
            gaveRivalPoint: false,
          ),
        );
      }
    }
    final state = replay();
    final undone = {
      for (final e in entries)
        if (e.target != null) e.target,
    };
    Corner corner(Side side) => server
        .corner(side)
        .withTally(
          points: state.points(side),
          warnings: state.warnings(side),
          oneHandWarnings: state.oneHandWarnings(side),
          disqualified: state.disqualified == side,
        );
    final view = pending.isEmpty && !heldForReview
        ? _serverAt(server, now)
        : MatchView(
            id: server.id,
            eventId: server.eventId,
            matId: server.matId,
            matNumber: server.matNumber,
            groupNumber: server.groupNumber,
            // A cancelled match is pending again; a reopened one in progress.
            status: state.finished
                ? MatchStatus.finished
                : state.started
                ? MatchStatus.inProgress
                : MatchStatus.pending,
            length: server.length,
            pointsLimit: server.pointsLimit,
            readyAt: server.readyAt,
            warningReasons: server.warningReasons,
            scoring: server.scoring,
            test: server.test,
            progress: server.progress,
            remaining: state.remainingAt(now),
            running: state.isRunning(now),
            endReason: state.endReason(now),
            ruledWinner: state.winner(now),
            winnerRuled: true,
            needsExtraTime: state.needsExtraTime(now),
            needsMatManagerDecision: state.needsMatManagerDecision(now),
            red: corner(Side.red),
            blue: corner(Side.blue),
            timeline: [
              for (final e in timeline)
                e.id == null
                    ? e
                    : e.withFlags(
                        undone: e.undone || undone.contains(e.id),
                        gaveRivalPoint:
                            e.gaveRivalPoint || state.gaveAutoPoint(e.id!),
                      ),
            ],
            serverTime: server.serverTime,
            review:
                server.review ??
                (heldForReview ? const MatchReview.pending() : null),
          );
    return LocalMatch._(view, state, lastAt);
  }

  // Nothing queued: the server's view is the truth, only its clock moves on since it was sent.
  static MatchView _serverAt(MatchView server, DateTime now) {
    final sent = server.serverTime;
    if (!server.running || sent == null) return server;
    final left = server.remaining - now.difference(sent);
    return server.withRemaining(left.isNegative ? Duration.zero : left);
  }

  final MatchView view;
  final MatchState _state;
  final DateTime? _lastAt;

  /// Why the mat manager cannot do [action] now, checked here before it goes into the queue.
  MatchRefusal? refuse(
    MatchAction action,
    Side? side,
    DateTime now, {
    Duration delta = Duration.zero,
    int points = 1,
    String? reason,
  }) {
    if (view.review != null) return MatchRefusal.inReview;
    if (action == MatchAction.oneHandWarning &&
        side != null &&
        !view.corner(side).oneHandRule) {
      return MatchRefusal.notForAge;
    }
    final lastAt = _lastAt;
    return _state.refuse(
      action,
      lastAt != null && now.isBefore(lastAt) ? lastAt : now,
      side: side,
      delta: delta,
      value: points,
      reason: reason,
    );
  }

  /// Why [side] cannot score [action] now; null if it can.
  ActionBlock? blockOf(Side side, ScoringAction action) =>
      _state.blockOf(side, action);
}
