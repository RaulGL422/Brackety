import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/polling.dart';
import '../../events/state/club_providers.dart';
import '../data/grouping_models.dart';
import '../data/grouping_repository.dart';
import 'helper_queue.dart';

// All live: another helper's group, or one the superadmin dissolves, shows at once. A helper who
// sees old lists picks people who are already taken.

final categoriesProvider = FutureProvider.autoDispose
    .family<List<CategorySummary>, String>(
      (ref, eventId) => liveReload(
        ref,
        eventTopics(eventId),
        () => ref.watch(groupingRepositoryProvider).categories(eventId),
      ),
    );

/// The groups made that wait to be sent to a mat, in number order.
final waitingGroupsProvider = FutureProvider.autoDispose
    .family<List<WaitingGroup>, String>(
      (ref, eventId) => liveReload(
        ref,
        eventTopics(eventId),
        () => ref.watch(groupingRepositoryProvider).waitingGroups(eventId),
      ),
    );

typedef CategoryKey = ({String eventId, String categoryId});

// Those in a team or group made without network show as taken until it is sent.
final categoryParticipantsProvider = FutureProvider.autoDispose
    .family<List<CategoryParticipant>, CategoryKey>((ref, key) async {
      final queued = ref.watch(helperQueueProvider.select((q) => q.people));
      final all = await liveReload(
        ref,
        eventTopics(key.eventId),
        () => ref
            .watch(groupingRepositoryProvider)
            .participants(key.eventId, key.categoryId),
      );
      return [for (final p in all) queued.contains(p.id) ? p.asQueued() : p];
    });

final categoryTeamsProvider = FutureProvider.autoDispose
    .family<List<Team>, CategoryKey>((ref, key) async {
      final queued = ref.watch(helperQueueProvider.select((q) => q.teams));
      final all = await liveReload(
        ref,
        eventTopics(key.eventId),
        () => ref
            .watch(groupingRepositoryProvider)
            .teams(key.eventId, key.categoryId),
      );
      return [for (final t in all) queued.contains(t.id) ? t.asQueued() : t];
    });

enum ParticipantSort { name, height, weight, age }

/// By name as the server sends them, or by a measure (then by name) with unknown ones always last,
/// whichever the direction: a missing height never hides among the shortest.
List<CategoryParticipant> sortParticipants(
  List<CategoryParticipant> participants,
  ParticipantSort sort, {
  bool descending = false,
}) {
  if (sort == ParticipantSort.name) {
    return descending ? participants.reversed.toList() : participants;
  }
  num? value(CategoryParticipant p) => switch (sort) {
    ParticipantSort.height => p.heightCm,
    ParticipantSort.weight => p.weightKg,
    ParticipantSort.age => p.age,
    ParticipantSort.name => null,
  };
  return [...participants]..sort((a, b) {
    final (x, y) = (value(a), value(b));
    if (x == y) return a.fullName.compareTo(b.fullName);
    if (x == null) return 1;
    if (y == null) return -1;
    return descending ? y.compareTo(x) : x.compareTo(y);
  });
}
