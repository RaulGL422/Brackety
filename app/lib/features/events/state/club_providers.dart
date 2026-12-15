import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/polling.dart';
import '../data/club_repository.dart';
import '../data/event_settings.dart';
import '../data/export_audit_entry.dart';
import '../data/mat_overview.dart';
import '../data/participant.dart';
import '../data/participant_record.dart';
import '../data/standing_row.dart';

/// Scores and mats change while the club watches: they follow the event on the live socket.
Set<String> eventTopics(String eventId) => {'event:$eventId'};

/// The event's writes but a match's score: for what changes now and then (rulebook, mats,
/// participants), with no request on every point.
Set<String> configTopics(String eventId) => {'config:$eventId'};

/// Who downloaded personal data in the event (Staff settings).
final exportAuditProvider = FutureProvider.autoDispose
    .family<List<ExportAuditEntry>, String>(
      (ref, eventId) => ref.watch(clubRepositoryProvider).exportAudit(eventId),
    );

final eventSettingsProvider = FutureProvider.autoDispose
    .family<EventSettings, String>(
      (ref, eventId) => ref.watch(clubRepositoryProvider).settings(eventId),
    );

final participantsProvider = FutureProvider.autoDispose
    .family<List<Participant>, String>(
      (ref, eventId) => liveReload(
        ref,
        configTopics(eventId),
        () => ref.watch(clubRepositoryProvider).participants(eventId),
      ),
    );

final groupNumbersProvider = FutureProvider.autoDispose
    .family<Map<String, int>, String>(
      (ref, eventId) => liveReload(
        ref,
        configTopics(eventId),
        () => ref.watch(clubRepositoryProvider).groupNumbers(eventId),
      ),
    );

final standingsProvider = FutureProvider.autoDispose
    .family<List<StandingRow>, String>(
      (ref, eventId) => liveReload(
        ref,
        eventTopics(eventId),
        () => ref.watch(clubRepositoryProvider).standings(eventId),
      ),
    );

typedef ParticipantKey = ({String eventId, String participantId});

/// Live: it changes with every point of their matches.
final participantRecordProvider = FutureProvider.autoDispose
    .family<ParticipantRecord, ParticipantKey>(
      (ref, key) => liveReload(
        ref,
        eventTopics(key.eventId),
        () => ref
            .watch(clubRepositoryProvider)
            .record(key.eventId, key.participantId),
      ),
    );

typedef LeaguePersonKey = ({String eventId, String personId});

/// Live like the record: a warning in the current phase shows at once.
final leagueRecordProvider = FutureProvider.autoDispose
    .family<LeagueRecord, LeaguePersonKey>(
      (ref, key) => liveReload(
        ref,
        eventTopics(key.eventId),
        () => ref
            .watch(clubRepositoryProvider)
            .leagueRecord(key.eventId, key.personId),
      ),
    );

final matsOverviewProvider = FutureProvider.autoDispose
    .family<List<MatOverview>, String>(
      (ref, eventId) => liveReload(
        ref,
        eventTopics(eventId),
        () => ref.watch(clubRepositoryProvider).mats(eventId),
      ),
    );
