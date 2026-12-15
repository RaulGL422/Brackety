import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../group_standings/data/group_standings.dart';
import '../../group_standings/state/group_standings_providers.dart';
import '../../match/data/mat_board.dart';
import '../../offline/state/board_providers.dart';

typedef MatTie = ({BoardGroup group, GroupStandings standings});

/// The mat's finished groups whose tie for a medal waits for the mat manager: an order to choose or
/// a tiebreak match to add. One already on the mat waits for nothing.
final matTiesProvider = Provider.autoDispose.family<List<MatTie>, String>((
  ref,
  matId,
) {
  final board = ref.watch(localBoardProvider(matId)).value;
  final eventId = board?.eventId;
  if (board == null || eventId == null) return const [];
  return [
    for (final g in board.groups)
      if (groupOver(board, g.id))
        if (ref
                .watch(
                  groupStandingsProvider((eventId: eventId, groupId: g.id)),
                )
                .value
            case final s?
            when s.pendingTie == PendingTie.decide ||
                s.pendingTie == PendingTie.match)
          (group: g, standings: s),
  ];
});

/// Every match of the group on this mat is over.
bool groupOver(MatBoard board, String groupId) {
  final matches = board.matches.where((m) => m.groupId == groupId);
  return matches.isNotEmpty &&
      matches.every((m) => m.status == MatchStatus.finished);
}

/// Finished matches of the group: when it changes, its standings are loaded again.
int finishedOf(MatBoard board, String groupId) => board.matches
    .where((m) => m.groupId == groupId && m.status == MatchStatus.finished)
    .length;

/// Groups whose tie already opened its window on this device, so it opens once a session.
final tieWindowsShownProvider = Provider<Set<String>>((ref) => {});
