import 'dart:async';

import 'package:brackety/app.dart';
import 'package:brackety/core/router.dart';
import 'package:brackety/features/events/data/mat_overview.dart';
import 'package:brackety/features/events/state/club_providers.dart';
import 'package:brackety/features/grouping/data/grouping_models.dart';
import 'package:brackety/features/grouping/data/grouping_repository.dart';
import 'package:brackety/features/grouping/state/group_draft.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Mat 1 with a mat manager, mat 2 without one.
final fakeMatsOverride = matsOverviewProvider.overrideWith(
  (ref, _) async => [
    MatOverview(
      id: 'm1',
      number: 1,
      matManager: 'arbitro1',
      groups: 0,
      pendingMatches: 0,
      matchInProgress: false,
      remaining: Duration.zero,
      estimatedEnd: DateTime(2027, 3, 10, 9),
    ),
    MatOverview(
      id: 'm2',
      number: 2,
      groups: 0,
      pendingMatches: 0,
      matchInProgress: false,
      remaining: Duration.zero,
      estimatedEnd: DateTime(2027, 3, 10, 9),
    ),
    MatOverview(
      id: 'm3',
      number: 3,
      groups: 0,
      pendingMatches: 0,
      matchInProgress: false,
      remaining: Duration.zero,
      estimatedEnd: DateTime(2027, 3, 10, 9),
      disabledAt: DateTime(2027, 3, 10, 8),
    ),
  ],
);

class FakeGroupingRepository implements GroupingRepository {
  FakeGroupingRepository(
    this.list, {
    this.teamList = const [],
    this.summaries = const [],
  });

  final List<CategoryParticipant> list;

  /// The event's categories, with their group sizes.
  final List<CategorySummary> summaries;
  final List<Team> teamList;
  final created = <DraftGroup>[];

  /// The groups to send; sending or undoing one takes it away.
  final waiting = <WaitingGroup>[];
  final sent = <(List<String> ids, String? matId)>[];

  /// When set, sending is refused with this 409 code.
  String? sendRefusal;
  final createdTeams = <List<String>>[];
  final createdTeamGhosts = <List<String>>[];
  final deletedTeams = <String>[];
  final undoneGroups = <String>[];

  /// When set, undoing a group is refused with it (409: a match has started).
  int? undoRefusal;

  @override
  Future<List<CategoryParticipant>> participants(
    String eventId,
    String categoryId,
  ) async => list;

  @override
  Future<List<CategorySummary>> categories(String eventId) async => summaries;

  final measured = <(String, int?, double?)>[];

  @override
  Future<void> measure(
    String eventId,
    String participantId, {
    required int? heightCm,
    required double? weightKg,
  }) async => measured.add((participantId, heightCm, weightKg));

  @override
  Future<CreatedGroups> create(
    String eventId,
    String categoryId,
    DraftGroup group,
  ) async {
    created.add(group);
    // Like the server: it waits, with no mat, until it is sent.
    return const CreatedGroups(
      matNumber: null,
      groupNumbers: [1],
      groupIds: ['g1'],
    );
  }

  @override
  Future<List<WaitingGroup>> waitingGroups(String eventId) async => [
    ...waiting,
  ];

  @override
  Future<List<SentGroup>> sendGroups(
    String eventId,
    List<String> groupIds, {
    String? matId,
  }) async {
    if (sendRefusal case final code?) {
      throw DioException(
        requestOptions: RequestOptions(),
        response: Response(
          requestOptions: RequestOptions(),
          statusCode: 409,
          data: {'code': code},
        ),
      );
    }
    sent.add((groupIds, matId));
    final gone = [
      for (final g in waiting)
        if (groupIds.contains(g.id)) g,
    ];
    waiting.removeWhere(gone.contains);
    return [
      for (final g in gone)
        (
          number: g.number,
          matNumber: g.sharesMats ? null : int.parse((matId ?? 'm1')[1]),
        ),
    ];
  }

  @override
  Future<List<Team>> teams(String eventId, String categoryId) async => teamList;

  @override
  Future<Team> createTeam(
    String eventId,
    String categoryId,
    List<String> participantIds, {
    List<String> ghostIds = const [],
  }) async {
    createdTeams.add(participantIds);
    createdTeamGhosts.add(ghostIds);
    return Team(id: 'new', number: teamList.length + 1, members: const []);
  }

  @override
  Future<void> undoGroup(String eventId, String groupId) async {
    if (undoRefusal case final status?) {
      throw DioException(
        requestOptions: RequestOptions(),
        response: Response(
          requestOptions: RequestOptions(),
          statusCode: status,
        ),
      );
    }
    undoneGroups.add(groupId);
    waiting.removeWhere((g) => g.id == groupId);
  }

  @override
  Future<void> deleteTeam(String eventId, String teamId) async =>
      deletedTeams.add(teamId);
}

/// Opens [location] over the current screen, as a tap would. Not awaited: a push only completes when the screen is
/// popped.
void pushRoute(WidgetTester tester, String location, {Object? extra}) {
  unawaited(
    ProviderScope.containerOf(tester.element(find.byType(BracketyApp)))
        .read(routerProvider)
        .push<void>(location, extra: extra),
  );
}
