import 'package:intl/intl.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../match/data/match_view.dart';
import '../../match/ui/fighter_text.dart';
import '../../match/ui/timeline_list.dart';
import '../../match/ui/undo_text.dart';

/// The words of the scoreboard around the buttons (the mobile design approved by Raul,
/// 2026-11-30): the note under the clock, the foot and each corner's rest.

/// How the notes name [side]'s fighter, as in the design ("Gana Lucía"): a person by the first
/// name, a team as "Equipo N". Two Noas on the mat: as many words as tell them apart ("Noa Díaz").
String shortName(AppLocalizations l10n, MatchView view, Side side) {
  final corner = view.corner(side);
  if (corner.teamNumber != null) return corner.label(l10n);
  final words = corner.name.split(' ');
  final other = view
      .corner(side == Side.red ? Side.blue : Side.red)
      .name
      .split(' ');
  for (var n = 1; n < words.length; n++) {
    final start = words.take(n).join(' ');
    if (start != other.take(n).join(' ')) return start;
  }
  return corner.name;
}

/// "a, b o c".
String orList(AppLocalizations l10n, List<String> items) => items.length < 2
    ? items.join()
    : l10n.orList(items.sublist(0, items.length - 1).join(', '), items.last);

/// How the winner won: "por puntos", "por sumisión"…
String winHow(AppLocalizations l10n, MatchView view) {
  final finish = view.timeline
      .where((e) => e.action == MatchAction.submission && !e.undone)
      .lastOrNull
      ?.reason;
  return switch (view.endReason) {
    EndReason.superiority => l10n.howSuperiority,
    EndReason.disqualification => l10n.howDisqualification,
    EndReason.warnings => l10n.howWarnings,
    EndReason.submission => l10n.howFinish(finish ?? l10n.tlSubmission),
    EndReason.extraTime => l10n.howExtraTime,
    EndReason.matManager => l10n.howMatManager,
    EndReason.points || EndReason.time || null => l10n.howPoints,
  };
}

/// "Gana Lucía por puntos, 3 a 1", or the draw.
String resultNote(AppLocalizations l10n, MatchView view) {
  final winner = view.winner;
  final (red, blue) = (view.red.points, view.blue.points);
  return winner == null
      ? l10n.noteDraw(red, blue)
      : l10n.noteWins(
          shortName(l10n, view, winner),
          winHow(l10n, view),
          red,
          blue,
        );
}

/// Under the clock: what the mat manager has to know right now, or null.
String? stripNote(AppLocalizations l10n, MatchView view, {required bool over}) {
  if (view.finished) return resultNote(l10n, view);
  if (view.needsMatManagerDecision) return l10n.noteMatManagerTie;
  if (view.needsExtraTime) return l10n.noteExtraTimeTie;
  if (view.endReason == EndReason.time) {
    return view.scoring.pointsAfterTime
        ? l10n.noteTimeUpLastPoint
        : l10n.noteTimeUp;
  }
  // Over, not finished yet: the foot says who wins if the mat manager finishes.
  if (over) return endLabel(l10n, view.endReason);
  if (!view.timed) {
    return view.pointsLimit > 0 ? l10n.noteLimit(view.pointsLimit) : null;
  }
  if (view.started && !view.running) return l10n.noteStopped;
  return view.pointsLimit > 0 ? l10n.noteLimit(view.pointsLimit) : null;
}

/// The foot's words: who to call, the last action, or what finishing gives.
String footerText(AppLocalizations l10n, MatchView view, {required bool over}) {
  if (view.finished) return l10n.footerSaved;
  if (!view.started) return l10n.footerCallFighters;
  if (view.needsMatManagerDecision || view.needsExtraTime) {
    return l10n.footerMissingPoint;
  }
  final winner = view.winner;
  if (over && winner != null) {
    return l10n.footerWinsIfFinish(
      shortName(l10n, view, winner),
      winHow(l10n, view),
    );
  }
  final last = view.lastUndoable;
  return last == null ? '' : l10n.footerLast(lastAction(l10n, view, last));
}

/// "+1 Derribar, Lucía García"; any other action as Undo names it.
String lastAction(AppLocalizations l10n, MatchView view, TimelineEntry e) {
  final side = e.side;
  if (e.action != MatchAction.point || side == null) return undoTarget(l10n, e);
  return l10n
      .footerLastPoint(e.points, e.reason ?? '', shortName(l10n, view, side))
      .replaceAll('  ', ' ')
      .replaceAll(' ,', ',');
}

/// Why each point of [side] still standing was scored, oldest first: "+2 Derribo". A −N takes
/// back the newest of its value.
List<String> pointReasons(MatchView view, Side side) {
  final points = <TimelineEntry>[];
  for (final e in view.timeline) {
    if (e.undone || e.side != side) continue;
    if (e.action == MatchAction.point) points.add(e);
    if (e.action == MatchAction.pointRemoved) {
      final taken = points.lastIndexWhere((p) => p.points == e.points);
      if (taken >= 0) points.removeAt(taken);
    }
  }
  return [
    for (final p in points)
      if (p.reason case final reason?) '+${p.points} $reason',
  ];
}

/// Before the match: "Puede empezar: descansó 1:20", or until when they rest.
String restNote(AppLocalizations l10n, Corner corner, DateTime now) {
  final ready = corner.readyAt;
  if (ready != null && ready.isAfter(now)) {
    return l10n.cornerResting(DateFormat.Hm().format(ready.toLocal()));
  }
  final last = corner.lastMatchEnd;
  return last == null
      ? l10n.cornerReady
      : l10n.cornerRested(clockText(now.difference(last)));
}
