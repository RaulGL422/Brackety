import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/state/admin_session.dart';

/// A club account an event can be given to.
class ClubAccount {
  const ClubAccount({required this.id, required this.email, this.organization});

  final String id;
  final String email;
  final String? organization;
}

/// What a package brings to the new event and what it leaves out (the server's dry run).
class ImportSummary {
  const ImportSummary({
    required this.name,
    required this.categories,
    required this.tests,
    required this.testRulebooks,
    required this.mats,
    required this.rulebook,
    required this.participants,
    required this.staff,
    required this.organizations,
    required this.results,
    this.eventId,
  });

  factory ImportSummary.fromJson(Map<String, dynamic> json) => ImportSummary(
    eventId: json['eventId'] as String?,
    name: json['name'] as String,
    categories: [for (final c in json['categories'] as List) c as String],
    tests: json['tests'] as int,
    testRulebooks: json['testRulebooks'] as int,
    mats: json['mats'] as int,
    rulebook: json['rulebook'] as bool,
    participants: json['participants'] as int,
    staff: json['staff'] as int,
    organizations: json['organizations'] as int,
    results: json['results'] as bool,
  );

  /// Null until the event is created.
  final String? eventId;
  final String name;
  final List<String> categories;
  final int tests;
  final int testRulebooks;
  final int mats;

  /// The event's own rulebook; the tests' are counted in [testRulebooks].
  final bool rulebook;
  final int participants;
  final int staff;
  final int organizations;
  final bool results;
}

class ImportEventApi {
  ImportEventApi(this._dio);

  final Dio _dio;

  /// Active accounts with a club profile matching [query]; only those can receive an event.
  // shortcut: filters the first 50 matches of the users search; add a profile filter on the server if clubs grow.
  Future<List<ClubAccount>> clubs(String query) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/v1/admin/users',
      queryParameters: {'q': query, 'page': 0, 'size': 50},
    );
    return [
      for (final u
          in (response.data!['items'] as List).cast<Map<String, dynamic>>())
        if ((u['profiles'] as List).contains('CLUB') &&
            u['status'] != 'DELETED' &&
            u['suspended'] != true)
          ClubAccount(
            id: u['id'] as String,
            email: u['email'] as String,
            organization: u['organization'] as String?,
          ),
    ];
  }

  /// Nothing is created: what the file would bring.
  Future<ImportSummary> preview(List<int> file) =>
      _send(file, {'dryRun': true});

  Future<ImportSummary> create(
    List<int> file, {
    required String accountId,
    required String name,
    required DateTime date,
  }) => _send(file, {
    'accountId': accountId,
    'name': name,
    'date': date.toIso8601String().substring(0, 10),
  });

  Future<ImportSummary> _send(
    List<int> file,
    Map<String, Object> params,
  ) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/v1/admin/events/import',
      queryParameters: params,
      data: Stream.value(file),
      options: Options(
        contentType: 'application/octet-stream',
        headers: {Headers.contentLengthHeader: file.length},
      ),
    );
    return ImportSummary.fromJson(response.data!);
  }
}

final importEventApiProvider = Provider<ImportEventApi>(
  (ref) => ImportEventApi(ref.watch(adminDioProvider)),
);
