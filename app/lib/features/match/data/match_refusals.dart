part of 'match_state.dart';

/// Why an action cannot happen now: the server's `MatchState.refuse`, then what the offline
/// queue checks on top (`notForAge`, `inReview`, `matBusy`), which the server would turn into
/// a review.
enum MatchRefusal {
  finished,
  over,
  notStarted,
  running,
  notRunning,
  nothingToUndo,
  notOver,
  notFinished,
  noPoints,
  clockRunning,
  clockLimit,

  /// The action does not exist in this sport (a submission in tambo).
  notInThisSport,

  /// No action of the sport is worth that many points.
  invalidValue,

  /// The extra time is only for a tie that no tiebreaker settles.
  noExtraTime,

  /// Tied after every tiebreaker: the extra time comes before finishing.
  extraTimePending,

  /// Several actions share the value: the point says which one.
  reasonNeeded,

  /// The fighter cannot score this action again yet (once per match, or until another one).
  locked,

  /// The fighter has not scored the actions this one requires.
  missingRequired,

  /// The mat manager only names the winner of a tie that no tiebreaker settles.
  noMatManagerDecision,

  /// Tied after every tiebreaker: the mat manager names the winner before finishing.
  matManagerPending,
  notForAge,
  inReview,
  matBusy,

  /// A fighter has not had the least rest since their last match.
  resting,
}

/// The checks of [MatchState.refuse]: the same as the server's `MatchRefusals`.
extension _MatchRefusals on MatchState {
  // An action this sport does not have, or a point of no action of it.
  MatchRefusal? _refuseBySport(MatchAction action, int value, String? reason) {
    final notInThisSport = switch (action) {
      MatchAction.oneHandWarning => !scoring.oneHandWarnings,
      MatchAction.submission => scoring.finishes.isEmpty,
      MatchAction.extraTime => !scoring.hasExtraTime,
      MatchAction.matManagerDecision => !scoring.hasMatManagerDecision,
      MatchAction.positionReset => !scoring.hasPositionReset,
      MatchAction.clockAdjust => !timed,
      _ => false,
    };
    if (notInThisSport) return MatchRefusal.notInThisSport;
    if (action == MatchAction.point || action == MatchAction.pointRemoved) {
      final worth = scoring.actionsWorth(value);
      if (worth.isEmpty ||
          (reason != null && scoring.action(value, reason) == null)) {
        return MatchRefusal.invalidValue;
      }
      if (action == MatchAction.point && reason == null && worth.length > 1) {
        return MatchRefusal.reasonNeeded;
      }
    }
    return null;
  }

  // By where the match is: started, running, over, tied.
  MatchRefusal? _refuseByState(
    MatchAction action,
    DateTime now,
    Side? side,
    Duration delta,
    int value,
  ) {
    final end = endReason(now);
    final over = end != null;
    // The time ended the match, but the last action's point may still come (tambo, F1-3).
    final overButTime = end != null && end != EndReason.time;
    return switch (action) {
      MatchAction.start =>
        over
            ? MatchRefusal.over
            : isRunning(now)
            ? MatchRefusal.running
            : null,
      MatchAction.stop => isRunning(now) ? null : MatchRefusal.notRunning,
      MatchAction.point =>
        (scoring.pointsAfterTime ? overButTime : over)
            ? MatchRefusal.over
            : !_started
            ? MatchRefusal.notStarted
            : null,
      // Conduct after the bell is still sanctioned (Raul, 2026-12-18).
      MatchAction.warning ||
      MatchAction.oneHandWarning ||
      MatchAction.disqualification =>
        overButTime
            ? MatchRefusal.over
            : !_started
            ? MatchRefusal.notStarted
            : null,
      MatchAction.submission || MatchAction.positionReset =>
        over
            ? MatchRefusal.over
            : !_started
            ? MatchRefusal.notStarted
            : null,
      MatchAction.pointRemoved => _refusePointRemoved(side, value),
      MatchAction.clockAdjust => _refuseClockAdjust(now, delta, overButTime),
      MatchAction.extraTime =>
        needsExtraTime(now) ? null : MatchRefusal.noExtraTime,
      MatchAction.matManagerDecision =>
        needsMatManagerDecision(now) ? null : MatchRefusal.noMatManagerDecision,
      MatchAction.undo =>
        _lastUndoable == null ? MatchRefusal.nothingToUndo : null,
      MatchAction.finish =>
        !over
            ? MatchRefusal.notOver
            : needsExtraTime(now)
            ? MatchRefusal.extraTimePending
            : needsMatManagerDecision(now)
            ? MatchRefusal.matManagerPending
            : null,
      MatchAction.cancel => _started ? null : MatchRefusal.notStarted,
      MatchAction.reopen => MatchRefusal.notFinished,
    };
  }

  // A correction: also once the time or the points ended the match, which it may reopen.
  MatchRefusal? _refusePointRemoved(Side? side, int value) {
    if (!_started) return MatchRefusal.notStarted;
    if (_disqualified != null ||
        _submittedBy != null ||
        _extraTimeWinner != null ||
        _matManagerWinner != null) {
      return MatchRefusal.over;
    }
    return side != null && _tallies[side]!.points < value
        ? MatchRefusal.noPoints
        : null;
  }

  MatchRefusal? _refuseClockAdjust(
    DateTime now,
    Duration delta,
    bool overButTime,
  ) {
    if (isRunning(now)) return MatchRefusal.clockRunning;
    if (overButTime) return MatchRefusal.over;
    return _cannotAdjust(now, delta) ? MatchRefusal.clockLimit : null;
  }
}
