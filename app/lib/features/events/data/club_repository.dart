import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../auth/state/session_controller.dart';
import 'entrant_state.dart';
import 'event_category.dart';
import 'event_settings.dart';
import 'event_test.dart';
import 'export_audit_entry.dart';
import 'mat_overview.dart';
import 'measure_rules.dart';
import 'participant.dart';
import 'participant_record.dart';
import 'podium_rules.dart';
import 'results_import.dart';
import 'sex.dart';
import 'standing_row.dart';

final clubRepositoryProvider = Provider<ClubRepository>(
  (ref) => ClubRepository(ref.watch(apiProvider)),
);

/// What the club downloads as is: the whole event as a .zip (every CSV, a LEEME.txt and the package that loads
/// the sports hall server or brings its results back). Tables go through the custom export (`openExport`).
enum EventExport {
  full('export/full', 'evento.zip', 'application/zip');

  const EventExport(this.path, this.fallbackName, this.mimeType);

  final String path;

  /// Only if the server's Content-Disposition does not reach the app.
  final String fallbackName;
  final String mimeType;
}

class ClubRepository {
  ClubRepository(this._dio);

  final Dio _dio;

  static final _day = DateFormat('yyyy-MM-dd');

  /// Who downloaded personal data in the event, newest first.
  Future<List<ExportAuditEntry>> exportAudit(String eventId) async {
    final response = await _dio.get<List<dynamic>>(
      '/api/v1/events/$eventId/exports/audit',
    );
    return [
      for (final a in response.data!)
        ExportAuditEntry.fromJson(a as Map<String, dynamic>),
    ];
  }

