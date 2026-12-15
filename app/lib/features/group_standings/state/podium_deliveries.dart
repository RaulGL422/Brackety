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
class PodiumDeliveries extends Notifier<Map<String, bool>> {
  static const _name = 'podium-deliveries';
  var _sending = false;

  OfflineStore get _store => ref.read(offlineStoreProvider);

  @override
  Map<String, bool> build() {
    ref.listen(offlineSyncProvider.select((s) => s.connected), (_, connected) {
      if (connected) unawaited(send());
    });
    unawaited(_load());
    return const {};
  }

  Future<void> _load() async {
    final saved = await _store.read(_name);
    if (saved is! Map || !ref.mounted) return;
    state = {...saved.cast<String, bool>(), ...state};
    unawaited(send());
  }

  /// False when the server refused it (a tie reopened, no permission): the mark is dropped.
  Future<bool> mark(String eventId, String groupId, bool delivered) async {
    state = {...state, '$eventId/$groupId': delivered};
    await _save();
    return send(only: '$eventId/$groupId');
  }

  /// Sends what waits; [only] says whether that one was refused.
  Future<bool> send({String? only}) async {
    if (_sending) return true;
    _sending = true;
    var accepted = true;
    try {
      // Each turn sends one and removes it, so marks made while sending go too.
      while (state.isNotEmpty) {
        final MapEntry(:key, :value) = state.entries.first;
        final [eventId, groupId] = key.split('/');
        try {
          await ref
              .read(groupStandingsRepositoryProvider)
              .deliver(eventId, groupId, value);
        } on DioException catch (e) {
          if (ApiError.from(e).noResponse) {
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
    }
  }

  Future<void> _reload(String eventId) async {
    ref.invalidate(podiumsProvider(eventId));
    final podiums = ref.listen(podiumsProvider(eventId).future, (_, _) {});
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
      await _store.write(_name, state);
    } on OfflineStoreException {
      // Kept in memory: it still goes while the app stays open.
    }
  }
}
