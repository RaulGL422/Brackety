import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../events/state/events_providers.dart';
import '../../group_standings/data/group_standings.dart';
import '../../group_standings/state/group_standings_providers.dart';
import '../../group_standings/ui/tie_alert.dart';
import '../../match/data/mat_board.dart';
import '../../offline/state/board_providers.dart';
import '../state/mat_ties.dart';

/// The ties waiting on the mat manager's mat (Raul, 2026-12-09: they did not see them). A group's
/// standings load again as its matches end, and a tie to order opens its window on its own, once.
List<MatTie> watchMatTies(
  BuildContext context,
  WidgetRef ref,
  String matId,
  MatBoard board,
) {
  ref.listen(localBoardProvider(matId), (before, now) {
    final (a, b) = (before?.value, now.value);
    final eventId = b?.eventId;
    if (a == null || b == null || eventId == null) return;
    for (final g in b.groups) {
      if (finishedOf(a, g.id) != finishedOf(b, g.id)) {
        ref.invalidate(
          groupStandingsProvider((eventId: eventId, groupId: g.id)),
        );
      }
    }
  });
  final ties = ref.watch(matTiesProvider(matId));
  if (!ref.watch(eventBlockedProvider(board.eventId ?? ''))) {
    _openWindow(context, ref, board, ties);
  }
  return ties;
}

/// The first tie to order that has not opened its window on this device yet.
void _openWindow(
  BuildContext context,
  WidgetRef ref,
  MatBoard board,
  List<MatTie> ties,
) {
  final shown = ref.read(tieWindowsShownProvider);
  final tie = ties
      .where((t) => t.standings.pendingTie == PendingTie.decide)
      .where((t) => !shown.contains(t.group.id))
      .firstOrNull;
  if (tie == null) return;
  shown.add(tie.group.id);
  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!context.mounted) return;
    unawaited(
      decideTie(
        context,
        group: (eventId: board.eventId!, groupId: tie.group.id),
        number: tie.group.number,
        tied: _tied(AppLocalizations.of(context), tie),
      ),
    );
  });
}

Widget matTieAlert(AppLocalizations l10n, MatBoard board, MatTie tie) =>
    TieAlert(
      group: (eventId: board.eventId!, groupId: tie.group.id),
      number: tie.group.number,
      category: tie.group.categoryName,
      pending: tie.standings.pendingTie!,
      tied: _tied(l10n, tie),
    );

List<TiedPlace> _tied(AppLocalizations l10n, MatTie tie) => [
  for (final r in tie.standings.tied)
    tiedPlace(l10n, r.competitorId, r.name, r.teamNumber, r.position),
];