  Future<EventSettings> settings(String eventId) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/v1/events/$eventId/settings',
    );
    return EventSettings.fromJson(response.data!);
  }

  /// Changes only the event's advanced options, the rest of [current] sent as it is.
  Future<EventSettings> saveOptions(
    String eventId,
    EventSettings current, {
    PodiumRules? podium,
    bool? severalSports,
  }) => saveSettings(
    eventId,
    name: current.name,
    date: current.date,
    managersByMat: current.managersByMat,
    matchLength: current.matchLength,
    pointsLimit: current.pointsLimit,
    attendancePoints: current.attendancePoints,
    teamMatchLength: current.teamMatchLength,
    teamPointsLimit: current.teamPointsLimit,
    minRest: current.minRest,
    superiorityGap: current.superiorityGap,
    place: current.place,
    podium: podium,
    severalSports: severalSports,
  );

  Future<EventSettings> saveSettings(
    String eventId, {
    required String name,
    required DateTime date,
    required List<String?> managersByMat,
    required Duration matchLength,
    required int pointsLimit,
    required int attendancePoints,
    required Duration teamMatchLength,
    required int teamPointsLimit,
    required Duration minRest,
    required int superiorityGap,
    required String? place,
    PodiumRules? podium,
    bool? severalSports,
  }) async {
    final response = await _dio.put<Map<String, dynamic>>(
      '/api/v1/events/$eventId/settings',
      data: {
        'name': name,
        'date': _day.format(date),
        'managersByMat': managersByMat,
        'matchSeconds': matchLength.inSeconds,
        'pointsLimit': pointsLimit,
        'attendancePoints': attendancePoints,
        'teamMatchSeconds': teamMatchLength.inSeconds,
        'teamPointsLimit': teamPointsLimit,
        'minRestSeconds': minRest.inSeconds,
        'superiorityGap': superiorityGap,
        'place': place,
        // Null keeps what the event has.
        'podium': ?podium?.sendable.toJson(),
        'severalSports': ?severalSports,
      },
    );
    return EventSettings.fromJson(response.data!);
  }

  /// The person behind a staff account in this event; blank removes it.
  Future<void> saveStaffName(String eventId, String accountId, String name) =>
      _dio.put<void>(
        '/api/v1/events/$eventId/staff/$accountId/name',
        data: {'name': name},
      );

  /// The event's whole category list: those left out are removed.
  Future<List<EventCategory>> saveCategories(
    String eventId,
    List<EventCategory> categories,
  ) async {
    final response = await _dio.put<List<dynamic>>(
      '/api/v1/events/$eventId/categories',
      data: {
        'categories': [for (final c in categories) c.toJson()],
      },
    );
    return [
      for (final c in response.data!)
        EventCategory.fromJson(c as Map<String, dynamic>),
    ];
  }

  /// The event's tests, all of them: one left out is removed (409 if a category fights it).
  /// [wildcards]: null keeps whether helpers may fill groups with them.
  Future<List<EventTest>> saveTests(
    String eventId,
    List<EventTest> tests, {
    bool? wildcards,
  }) async {
    final response = await _dio.put<List<dynamic>>(
      '/api/v1/events/$eventId/tests',
      data: {
        'tests': [for (final t in tests) t.toJson()],
        'wildcards': ?wildcards,
      },
    );
    return [
      for (final t in response.data!)
        EventTest.fromJson(t as Map<String, dynamic>),
    ];
  }

  /// The whole list: clubs left out are removed (409 if one still has participants).
  Future<List<Organization>> saveOrganizations(
    String eventId,
    List<Organization> organizations,
  ) async {
    final response = await _dio.put<List<dynamic>>(
      '/api/v1/events/$eventId/organizations',
      data: {
        'organizations': [for (final o in organizations) o.toJson()],
      },
    );
    return [
      for (final o in response.data!)
        Organization.fromJson(o as Map<String, dynamic>),
    ];
  }

  /// The group number of each participant already in one, by participant id.
  Future<Map<String, int>> groupNumbers(String eventId) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/v1/events/$eventId/participants/groups',
    );
    return response.data!.cast<String, int>();
  }

  Future<List<Participant>> participants(String eventId) async {
    final response = await _dio.get<List<dynamic>>(
      '/api/v1/events/$eventId/participants',
    );
    return [
      for (final json in response.data!)
        Participant.fromJson(json as Map<String, dynamic>),
    ];
  }

  /// Creates the participant, or updates it when [participantId] is given.
  Future<void> saveParticipant(
    String eventId, {
    String? participantId,
    required String firstName,
    required String lastName,
    required DateTime birthDate,
    required Sex sex,
    required int? heightCm,
    required double? weightKg,
    required bool guardianConsent,
    String? categoryId,
    String? organizationId,
  }) async {
    final data = {
      'firstName': firstName,
      'lastName': lastName,
      'birthDate': _day.format(birthDate),
      'sex': sex.toJson(),
      'heightCm': heightCm,
      'weightKg': weightKg,
      'guardianConsent': guardianConsent,
      'categoryId': categoryId,
      'organizationId': organizationId,
    };
    final path = '/api/v1/events/$eventId/participants';
    if (participantId == null) {
      await _dio.post<void>(path, data: data);
    } else {
      await _dio.put<void>('$path/$participantId', data: data);
    }
  }

  /// Null follows the sport.
  Future<void> saveMeasures(
    String eventId, {
    required MeasureRequirement? weight,
    required MeasureRequirement? height,
  }) => _dio.put<void>(
    '/api/v1/events/$eventId/measures',
    data: {'weight': weight?.toJson(), 'height': height?.toJson()},
  );

  /// Null follows the sport.
  Future<void> saveWarningReasons(String eventId, List<String>? reasons) =>
      _dio.put<void>(
        '/api/v1/events/$eventId/warning-reasons',
        data: {'reasons': reasons},
      );

  Future<void> markPaid(String eventId, String participantId, bool paid) =>
      _dio.put<void>(
        '/api/v1/events/$eventId/participants/$participantId/paid',
        data: {'paid': paid},
      );

  Future<void> deleteParticipant(String eventId, String participantId) =>
      _dio.delete<void>('/api/v1/events/$eventId/participants/$participantId');

  Future<ParticipantRecord> record(String eventId, String participantId) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/v1/events/$eventId/participants/$participantId/record',
    );
    return ParticipantRecord.fromJson(response.data!);
  }

  /// By participant; only the grouped ones.
  Future<Map<String, EntrantState>> entrantStates(String eventId) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/v1/events/$eventId/participants/states',
    );
    return {
      for (final MapEntry(:key, :value) in response.data!.entries)
        key: entrantStateFromJson(value as Map<String, dynamic>),
    };
  }

  Future<List<StandingRow>> standings(String eventId) async {
    final response = await _dio.get<List<dynamic>>(
      '/api/v1/events/$eventId/standings',
    );
    return [
      for (final json in response.data!)
        StandingRow.fromJson(json as Map<String, dynamic>),
    ];
  }

  Future<List<MatOverview>> mats(String eventId) async {
    final response = await _dio.get<List<dynamic>>(
      '/api/v1/events/$eventId/mats',
    );
    return [
      for (final json in response.data!)
        MatOverview.fromJson(json as Map<String, dynamic>),
    ];
  }

  /// The hall's results (its full export) into this event. [dryRun] only counts what would come in.
  Future<ResultsImport> importResults(
    String eventId,
    List<int> file, {
    required bool dryRun,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/v1/events/$eventId/import/results',
      queryParameters: {'dryRun': dryRun},
      data: Stream.value(file),
      options: Options(
        contentType: 'application/octet-stream',
        headers: {Headers.contentLengthHeader: file.length},
      ),
    );
    return ResultsImport.fromJson(response.data!);
  }

  /// The file as the server sends it (CSVs: UTF-8 with BOM, `;`-separated), with the name it gives.
  Future<({String name, List<int> bytes})> export(
    String eventId,
    EventExport export,
  ) async {
    final response = await _dio.get<List<int>>(
      '/api/v1/events/$eventId/${export.path}',
      options: Options(responseType: ResponseType.bytes),
    );
    final disposition = response.headers.value('content-disposition') ?? '';
    final name = RegExp(r'filename="([^"]+)"')
        .firstMatch(disposition)
        ?.group(1);
    return (name: name ?? export.fallbackName, bytes: response.data!);
  }
}
