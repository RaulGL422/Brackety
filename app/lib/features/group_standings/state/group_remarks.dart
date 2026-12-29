import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/data/api_error.dart';
import '../../events/data/my_event.dart';
import '../../events/state/events_providers.dart';
import '../../offline/data/offline_store.dart';
import '../../offline/state/offline_sync.dart';
import '../data/group_remark.dart';
import '../data/group_standings.dart';
import 'group_standings_providers.dart';

final groupRemarksProvider = FutureProvider.autoDispose
    .family<GroupRemarks, GroupRef>(
      (ref, group) =>
          ref.watch(groupStandingsRepositoryProvider).remarks(group),
    );

/// The club (or control) and the mat manager of a mat give warnings and notes; the server checks
/// the mat.
final canRemarkProvider = Provider.autoDispose.family<bool, String>((
  ref,
  eventId,
) {
  final permissions = ref.watch(myPermissionsProvider(eventId));
  return permissions.contains(EventPermission.control) ||
      permissions.contains(EventPermission.ownMat);
});

/// The medal table (Podios, with only Ver beside it): sees who gets each medal, not a group's
/// table nor its warnings (Raul, 2026-12-18).
final seesOnlyPodiumsProvider = Provider.autoDispose.family<bool, String>((
  ref,
  eventId,
) {
  final permissions =
      ref.watch(myEventProvider(eventId)).value?.permissions ?? const {};
  return permissions.contains(EventPermission.podiums) &&
      !permissions.contains(EventPermission.control) &&
      !permissions.contains(EventPermission.ownMat) &&
      !permissions.contains(EventPermission.reviews);
});

final pendingRemarksProvider =
    NotifierProvider<PendingRemarks, List<PendingRemark>>(PendingRemarks.new);

/// Warnings and notes put without network (the medal table's way, `PodiumDeliveries`): they wait
/// on the device, in order, and go when the server answers again.
class PendingRemarks extends Notifier<List<PendingRemark>> {
  static const _name = 'group-remarks';
  var _sending = false;
  Timer? _retry;

  OfflineStore get _store => ref.read(offlineStoreProvider);

  @override
  List<PendingRemark> build() {
    ref.onDispose(() => _retry?.cancel());
    ref.listen(offlineSyncProvider.select((s) => s.connected), (_, connected) {
      if (connected) unawaited(send());
    });
    unawaited(_load());
    return const [];
  }

  Future<void> _load() async {
    final saved = await _store.read(_name);
    if (saved is! List || !ref.mounted) return;
    final known = {for (final r in state) r.id};
    state = [
      for (final r in saved)
        if (!known.contains((r as Map)['id']))
          PendingRemark.fromJson(r.cast<String, dynamic>()),
      ...state,
    ];
    unawaited(send());
  }

  /// False when the server refused it (no permission, the medals handed out): it is dropped.
  Future<bool> add(PendingRemark remark) async {
    state = [...state, remark];
    await _save();
    return send(only: remark.id);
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
      while (true) {
        final remark = state.where((r) => !blocked.contains(r.id)).firstOrNull;
        if (remark == null) break;
        try {
          await ref.read(groupStandingsRepositoryProvider).addRemark(remark);
        } on DioException catch (e) {
          final error = ApiError.from(e);
          if (error.isEventBlocked && remark.id != only) {
            blocked.add(remark.id);
            continue;
          }
          if (error.noResponse) {
            if (ref.mounted) {
              ref.read(offlineSyncProvider.notifier).reportNoResponse();
            }
            return true;
          }
          if (remark.id == only) accepted = false;
        }
        if (!ref.mounted) return accepted;
        final group = (eventId: remark.eventId, groupId: remark.groupId);
        ref
          ..invalidate(groupRemarksProvider(group))
          ..invalidate(groupStandingsProvider(group))
          ..invalidate(groupResultsProvider(remark.eventId));
        state = [
          for (final r in state)
            if (r.id != remark.id) r,
        ];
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

  Future<void> _save() async {
    try {
      await _store.write(_name, [for (final r in state) r.toJson()]);
    } on OfflineStoreException {
      // Kept in memory: it still goes while the app stays open.
    }
  }
}
