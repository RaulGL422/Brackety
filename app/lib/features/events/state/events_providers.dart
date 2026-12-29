import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/polling.dart';
import '../../auth/state/session_controller.dart';
import '../data/my_event.dart';
import 'club_providers.dart';

/// Live while an event is still to be held or is blocked: another mat given, or the superadmin's
/// block, show without a reload. Not every event: a connection follows 100 topics at most.
final myEventsProvider = FutureProvider.autoDispose<List<MyEvent>>((ref) {
  final topics = ref.watch(_eventTopicsProvider);
  return topics.isEmpty
      ? _loadMyEvents(ref)
      : liveReload(ref, topics, () => _loadMyEvents(ref));
});

Future<List<MyEvent>> _loadMyEvents(Ref ref) async {
  final response = await ref
      .read(apiProvider)
      .get<List<dynamic>>('/api/v1/events');
  final events = [
    for (final json in response.data!)
      MyEvent.fromJson(json as Map<String, dynamic>),
  ];
  ref.read(_eventTopicsProvider.notifier).follow({
    for (final e in events)
      if (e.blocked || e.phaseState != PhaseState.finished)
        ...configTopics(e.id),
  });
  return events;
}

final _eventTopicsProvider = NotifierProvider<_EventTopics, Set<String>>(
  _EventTopics.new,
);

class _EventTopics extends Notifier<Set<String>> {
  @override
  Set<String> build() => const {};

  // Only a real change: a new set every load would rebuild myEventsProvider forever.
  void follow(Set<String> topics) {
    if (!setEquals(state, topics)) state = topics;
  }
}

final myEventProvider = FutureProvider.autoDispose.family<MyEvent, String>((
  ref,
  eventId,
) async {
  final events = await ref.watch(myEventsProvider.future);
  return events.firstWhere((e) => e.id == eventId);
});

/// A competition is a single event: no phases, no league, no attendance points. False while it loads.
final isCompetitionProvider = Provider.autoDispose.family<bool, String>(
  (ref, eventId) =>
      ref.watch(myEventProvider(eventId)).value?.isCompetition ?? false,
);

/// The superadmin blocked it: it is only looked at. False while it loads.
final eventBlockedProvider = Provider.autoDispose.family<bool, String>(
  (ref, eventId) => ref.watch(myEventProvider(eventId)).value?.blocked ?? false,
);

/// What the signed-in account may do in an event now; nothing while it loads, if it has no role or
/// if it is blocked.
final myPermissionsProvider = Provider.autoDispose
    .family<Set<EventPermission>, String>((ref, eventId) {
      final event = ref.watch(myEventProvider(eventId)).value;
      return event == null || event.blocked ? const {} : event.permissions;
    });

/// The events grouped by league, the league with the latest phase first; phases in order.
List<List<MyEvent>> byLeague(List<MyEvent> events) {
  final leagues = <String, List<MyEvent>>{};
  for (final e in events) {
    (leagues[e.leagueId] ??= []).add(e);
  }
  return [
    for (final phases in leagues.values)
      phases..sort((a, b) => a.phaseNumber.compareTo(b.phaseNumber)),
  ];
}

/// The phases of [eventId]'s league that the account runs as club, in order.
final clubPhasesProvider = FutureProvider.autoDispose
    .family<List<MyEvent>, String>((ref, eventId) async {
      final events = await ref.watch(myEventsProvider.future);
      final leagueId = events
          .where((e) => e.id == eventId)
          .firstOrNull
          ?.leagueId;
      return [
        for (final e in events)
          if (e.leagueId == leagueId && e.roles.contains(EventRole.club)) e,
      ]..sort((a, b) => a.phaseNumber.compareTo(b.phaseNumber));
    });
