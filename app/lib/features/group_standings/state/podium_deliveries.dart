import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/data/api_error.dart';
import '../../offline/data/offline_store.dart';
import '../../offline/state/offline_sync.dart';
import '../data/group_standings.dart';
import 'group_standings_providers.dart';

/// «Premios entregados» marked or undone but not on the server yet: `eventId/groupId` → delivered.
/// Only the last mark of each group counts, so sending it again changes nothing.
final podiumDeliveriesProvider =
    NotifierProvider<PodiumDeliveries, Map<String, bool>>(PodiumDeliveries.new);

/// This event's marks waiting on the device: groupId → delivered.
Map<String, bool> marksOf(Map<String, bool> all, String eventId) => {
  for (final MapEntry(:key, :value) in all.entries)
    if (key.startsWith('$eventId/')) key.substring(eventId.length + 1): value,
};

/// The medal table keeps marking without network (Raul, 2026-12-10): the marks wait on the device
/// and go when the background check finds the server again.
class PodiumDeliveries extends DeliveryQueue {
  @override
  String get storeName => 'podium-deliveries';

  @override
  Future<void> sendOne(String eventId, String id, bool delivered) => ref
      .read(groupStandingsRepositoryProvider)
      .deliver(eventId, id, delivered);

  @override
  FutureProvider<Object?> listOf(String eventId) => podiumsProvider(eventId);
}

/// Marks of «entregado» made on the device, `eventId/id` → delivered, sent one by one; without
/// network they wait and go when the server answers again.
abstract class DeliveryQueue extends Notifier<Map<String, bool>> {
  var _sending = false;
  Timer? _retry;

  /// Where the marks wait on the device.
  String get storeName;

  Future<void> sendOne(String eventId, String id, bool delivered);

  /// The list the marks show on, reloaded once one is sent.
  FutureProvider<Object?> listOf(String eventId);

  OfflineStore get _store => ref.read(offlineStoreProvider);

  @override
  Map<String, bool> build() {
    ref.onDispose(() => _retry?.cancel());
    ref.listen(offlineSyncProvider.select((s) => s.connected), (_, connected) {
      if (connected) unawaited(send());
    });
    unawaited(_load());
    return const {};
  }

  Future<void> _load() async {
    final saved = await _store.read(storeName);
    if (saved is! Map || !ref.mounted) return;
    state = {...saved.cast<String, bool>(), ...state};
    unawaited(send());
  }

  /// False when the server refused it (a tie reopened, no permission): the mark is dropped.
  Future<bool> mark(String eventId, String id, bool delivered) async {
    state = {...state, '$eventId/$id': delivered};
    await _save();
    return send(only: '$eventId/$id');
  }

  /// Sends what waits; [only] says whether that one was refused. Those of a blocked event are
  /// passed over and wait, but [only]: whoever has just made it is told.
  Future<bool> send({String? only}) async {
    if (_sending) return true;
    _sending = true;
    _retry?.cancel();
    var accepted = true;
    final blocked = <String>{};
    try {
      // Each turn sends one and removes it, so marks made while sending go too.
      while (true) {
        final next = state.entries
            .where((e) => !blocked.contains(e.key))
            .firstOrNull;
        if (next == null) break;
        final MapEntry(:key, :value) = next;
        final slash = key.indexOf('/');
        final eventId = key.substring(0, slash);
        try {
          await sendOne(eventId, key.substring(slash + 1), value);
        } on DioException catch (e) {
          final error = ApiError.from(e);
          if (error.isEventBlocked && key != only) {
            blocked.add(key);
            continue;
          }
          if (error.noResponse) {
            if (ref.mounted) {
              ref.read(offlineSyncProvider.notifier).reportNoResponse();
            }
            return true;
          }
          if (key == only) accepted = false;
        }
        if (!ref.mounted) return accepted;
        // The mark stays until the new list arrives: dropped first, the old one shows for a moment.
        await _reload(eventId);
        if (!ref.mounted) return accepted;
        // A newer mark of the same group made meanwhile still has to go.
        if (state[key] == value) state = {...state}..remove(key);
        await _save();
      }
      return accepted;
    } finally {
      _sending = false;
      if (blocked.isNotEmpty && ref.mounted) {
        _retry = Timer(blockedRetry, send);
      }
    }
  }

  Future<void> _reload(String eventId) async {
    ref.invalidate(listOf(eventId));
    final podiums = ref.listen(listOf(eventId).future, (_, _) {});
    try {
      await podiums.read().timeout(const Duration(seconds: 10));
    } on Object {
      // Without the list in time the server already has the mark; the next reload shows it.
    } finally {
      podiums.close();
    }
  }

  Future<void> _save() async {
    try {
      await _store.write(storeName, state);
    } on OfflineStoreException {
      // Kept in memory: it still goes while the app stays open.
    }
  }
}
