import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/polling.dart';
import '../../auth/state/session_controller.dart';
import '../../events/data/my_event.dart';
import '../../events/state/club_providers.dart';
import '../../events/state/events_providers.dart';

export '../../events/data/my_event.dart' show PhaseState;

/// A phase is started, played and finished (F1-7); finished, nobody changes it until the club reopens it.
class Phase {
  const Phase({
    required this.state,
    this.pendingMatches = 0,
    this.waitingGroups = 0,
    this.privacyContact = true,
    this.blocked = false,
    this.startedAt,
    this.finishedAt,
  });

  factory Phase.fromJson(Map<String, dynamic> json) => Phase(
    state: PhaseState.fromWire(json['state']),
    pendingMatches: json['pendingMatches'] as int? ?? 0,
    waitingGroups: json['waitingGroups'] as int? ?? 0,
    privacyContact: json['privacyContact'] as bool? ?? true,
    blocked: json['blocked'] as bool? ?? false,
    startedAt: _time(json['startedAt']),
    finishedAt: _time(json['finishedAt']),
  );

  static DateTime? _time(Object? json) =>
      json is String ? DateTime.parse(json).toLocal() : null;

  final PhaseState state;

  /// What finishing now leaves unplayed.
  final int pendingMatches;

  /// Groups made and never sent to a mat.
  final int waitingGroups;

  /// Without one on the server the phase cannot start (the legal gate).
  final bool privacyContact;

  /// The superadmin blocked the event.
  final bool blocked;

  final DateTime? startedAt;
  final DateTime? finishedAt;
}

final phaseRepositoryProvider = Provider<PhaseRepository>(
  (ref) => PhaseRepository(ref.watch(apiProvider)),
);

final phaseProvider = FutureProvider.autoDispose.family<Phase, String>(
  (ref, eventId) => liveReload(ref, configTopics(eventId), () async {
    final phase = await ref.watch(phaseRepositoryProvider).phase(eventId);
    if (ref.mounted) _followBlock(ref, eventId, phase);
    return phase;
  }),
);

// The phase is live and «Mis eventos» is not for everyone: blocked or unblocked with a screen open,
// what the account may do changes at once.
void _followBlock(Ref ref, String eventId, Phase phase) {
  final known = ref
      .read(myEventsProvider)
      .value
      ?.where((e) => e.id == eventId)
      .firstOrNull;
  if (known != null && known.blocked != phase.blocked) {
    ref.invalidate(myEventsProvider);
  }
}

class PhaseRepository {
  PhaseRepository(this._dio);

  final Dio _dio;

  Future<Phase> phase(String eventId) => _get('/api/v1/events/$eventId/phase');

  Future<Phase> start(String eventId) => _post(eventId, 'start');

  Future<Phase> finish(String eventId) => _post(eventId, 'finish');

  Future<Phase> reopen(String eventId, String reason) =>
      _post(eventId, 'reopen', {'reason': reason});

  Future<Phase> _get(String path) async {
    final response = await _dio.get<Map<String, dynamic>>(path);
    return Phase.fromJson(response.data!);
  }

  Future<Phase> _post(String eventId, String action, [Object? body]) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/v1/events/$eventId/phase/$action',
      data: body,
    );
    return Phase.fromJson(response.data!);
  }
}
