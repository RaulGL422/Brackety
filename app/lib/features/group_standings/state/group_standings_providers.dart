import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/polling.dart';
import '../../events/state/club_providers.dart';
import '../data/group_result.dart';
import '../data/group_standings.dart';
import '../data/podium.dart';

final groupStandingsProvider = FutureProvider.autoDispose
    .family<GroupStandings, GroupRef>(
      // A tie decided on another device; the mat's own results reload it from the board.
      (ref, group) => liveReload(
        ref,
        configTopics(group.eventId),
        () => ref.watch(groupStandingsRepositoryProvider).load(group),
      ),
    );

/// Live: a group appears as soon as its last match ends, and a tie once the mat manager decides.
final podiumsProvider = FutureProvider.autoDispose.family<List<Podium>, String>(
  (ref, eventId) => liveReload(
    ref,
    eventTopics(eventId),
    () => ref.watch(groupStandingsRepositoryProvider).podiums(eventId),
  ),
);

/// Live, as the podiums: every group of the event for the club's «Resultados».
final groupResultsProvider = FutureProvider.autoDispose
    .family<List<GroupResult>, String>(
      (ref, eventId) => liveReload(
        ref,
        eventTopics(eventId),
        () => ref.watch(groupStandingsRepositoryProvider).results(eventId),
      ),
    );
