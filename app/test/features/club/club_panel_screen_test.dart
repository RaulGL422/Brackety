import 'dart:typed_data';

import 'package:brackety/core/download/file_download.dart';
import 'package:brackety/core/settings_style.dart';
import 'package:brackety/core/settings_tile.dart';
import 'package:brackety/features/club/ui/club_panel_screen.dart';
import 'package:brackety/features/club/ui/downloads_section.dart';
import 'package:brackety/features/club/ui/participant_form.dart';
import 'package:brackety/features/events/data/club_repository.dart';
import 'package:brackety/features/events/data/event_category.dart';
import 'package:brackety/features/events/data/event_settings.dart';
import 'package:brackety/features/events/data/event_test.dart';
import 'package:brackety/features/events/data/export_audit_entry.dart';
import 'package:brackety/features/events/data/mat_overview.dart';
import 'package:brackety/features/events/data/my_event.dart';
import 'package:brackety/features/events/data/participant.dart';
import 'package:brackety/features/events/data/participant_record.dart';
import 'package:brackety/features/events/data/podium_rules.dart';
import 'package:brackety/features/events/data/settings_input.dart';
import 'package:brackety/features/events/data/sex.dart';
import 'package:brackety/features/events/data/staff_member.dart';
import 'package:brackety/features/events/data/standing_row.dart';
import 'package:brackety/features/events/state/club_providers.dart';
import 'package:brackety/features/events/state/events_providers.dart';
import 'package:brackety/features/group_standings/data/podium.dart' as medals;
import 'package:brackety/features/group_standings/state/group_standings_providers.dart';
import 'package:brackety/features/group_standings/state/podium_deliveries.dart';
import 'package:brackety/features/grouping/data/grouping_models.dart';
import 'package:brackety/features/grouping/state/grouping_providers.dart';
import 'package:brackety/features/league/data/league_models.dart';
import 'package:brackety/features/league/data/league_repository.dart';
import 'package:brackety/features/league/state/league_providers.dart';
import 'package:brackety/features/match/data/mat_board.dart';
import 'package:brackety/features/match/data/scoring.dart';
import 'package:brackety/features/offline/state/offline_sync.dart';
import 'package:brackety/features/staff/data/staff_repository.dart';
import 'package:brackety/features/staff/data/temporary_access.dart';
import 'package:brackety/l10n/gen/app_localizations.dart';
import 'package:brackety_core/brackety_core.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../support/fakes.dart';
import '../../support/staff_fakes.dart';

/// Saves settings like the server would, or refuses them with [refuseWith].
class FakeClubRepository extends Fake implements ClubRepository {
  FakeClubRepository(this.current);

  EventSettings current;
  final savedStaffNames = <(String, String)>[];

  @override
  Future<void> saveStaffName(
    String eventId,
    String accountId,
    String name,
  ) async => savedStaffNames.add((accountId, name));
  int? refuseWith;

  /// The `code` of the refusal, as the server's problem+json sends it.
  String? refuseCode;
  final savedManagersByMat = <List<String?>>[];
  final savedRules = <(Duration, int)>[];
  final savedGaps = <int>[];
  final savedAttendance = <int>[];
  final savedCategories = <List<EventCategory>>[];
  final savedParticipantCategories = <String?>[];
  final savedParticipantOrganizations = <String?>[];
  final savedParticipantSexes = <Sex>[];
  final savedParticipantWeights = <double?>[];
  final savedOrganizations = <List<Organization>>[];
  final savedWarningReasons = <List<String>?>[];

  @override
  Future<void> saveWarningReasons(
    String eventId,
    List<String>? reasons,
  ) async => savedWarningReasons.add(reasons);

  @override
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
    savedParticipantSexes.add(sex);
    savedParticipantWeights.add(weightKg);
    savedParticipantCategories.add(categoryId);
    savedParticipantOrganizations.add(organizationId);
  }

  @override
  Future<List<Organization>> saveOrganizations(
    String eventId,
    List<Organization> organizations,
  ) async {
    _refuse();
    savedOrganizations.add(organizations);
    final saved = [
      for (final (i, o) in organizations.indexed)
        Organization(id: o.id ?? 'o$i', name: o.name, shortName: o.shortName),
    ];
    // Kept, as the server does: each club page reads the settings again.
    final c = current;
    current = EventSettings(
      name: c.name,
      date: c.date,
      managersByMat: c.managersByMat,
      matManagers: c.matManagers,
      categories: c.categories,
      matchLength: c.matchLength,
      pointsLimit: c.pointsLimit,
      attendancePoints: c.attendancePoints,
      organizations: saved,
      teamMatchLength: c.teamMatchLength,
      teamPointsLimit: c.teamPointsLimit,
      minRest: c.minRest,
      superiorityGap: c.superiorityGap,
      tests: c.tests,
      teamCategories: c.teamCategories,
      wildcards: c.wildcards,
      sharedMats: c.sharedMats,
      place: c.place,
      podium: c.podium,
    );
    return saved;
  }

  @override
  Future<List<EventCategory>> saveCategories(
    String eventId,
    List<EventCategory> categories,
  ) async {
    _refuse();
    savedCategories.add(categories);
    return [
      for (final (i, c) in categories.indexed)
        EventCategory(
          id: c.id ?? 'new$i',
          name: c.name,
          minAge: c.minAge,
          maxAge: c.maxAge,
          teamSize: c.teamSize,
          matchLength: c.matchLength,
        ),
    ];
  }

  void _refuse() {
    if (refuseWith != null) {
      throw DioException(
        requestOptions: RequestOptions(),
        response: Response(
          requestOptions: RequestOptions(),
          statusCode: refuseWith,
          data: {'code': ?refuseCode},
        ),
      );
    }
  }

  @override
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
    _refuse();
    savedManagersByMat.add(managersByMat);
    savedGaps.add(superiorityGap);
    savedRules.add((matchLength, pointsLimit));
    savedAttendance.add(attendancePoints);
    return current = EventSettings(
      name: name,
      date: date,
      managersByMat: managersByMat,
      matManagers: current.matManagers,
      categories: current.categories,
      matchLength: matchLength,
      pointsLimit: pointsLimit,
      attendancePoints: attendancePoints,
      organizations: current.organizations,
      teamMatchLength: teamMatchLength,
      teamPointsLimit: teamPointsLimit,
      minRest: minRest,
      superiorityGap: superiorityGap,
      tests: current.tests,
      teamCategories: current.teamCategories,
      wildcards: current.wildcards,
      sharedMats: current.sharedMats,
      place: place,
      podium: podium ?? current.podium,
    );
  }
}

/// The settings list builds what is below the screen only once scrolled to.
Future<Finder> scrolledTo(WidgetTester tester, String text) async {
  final finder = find.text(text);
  await tester.scrollUntilVisible(
    finder,
    200,
    scrollable: find
        .descendant(
          of: find.byType(ListView).last,
          matching: find.byType(Scrollable),
        )
        .first,
  );
  // A page built whole (Tapices) has it already, maybe below the screen.
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  return finder;
}

/// «Más opciones» folds what most leave as it is (Raul, 2026-12-14): open it, in the settings
/// list or in a dialog.
Future<void> openMore(WidgetTester tester, {bool dialog = false}) async {
  final more = dialog
      ? find.text('More options').last
      : await scrolledTo(tester, 'More options');
  await tester.ensureVisible(more);
  await tester.pumpAndSettle();
  await tester.tap(more);
  await tester.pumpAndSettle();
}

/// The settings' Save, in the bar below the event's fields while they have changes.
Future<void> tapSave(WidgetTester tester) async {
  await tester.tap(find.byIcon(Icons.save_outlined));
  await tester.pumpAndSettle();
}

void main() {
  const sizes = {
    'phone': Size(360, 800),
    'tablet': Size(800, 1280),
    'desktop': Size(1440, 900),
  };

  final event = MyEvent(
    id: 'e1',
    name: 'Fase 1',
    date: DateTime(2026, 11, 14),
    roles: {EventRole.club},
    permissions: {...EventPermission.values},
  );

  /// A tournament: it hands out medals as its groups end; a league's phase does not.
  final tournament = MyEvent(
    id: 'e1',
    name: 'Trofeo',
    date: DateTime(2026, 11, 14),
    roles: {EventRole.club},
    permissions: {...EventPermission.values},
    isCompetition: true,
  );

  final settings = EventSettings(
    // Team matches of 4:00, so the individual 3:00 is the only one on screen.
    teamMatchLength: const Duration(minutes: 4),
    teamCategories: true,
    name: 'Fase 1',
    date: DateTime(2026, 11, 14),
    managersByMat: const ['r1', null],
    matManagers: const [
      StaffMember(
        id: 'r1',
        username: 'arbitro1',
        personName: 'Juan Pérez',
        roles: ['MAT_MANAGER'],
      ),
    ],
    staff: const [
      StaffMember(
        id: 'h1',
        username: 'ayudante1',
        roles: ['GROUPER'],
        permissions: {
          EventPermission.groups,
          EventPermission.teams,
          EventPermission.measures,
        },
      ),
      StaffMember(
        id: 'r1',
        username: 'arbitro1',
        personName: 'Juan Pérez',
        roles: ['MAT_MANAGER'],
      ),
    ],
    matchLength: const Duration(minutes: 3),
    pointsLimit: 15,
    attendancePoints: 10,
    sportWarningReasons: const ['Ataque de pique', 'Exceso de potencia'],
    categories: const [
      EventCategory(
        id: 'c1',
        name: '4-7',
        minAge: 4,
        maxAge: 7,
        minGroupSize: 3,
        maxGroupSize: 5,
        returnLeg: true,
      ),
      EventCategory(id: 'c2', name: '8-11', minAge: 8, maxAge: 11),
      EventCategory(
        id: 'c3',
        name: '15-16',
        minAge: 15,
        maxAge: 16,
        teamSize: 3,
      ),
    ],
  );

  StandingRow row(int position, String name, String categoryId, int total) =>
      StandingRow(
        position: position,
        participantId: name,
        firstName: name,
        lastName: 'Test',
        age: categoryId == 'c1' ? 6 : 9,
        categoryId: categoryId,
        categoryName: categoryId == 'c1' ? '4-7' : '8-11',
        attendancePoints: 10,
        matchPoints: total - 10,
        total: total,
        matches: 2,
      );

  final standings = [
    row(1, 'Zoe', 'c2', 40),
    row(2, 'Bea', 'c1', 25),
    row(3, 'Ana', 'c2', 12),
  ];

  final minor = Participant(
    id: 'p1',
    firstName: 'Lucia',
    lastName: 'Test',
    birthDate: DateTime(2019, 3, 1),
    guardianConsent: false,
    age: 7,
    categoryName: '4-7',
  );

  late GoRouter router;
  String location() => router.routerDelegate.currentConfiguration.uri.path;

  /// A page of Ajustes (TN-2): the index, then the section.
  Future<void> openSettings(WidgetTester tester, String section) async {
    router.go('/events/e1/club/settings/$section');
    await tester.pumpAndSettle();
  }

  Future<void> pumpPanel(
    WidgetTester tester,
    Size size, {
    ClubRepository? repository,
    List<StandingRow>? scores,
    bool globalStandings = true,
    FakeStaffRepository? staff,
    MyEvent? me,
    List<ExportAuditEntry> audit = const [],
    String at = '/events/e1/club',
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          if (repository != null)
            clubRepositoryProvider.overrideWithValue(repository),
          staffRepositoryProvider.overrideWithValue(
            staff ?? FakeStaffRepository(),
          ),
          myEventsProvider.overrideWith((ref) async => [me ?? event]),
          sportsProvider.overrideWith((ref) async => const []),
          temporaryAccessesProvider.overrideWith((ref, _) async => []),
          exportAuditProvider.overrideWith((ref, _) async => audit),
          leagueProvider.overrideWith(
            (ref, _) async => League(
              name: 'Liga',
              podium: const Podium(firsts: 1, seconds: 1, thirds: 2),
              categoryPodiums: const [],
              phases: const [],
              categoryNames: const [],
              sports: const [],
              globalStandings: globalStandings,
            ),
          ),
          eventSettingsProvider.overrideWith(
            (ref, _) async => repository is FakeClubRepository
                ? repository.current
                : settings,
          ),
          standingsProvider.overrideWith((ref, _) async => scores ?? standings),
          participantRecordProvider.overrideWith(
            (ref, key) async => ParticipantRecord(
              standing: (scores ?? standings).firstWhere(
                (r) => r.participantId == key.participantId,
              ),
              matches: const [
                RecordMatch(
                  matchId: 'x1',
                  matNumber: 2,
                  groupNumber: 3,
                  status: MatchStatus.finished,
                  red: true,
                  asGhost: false,
                  rival: 'Bea Test',
                  points: 3,
                  rivalPoints: 15,
                  warnings: 1,
                  oneHandWarnings: 0,
                  disqualified: false,
                  rivalDisqualified: false,
                  endReason: 'POINTS',
                  won: false,
                  incidents: [
                    Incident(
                      kind: IncidentKind.warning,
                      reason: 'Agarre',
                      clock: Duration(seconds: 35),
                      by: 'arbitro1',
                    ),
                  ],
                ),
                RecordMatch(
                  matchId: 'x2',
                  matNumber: 2,
                  groupNumber: 3,
                  status: MatchStatus.pending,
                  red: false,
                  asGhost: true,
                  rival: 'Ana Test',
                  points: 0,
                  rivalPoints: 0,
                  warnings: 0,
                  oneHandWarnings: 0,
                  disqualified: false,
                  rivalDisqualified: false,
                ),
              ],
            ),
          ),
          participantsProvider.overrideWith((ref, _) async => [minor]),
          deviceClockProvider.overrideWithValue(
            () => DateTime(2026, 11, 14, 10, 30),
          ),
          categoriesProvider.overrideWith(
            (ref, _) async => const [
              CategorySummary(
                id: 'c1',
                name: '4-7',
                participants: 5,
                grouped: 3,
              ),
            ],
          ),
          podiumsProvider.overrideWith(
            (ref, _) async => [
              medals.Podium(
                groupId: 'g1',
                groupNumber: 1,
                categoryName: '4-7',
                matNumber: 1,
                finishedAt: DateTime(2026, 12, 20, 11, 42),
                awaitsMatManager: false,
                places: const [
                  medals.PodiumPlace(place: 1, name: 'Ana Test', tied: false),
                  medals.PodiumPlace(place: 2, name: 'Bea Test', tied: false),
                ],
              ),
              const medals.Podium(
                groupId: 'g2',
                groupNumber: 2,
                categoryName: '4-7',
                matNumber: 1,
                awaitsMatManager: true,
                places: [],
              ),
            ],
          ),
          podiumDeliveriesProvider.overrideWith(_MemoryDeliveries.new),
          matsOverviewProvider.overrideWith(
            (ref, _) async => [
              MatOverview(
                id: 'm1',
                number: 1,
                matManager: 'arbitro1',
                groups: 2,
                pendingMatches: 9,
                matchInProgress: true,
                remaining: const Duration(minutes: 20),
                estimatedEnd: DateTime(2026, 11, 14, 11, 30),
                matchesInReview: 1,
                current: const MatMatch(
                  red: 'Leo Test',
                  blue: 'Noa Test',
                  redScore: 2,
                  blueScore: 1,
                  group: 1,
                  category: '4-7',
                ),
                next: const MatMatch(
                  red: 'Ana Test',
                  blue: 'Bea Test',
                  redScore: 0,
                  blueScore: 0,
                  group: 1,
                  category: '4-7',
                ),
                played: 3,
                total: 8,
                timeline: [
                  Stretch(
                    group: 1,
                    category: '4-7',
                    from: DateTime(2026, 11, 14, 10),
                    to: DateTime(2026, 11, 14, 10, 40),
                    state: StretchState.live,
                  ),
                  Stretch(
                    group: 2,
                    category: '8-11',
                    from: DateTime(2026, 11, 14, 10, 45),
                    to: DateTime(2026, 11, 14, 11, 30),
                    state: StretchState.todo,
                  ),
                ],
              ),
              MatOverview(
                id: 'm2',
                number: 2,
                groups: 0,
                pendingMatches: 0,
                matchInProgress: false,
                remaining: Duration.zero,
                estimatedEnd: DateTime(2026, 11, 14, 9),
              ),
              MatOverview(
                id: 'm3',
                number: 3,
                matManager: 'arbitro3',
                groups: 1,
                pendingMatches: 1,
                matchInProgress: false,
                remaining: const Duration(minutes: 3),
                estimatedEnd: DateTime(2026, 11, 14, 9, 3),
              ),
            ],
          ),
        ],
        child: MaterialApp.router(
          builder: (_, child) => ToastHost(child: child!),
          theme: lightTheme(),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...coreLocalizationsDelegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router = GoRouter(
            initialLocation: at,
            routes: clubPanelRoutes(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  double top(WidgetTester tester, String text) =>
      tester.getTopLeft(find.text(text)).dy;

  for (final MapEntry(key: device, value: size) in sizes.entries) {
    testWidgets(
      'scores show each category and a search finds a name on $device',
      (tester) async {
        await pumpPanel(tester, size);
        await tester.tap(find.text('Results').last);
        await tester.pumpAndSettle();

        expect(top(tester, 'Zoe Test'), lessThan(top(tester, 'Ana Test')));
        // The podium in metal, and in words too.
        expect(find.byTooltip('Gold'), findsWidgets);

        await tester.enterText(find.byType(TextField).first, 'bea');
        await tester.pumpAndSettle();
        expect(find.text('Bea Test'), findsOneWidget);
        expect(find.text('Ana Test'), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );

    // Grappling ranks by wins and FELODA classification points, and says so.
    testWidgets('grappling standings show wins and classification on $device', (
      tester,
    ) async {
      StandingRow grappler(int position, String name, int wins, int points) =>
          StandingRow(
            position: position,
            participantId: name,
            firstName: name,
            lastName: 'Test',
            age: 9,
            categoryId: 'c2',
            categoryName: '8-11',
            attendancePoints: 0,
            matchPoints: 21,
            total: 21,
            matches: 3,
            wins: wins,
            classificationPoints: points,
          );
      await pumpPanel(
        tester,
        size,
        scores: [grappler(1, 'Ana', 2, 10), grappler(2, 'Dani', 2, 5)],
      );
      await tester.tap(find.text('Results').last);
      await tester.pumpAndSettle();

      // The first row (the second may be below the fold on a phone).
      expect(find.text('10 class. pts'), findsOneWidget);
      expect(
        find.textContaining('Wins 2 · Technical points 21 (3)'),
        findsWidgets,
      );
      expect(find.textContaining('Attendance'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    // GR-11: the category picker overflowed with text at 200 %. A phone hides the bar's labels then.
    testWidgets('scores fit text at 200 % on $device', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpPanel(tester, size);
      router.go('/events/e1/club/standings');
      await tester.pumpAndSettle();

      expect(find.text('Zoe Test'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'without the global standings only the categories show on $device',
      (tester) async {
        await pumpPanel(tester, size, globalStandings: false);
        await tester.tap(find.text('Results').last);
        await tester.pumpAndSettle();

        expect(find.text('Overall'), findsNothing);
        // One card per category.
        expect(find.text('Bea Test'), findsOneWidget);
        expect(find.text('Ana Test'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    // The sheet itself is tested in athlete_sheet_test.dart.
    testWidgets(
      'the club opens a participant\'s sheet from the results on $device',
      (tester) async {
        await pumpPanel(tester, size);
        await tester.tap(find.text('Results').last);
        await tester.pumpAndSettle();

        await tester.tap(find.text('Zoe Test'));
        await tester.pumpAndSettle();

        expect(find.widgetWithText(AppBar, 'Zoe Test'), findsOneWidget);
        expect(find.text('See their matches'), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('a league phase hands out no medals in live on $device', (
      tester,
    ) async {
      await pumpPanel(tester, size);
      await scrolledTo(tester, 'Latest results');
      expect(find.text('Medals to hand out'), findsNothing);
    });

    testWidgets('live shows the day and what waits on each mat on $device', (
      tester,
    ) async {
      await pumpPanel(tester, size, me: tournament);

      // Live is the first tab (TN-2, option B).
      expect(find.text('Played'), findsOneWidget);
      expect(find.text('3 of 8'), findsWidgets);
      expect(find.text('Expected end'), findsOneWidget);
      // In use: a match on or waiting (mats 1 and 3); mat 2 has nothing to play.
      expect(find.text('Mats in use'), findsOneWidget);
      expect(find.text('2 of 3'), findsOneWidget);
      // Without a group: a number for the club, not a task (Raul, 2026-12-06).
      final ungrouped = find.ancestor(
        of: find.text('Without a group'),
        matching: find.byType(Column),
      );
      expect(
        find.descendant(of: ungrouped.first, matching: find.text('2')),
        findsOneWidget,
      );
      expect(find.text('Waiting for you'), findsNothing);
      // A phone carries each mat's day in its card; wider, one forecast for all.
      expect(
        await scrolledTo(
          tester,
          size.width < 900 ? 'Whole mat' : 'The day ahead',
        ),
        findsWidgets,
      );

      // The medals still to hand out, marked from here; a tie waits for the mat manager.
      await scrolledTo(tester, 'Medals to hand out');
      expect(find.text('2 to hand out · 0 handed out'), findsOneWidget);
      expect(find.text('Not yet'), findsOneWidget);
      await tester.ensureVisible(find.text('Handed out'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Handed out'));
      await tester.pumpAndSettle();
      expect(find.text('1 to hand out · 1 handed out'), findsOneWidget);
      expect(find.text('See podiums and handed out (1)'), findsOneWidget);
      // The notice with Undo goes on its own.
      await tester.pump(const Duration(seconds: 9));
      await tester.pumpAndSettle();

      final card = await scrolledTo(
        tester,
        'Leo Test against Noa Test, Group 1, 4-7',
      );
      expect(card, findsOneWidget);
      expect(find.text('Ana Test'), findsWidgets);
      expect(find.text('Group 1, 4-7'), findsWidgets);
      // The mat in review says so on the warning colour, readable.
      final review = tester.widget<Text>(find.text('Stopped: review'));
      final colors = BracketyColors.of(
        tester.element(find.text('Stopped: review')),
      );
      expect(review.style?.color, colors.onWarningContainer);
      // The mat without a mat manager says so and the club assigns one from its card.
      await scrolledTo(
        tester,
        'Nobody can referee here until you assign a mat manager.',
      );
      expect(find.text('No mat manager'), findsWidgets);
      await tester.ensureVisible(find.text('Assign a mat manager'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Assign a mat manager'));
      await tester.pumpAndSettle();
      expect(location(), '/events/e1/club/control');
      expect(tester.takeException(), isNull);
    });

    testWidgets('live and the settings index meet the guidelines on $device', (
      tester,
    ) async {
      // The live socket restores the session meanwhile: no saved session here.
      FlutterSecureStorage.setMockInitialValues({});
      final handle = tester.ensureSemantics();
      await pumpPanel(tester, size, repository: FakeClubRepository(settings));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));

      router.go('/events/e1/club/settings');
      await tester.pumpAndSettle();
      expect(find.text('Event'), findsWidgets);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      handle.dispose();
    });

    testWidgets('live and the settings index fit text at 200 % on $device', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpPanel(tester, size, repository: FakeClubRepository(settings));
      await scrolledTo(
        tester,
        'Nobody can referee here until you assign a mat manager.',
      );
      expect(tester.takeException(), isNull);

      router.go('/events/e1/club/settings');
      await tester.pumpAndSettle();
      await scrolledTo(tester, 'The rulebook and documents of interest');
      expect(tester.takeException(), isNull);
    });

    testWidgets('a minor without the guardian is flagged on $device', (
      tester,
    ) async {
      await pumpPanel(tester, size);

      await tester.tap(find.text('Entries'));
      await tester.pumpAndSettle();

      expect(find.text('Guardian missing'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('an entry is saved only with the privacy box on $device', (
      tester,
    ) async {
      final repository = FakeClubRepository(settings);
      await pumpPanel(tester, size, repository: repository);
      await editLucia(tester);

      // Entered before the sex was asked: the first step waits for it.
      await nextStep(tester);
      expect(find.text('Person'), findsOneWidget);
      await tester.tap(find.text('Female'));
      await nextStep(tester);
      expect(find.textContaining('By age it is'), findsOneWidget);
      await nextStep(tester);
      expect(
        find.textContaining('agrees that their data is kept'),
        findsOneWidget,
      );

      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await tester.pumpAndSettle();
      expect(find.text('Tick the box to register.'), findsOneWidget);
      expect(repository.savedParticipantSexes, isEmpty);

      await tester.tap(find.byType(Checkbox));
      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await tester.pumpAndSettle();
      expect(repository.savedParticipantSexes, [Sex.female]);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('a participant can be put in another category than their age', (
    tester,
  ) async {
    final repository = FakeClubRepository(settings);
    await pumpPanel(tester, const Size(800, 1280), repository: repository);
    await editLucia(tester);
    await tester.tap(find.text('Female'));
    await nextStep(tester);

    await tester.tap(find.text('By age'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('8-11').last);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Weight in kg (optional)'),
      '32,5',
    );
    await nextStep(tester);
    await tester.tap(find.byType(Checkbox));
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();

    expect(repository.savedParticipantCategories, ['c2']);
    expect(repository.savedParticipantSexes, [Sex.female]);
    expect(repository.savedParticipantWeights, [32.5]);
  });

  for (final MapEntry(key: device, value: size) in sizes.entries) {
    testWidgets('the club changes the warning reasons on $device', (
      tester,
    ) async {
      final repository = FakeClubRepository(settings);
      await pumpPanel(tester, size, repository: repository);
      await openSettings(tester, 'tests');
      await tester.scrollUntilVisible(
        find.text('New reason'),
        200,
        scrollable: find
            .descendant(
              of: find.byType(ListView).last,
              matching: find.byType(Scrollable),
            )
            .first,
      );
      expect(find.text('Ataque de pique'), findsOneWidget);

      final remove = find.byTooltip('Remove “Ataque de pique”');
      await tester.ensureVisible(remove);
      await tester.pumpAndSettle();
      await tester.tap(remove);
      await tester.pumpAndSettle();
      final field = find.widgetWithText(TextField, 'New reason');
      await tester.ensureVisible(field);
      await tester.enterText(field, 'Salida de zona');
      final add = find.widgetWithText(FilledButton, 'Add');
      await tester.ensureVisible(add);
      await tester.pumpAndSettle();
      await tester.tap(add);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text("Back to the sport's"));
      await tester.tap(find.text("Back to the sport's"));
      await tester.pumpAndSettle();

      expect(repository.savedWarningReasons, [
        ['Exceso de potencia'],
        ['Exceso de potencia', 'Salida de zona'],
        null,
      ]);
      expect(tester.takeException(), isNull);
    });
  }

  // The whole round on wide screens; each staff page on a phone is in staff_pages_test.dart.
  for (final MapEntry(key: device, value: size) in sizes.entries.skip(1)) {
    testWidgets('the club invites, cancels and removes staff on $device', (
      tester,
    ) async {
      final staff = FakeStaffRepository(
        pending: const [
          Invitation(
            id: 'old',
            email: 'vieja@example.test',
            role: StaffRole.grouper,
            expired: true,
          ),
        ],
      );
      await pumpPanel(
        tester,
        size,
        repository: FakeClubRepository(settings),
        staff: staff,
      );
      await openSettings(tester, 'staff');
      Future<void> tap(Finder finder) async {
        final down = find.byWidgetPredicate(
          (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
        );
        if (finder.evaluate().isEmpty) {
          // From the top: it may have been scrolled past.
          await tester.drag(down.first, const Offset(0, 5000));
          await tester.pumpAndSettle();
          await tester.scrollUntilVisible(finder, 100, scrollable: down.first);
        }
        // Centred: the page has room below its last button for that.
        await Scrollable.ensureVisible(
          tester.element(finder.first),
          alignment: .5,
        );
        await tester.pumpAndSettle();
        await tester.tap(finder.first);
        await tester.pumpAndSettle();
      }

      expect(find.textContaining('expired'), findsOneWidget);

      // «Añadir persona» is its own page: by email, nothing ticked until a kind is picked.
      await tap(find.text('Add person'));
      expect(location(), '/events/e1/club/settings/staff/new');
      await tap(find.text('By email'));
      await tester.enterText(
        find.widgetWithText(LabeledField, 'Email'),
        'ana@example.test',
      );
      final send = find.ancestor(
        of: find.text('Send invitation'),
        matching: find.bySubtype<FilledButton>(),
      );
      expect(tester.widget<FilledButton>(send).onPressed, isNull);
      await tap(find.text('Group maker'));
      await tap(send);
      expect(staff.calls, ['invite ana@example.test GROUPER']);
      expect(location(), '/events/e1/club/settings/staff');
      expect(find.text('ana@example.test'), findsOneWidget);

      await tap(find.byTooltip('Cancel invitation').first);
      expect(staff.calls.last, 'cancel old');

      // Their page: no longer groups but starts and finishes the event, ticked by hand.
      await tap(find.text('ayudante1'));
      expect(location(), '/events/e1/club/settings/staff/h1');
      for (final name in [
        'Create and undo groups',
        'Start and finish the event',
      ]) {
        await tap(
          find.descendant(
            of: find.widgetWithText(CheckboxListTile, name),
            matching: find.byType(Checkbox),
          ),
        );
      }
      await tap(find.widgetWithText(FilledButton, 'Save'));
      expect(staff.calls.last, 'permissions h1 MEASURES,PHASE,TEAMS');
      expect(location(), '/events/e1/club/settings/staff');

      await tap(find.text('ayudante1'));
      await tap(find.text('Remove from staff'));
      await tester.tap(find.widgetWithText(FilledButton, 'Remove from staff'));
      await tester.pumpAndSettle();
      expect(staff.calls.last, 'remove h1 GROUPER');
      expect(tester.takeException(), isNull);
    });
  }

  // Raul, 2026-12-18: who sees a competition follows its groups' results, read only.
  for (final MapEntry(key: device, value: size) in sizes.entries) {
    testWidgets('a helper who sees a competition reads its groups on $device', (
      tester,
    ) async {
      await pumpPanel(
        tester,
        size,
        repository: FakeClubRepository(settings),
        me: MyEvent(
          id: 'e1',
          name: 'Trofeo',
          date: DateTime(2026, 12, 20),
          roles: const {EventRole.grouper},
          permissions: const {EventPermission.view},
          isCompetition: true,
          phaseState: PhaseState.inProgress,
        ),
      );

      await tester.tap(find.text('Results').last);
      await tester.pumpAndSettle();
      // The groups only: the rankings and the downloads stay the club's.
      expect(find.text('By category'), findsNothing);
      expect(find.text('Export standings'), findsNothing);
      expect(find.text('Settings'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  for (final MapEntry(key: device, value: size) in sizes.entries) {
    testWidgets(
      'a helper sees only the tabs their permissions open on $device',
      (tester) async {
        await pumpPanel(
          tester,
          size,
          repository: FakeClubRepository(settings),
          me: helperEvent({EventPermission.view, EventPermission.participants}),
        );

        expect(find.text('Live'), findsWidgets);
        expect(find.text('Entries'), findsWidgets);
        expect(find.text('Results'), findsNothing);
        expect(find.text('Settings'), findsNothing);

        await tester.tap(find.text('Entries').last);
        await tester.pumpAndSettle();
        expect(find.text('Register'), findsOneWidget);
        // Who enters people also imports lists (Raul, 2026-11-24); re-enrolling and exports stay the club's.
        await tester.tap(find.byTooltip('More actions'));
        await tester.pumpAndSettle();
        expect(find.text('Import from CSV'), findsOneWidget);
        expect(find.text('Enter from other phases'), findsNothing);
        expect(find.text('Export entries'), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('a helper with one place in the panel gets no navigation', (
    tester,
  ) async {
    await pumpPanel(
      tester,
      const Size(360, 800),
      repository: FakeClubRepository(settings),
      me: helperEvent({EventPermission.participants}),
    );

    expect(find.byType(NavigationBar), findsNothing);
    expect(find.text('Register'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  // Rehearsal of the Trofeo: the medal table typing the panel's address read about importing.
  testWidgets('a helper with nothing in the panel is told so', (tester) async {
    await pumpPanel(
      tester,
      const Size(360, 800),
      repository: FakeClubRepository(settings),
      me: helperEvent({EventPermission.podiums}),
    );

    expect(
      find.text('With your permissions there is nothing to see in this panel.'),
      findsOneWidget,
    );
    expect(find.textContaining('import'), findsNothing);
  });

  testWidgets('the club adds the clubs taking part in Settings', (
    tester,
  ) async {
    final repository = FakeClubRepository(settings);
    await pumpPanel(tester, const Size(800, 1280), repository: repository);
    await openSettings(tester, 'organizations');
    await tester.scrollUntilVisible(
      find.text('Add club'),
      200,
      scrollable: find
          .descendant(
            of: find.byType(ListView).last,
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(find.textContaining('No clubs yet'), findsOneWidget);

    await tester.ensureVisible(find.text('Add club'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add club'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(LabeledField, 'Club name'),
      'Club Yoseikan Sevilla',
    );
    await tester.enterText(
      find.widgetWithText(LabeledField, 'Short name (optional)'),
      'YSE',
    );
    // The club's form is a page of its own (no dialog); its button says what it does.
    await tester.tap(find.widgetWithText(FilledButton, 'Add club'));
    await tester.pumpAndSettle();

    final saved = repository.savedOrganizations.single.single;
    expect(
      (saved.id, saved.name, saved.shortName),
      (null, 'Club Yoseikan Sevilla', 'YSE'),
    );
    expect(find.text('Club Yoseikan Sevilla'), findsOneWidget);
  });

  testWidgets('a participant gets their club in the form', (tester) async {
    final repository = FakeClubRepository(
      EventSettings(
        name: settings.name,
        date: settings.date,
        managersByMat: settings.managersByMat,
        matManagers: settings.matManagers,
        categories: settings.categories,
        matchLength: settings.matchLength,
        pointsLimit: settings.pointsLimit,
        attendancePoints: settings.attendancePoints,
        organizations: const [
          Organization(id: 'o1', name: 'Club Yoseikan Sevilla'),
        ],
      ),
    );
    await pumpPanel(tester, const Size(800, 1280), repository: repository);
    await editLucia(tester);
    await tester.tap(find.text('Male'));
    await nextStep(tester);

    await tester.tap(find.text('No club'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Club Yoseikan Sevilla').last);
    await tester.pumpAndSettle();
    await nextStep(tester);
    await tester.tap(find.byType(Checkbox));
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();

    expect(repository.savedParticipantOrganizations, ['o1']);
  });

  for (final MapEntry(key: device, value: size) in sizes.entries) {
    testWidgets('a new mat is saved at once from the mats tab on $device', (
      tester,
    ) async {
      final repository = FakeClubRepository(settings);
      await pumpPanel(tester, size, repository: repository);
      router.go('/events/e1/club/control');
      await tester.pumpAndSettle();

      await tester.tap(await scrolledTo(tester, 'Add mat'));
      await tester.pumpAndSettle();
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await tester.tap(find.widgetWithText(FilledButton, 'Add mat 3'));
      await tester.pumpAndSettle();

      expect(repository.savedManagersByMat, [
        ['r1', null, null],
      ]);
      expect(find.byIcon(Icons.save_outlined), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('adding a mat fits a phone with text at 200 %', (tester) async {
    await pumpPanel(tester, const Size(360, 800));
    router.go('/events/e1/club/control');
    await tester.pumpAndSettle();
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Add mat'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add mat'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(FilledButton, 'Add mat 3'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  // Raul, 2026-11-23: a new mat was gone after leaving, without a word. The autosave skipped any
  // change while one field was invalid.
  testWidgets('a field that cannot be saved is named, and nothing is lost', (
    tester,
  ) async {
    final repository = FakeClubRepository(settings);
    await pumpPanel(tester, const Size(800, 1280), repository: repository);
    await openSettings(tester, 'event');
    await openMore(tester);

    await tester.enterText(
      find.widgetWithText(
        TextFormField,
        'Points difference that ends the match',
      ),
      '150',
    );
    await tester.pumpAndSettle();
    await tapSave(tester);

    expect(repository.savedManagersByMat, isEmpty);
    expect(
      find.text('Not saved. Check: Points difference that ends the match.'),
      findsOneWidget,
    );
    expect(find.text('150'), findsOneWidget);
  });

  testWidgets('leaving with unsaved settings asks first', (tester) async {
    final repository = FakeClubRepository(settings);
    await pumpPanel(tester, const Size(1440, 900), repository: repository);
    await openSettings(tester, 'event');
    final length = find.widgetWithText(
      TextFormField,
      'Individual: match length (min:s)',
    );
    await tester.enterText(length, '4:00');
    await tester.pumpAndSettle();

    await tester.tap(find.text('Results').last);
    await tester.pumpAndSettle();
    expect(find.textContaining('unsaved changes in Settings'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('4:00'), findsWidgets);

    await tester.tap(find.text('Results').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Leave without saving'));
    await tester.pumpAndSettle();
    expect(find.text('4:00'), findsNothing);
    expect(repository.savedRules, isEmpty);

    // Nothing to save: no question.
    await tester.tap(find.text('Settings').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Results').last);
    await tester.pumpAndSettle();
    expect(find.text('Leave without saving'), findsNothing);
  });

  testWidgets('the tab is in the address: a reload opens it again', (
    tester,
  ) async {
    await pumpPanel(tester, const Size(1440, 900));
    await tester.tap(find.text('Results').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Live').last);
    await tester.pumpAndSettle();
    expect(location(), '/events/e1/club/mats');
    expect(find.text('The day ahead'), findsOneWidget);
    // Back leaves the panel instead of walking through its tabs.
    expect(router.canPop(), isFalse);

    await pumpPanel(
      tester,
      const Size(1440, 900),
      at: '/events/e1/club/standings',
    );
    expect(find.text('Zoe Test'), findsOneWidget);

    // A tab that does not exist opens the first one.
    await pumpPanel(tester, const Size(1440, 900), at: '/events/e1/club/nope');
    expect(find.text('The day ahead'), findsOneWidget);
  });

  testWidgets('the club names the person behind each account', (tester) async {
    final repository = FakeClubRepository(settings);
    await pumpPanel(tester, const Size(360, 800), repository: repository);
    router.go('/events/e1/club/control');
    await tester.pumpAndSettle();

    // The mat's lead shows with their name, the account under it.
    expect(await scrolledTo(tester, 'Juan Pérez'), findsWidgets);
    expect(find.text('arbitro1'), findsWidgets);
    router.go('/events/e1/club/settings/staff/h1');
    await tester.pumpAndSettle();
    final helper = find.widgetWithText(LabeledField, 'Name');
    await tester.ensureVisible(helper);
    await tester.enterText(helper, 'Ana López');
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    expect(repository.savedStaffNames, [('h1', 'Ana López')]);
    expect(tester.takeException(), isNull);
  });

  testWidgets('removing the last mat asks first', (tester) async {
    final repository = FakeClubRepository(settings);
    await pumpPanel(tester, const Size(800, 1280), repository: repository);
    router.go('/events/e1/club/control');
    await tester.pumpAndSettle();

    await tester.tap(await scrolledTo(tester, 'Remove the last mat'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Mat 2 is removed'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(repository.savedManagersByMat, isEmpty);

    await tester.tap(await scrolledTo(tester, 'Remove the last mat'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Remove the last mat'));
    await tester.pumpAndSettle();
    expect(repository.savedManagersByMat, [
      ['r1'],
    ]);
  });

  testWidgets('a mat with groups is not removed: it points to disabling it', (
    tester,
  ) async {
    final repository = FakeClubRepository(settings)
      ..refuseWith = 409
      ..refuseCode = 'MAT_HAS_GROUPS';
    await pumpPanel(tester, const Size(800, 1280), repository: repository);
    router.go('/events/e1/club/control');
    await tester.pumpAndSettle();

    await tester.tap(await scrolledTo(tester, 'Remove the last mat'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Remove the last mat'));
    await tester.pumpAndSettle();

    expect(find.textContaining('use "Disable mat"'), findsOneWidget);
  });

  testWidgets('the club sets the match length and the points limit', (
    tester,
  ) async {
    final repository = FakeClubRepository(settings);
    await pumpPanel(tester, const Size(800, 1280), repository: repository);
    await openSettings(tester, 'event');

    final length = find.widgetWithText(
      TextFormField,
      'Individual: match length (min:s)',
    );
    final limit = find.widgetWithText(
      TextFormField,
      'Individual: points that end the match',
    );
    expect(find.text('3:00'), findsOneWidget);

    await tester.enterText(length, '25:00');
    await tester.pumpAndSettle();
    await tapSave(tester);
    expect(find.textContaining('between 0:30 and 20:00'), findsOneWidget);
    expect(repository.savedRules, isEmpty);

    await tester.enterText(length, '2:30');
    await tester.enterText(limit, '10');
    await tester.pumpAndSettle();
    await tapSave(tester);
    expect(repository.savedRules.last, (
      const Duration(minutes: 2, seconds: 30),
      10,
    ));
  });

  // Grappling: no points limit, the match ends at 15 points of difference.
  testWidgets('the club sets no points limit and a superiority gap', (
    tester,
  ) async {
    final repository = FakeClubRepository(settings);
    await pumpPanel(tester, const Size(800, 1280), repository: repository);
    await openSettings(tester, 'event');
    await openMore(tester);

    final limit = find.widgetWithText(
      TextFormField,
      'Individual: points that end the match',
    );
    final gap = find.widgetWithText(
      TextFormField,
      'Points difference that ends the match',
    );
    await tester.enterText(limit, '');
    await tester.enterText(gap, '101');
    await tester.pumpAndSettle();
    await tapSave(tester);
    expect(find.textContaining('Between 0 and 100'), findsOneWidget);
    expect(repository.savedGaps, isEmpty);

    await tester.enterText(gap, '15');
    await tester.pumpAndSettle();
    await tapSave(tester);
    expect(repository.savedRules.last.$2, 0);
    expect(repository.savedGaps.last, 15);
  });

  // Raul, 2026-12-12: with tests, each test has its rules; the event's stay hidden.
  testWidgets('an event with tests leaves its match rules to them', (
    tester,
  ) async {
    final repository = FakeClubRepository(
      EventSettings(
        name: 'Open',
        date: DateTime(2026, 11, 14),
        managersByMat: const ['r1'],
        matManagers: const [],
        categories: const [],
        matchLength: const Duration(minutes: 1),
        pointsLimit: 15,
        attendancePoints: 0,
        tests: [
          EventTest(
            id: 't1',
            name: 'Suelo',
            matchLength: const Duration(minutes: 2),
            pointsLimit: 0,
            scoring: Scoring.tambo.toJson(),
          ),
        ],
      ),
    );
    await pumpPanel(tester, const Size(360, 800), repository: repository);
    await openSettings(tester, 'event');

    expect(find.text('Individual: match length (min:s)'), findsNothing);
    expect(find.text('More options'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  // docs/producto/asistente-eventos.md: the place, made in the assistant, is edited here.
  for (final MapEntry(key: device, value: size) in sizes.entries) {
    testWidgets('the event keeps its place on $device', (tester) async {
      final repository = FakeClubRepository(
        EventSettings(
          name: 'Open',
          date: DateTime(2026, 11, 14),
          managersByMat: const ['r1'],
          matManagers: const [],
          categories: const [],
          matchLength: const Duration(minutes: 1),
          pointsLimit: 15,
          attendancePoints: 0,
        ),
      );
      await pumpPanel(tester, size, repository: repository);
      await openSettings(tester, 'event');
      await tester.enterText(
        find.widgetWithText(LabeledField, 'Place'),
        '  Sports hall  ',
      );
      await tester.pumpAndSettle();
      await tapSave(tester);

      expect(repository.current.place, 'Sports hall');
      expect(tester.takeException(), isNull);
    });
  }

  // Raul, 2026-11-21: on the phone's web the QR access could not be found.
  testWidgets('the QR accesses show in the settings on a phone', (
    tester,
  ) async {
    await pumpPanel(tester, const Size(360, 800));
    router.go('/events/e1/club/control');
    await tester.pumpAndSettle();

    // A new mat's lead may be someone without an account, by QR.
    await tester.ensureVisible(find.text('Add mat'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add mat'));
    await tester.pumpAndSettle();
    expect(find.text('Create QR access', skipOffstage: false), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    await openSettings(tester, 'staff');
    await scrolledTo(tester, 'Add person');
    await Scrollable.ensureVisible(
      tester.element(find.text('Add person')),
      alignment: .5,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add person'));
    await tester.pumpAndSettle();
    expect(find.text('By QR'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the settings say who downloaded personal data', (tester) async {
    await pumpPanel(
      tester,
      const Size(1440, 900),
      audit: [
        ExportAuditEntry(
          account: 'ayudante1@demo.test',
          at: DateTime.utc(2026, 11, 25, 10, 30),
          sheet: 'Inscritos',
          columns: 'Fecha de nacimiento, Peso (kg)',
        ),
      ],
    );
    await openSettings(tester, 'downloads');

    await scrolledTo(tester, 'Downloads with personal data');
    expect(find.textContaining('ayudante1@demo.test'), findsOneWidget);
    expect(
      find.text('Inscritos: Fecha de nacimiento, Peso (kg)'),
      findsOneWidget,
    );
  });

  testWidgets(
    'a phase shows the league\'s attendance points, set in the league',
    (tester) async {
      await pumpPanel(tester, const Size(360, 800));
      await openSettings(tester, 'event');
      await openMore(tester);

      // Below the match rules: the list builds it once scrolled to.
      final attendance = find.textContaining('Changed in the league settings');
      await tester.scrollUntilVisible(
        attendance,
        200,
        scrollable: find
            .descendant(
              of: find.byType(ListView).last,
              matching: find.byType(Scrollable),
            )
            .first,
      );
      expect(attendance, findsOneWidget);
      expect(
        find.widgetWithText(TextFormField, 'Attendance points'),
        findsNothing,
      );
    },
  );

  testWidgets('a competition shows no attendance points nor phases', (
    tester,
  ) async {
    await pumpPanel(
      tester,
      const Size(360, 800),
      me: MyEvent(
        id: 'e1',
        name: 'Open',
        date: DateTime(2026, 11, 14),
        roles: {EventRole.club},
        permissions: {...EventPermission.values},
        isCompetition: true,
      ),
    );
    // Scores and the participant's record, without attendance.
    await tester.tap(find.text('Results').last);
    await tester.pumpAndSettle();
    // A competition opens on its groups; the standings are a view away.
    await tester.tap(find.text('By category'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Attendance'), findsNothing);
    await tester.tap(find.text('Zoe Test'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'Zoe Test'), findsOneWidget);
    expect(find.textContaining('Attendance'), findsNothing);
    Navigator.of(tester.element(find.byType(AppBar).last)).pop();
    await tester.pumpAndSettle();

    await openSettings(tester, 'event');
    await openMore(tester);
    await scrolledTo(tester, 'Least rest between matches (seconds)');
    expect(find.text('Attendance points', skipOffstage: false), findsNothing);
  });

  testWidgets('a match length refused by a started match says why', (
    tester,
  ) async {
    final repository = FakeClubRepository(settings)..refuseWith = 409;
    await pumpPanel(tester, const Size(800, 1280), repository: repository);
    await openSettings(tester, 'event');

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Individual: match length (min:s)'),
      '4:00',
    );
    await tester.pumpAndSettle();
    await tapSave(tester);

    expect(
      find.text('It cannot change now: a match is in progress or has started.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Discard'));
    await tester.pumpAndSettle();
    expect(find.text('3:00'), findsOneWidget);
  });

  test('match lengths are read as minutes and seconds', () {
    expect(parseMatchLength('3:00'), const Duration(minutes: 3));
    expect(parseMatchLength('3'), const Duration(minutes: 3));
    expect(parseMatchLength(' 0:30 '), const Duration(seconds: 30));
    expect(parseMatchLength('20:00'), const Duration(minutes: 20));
    for (final bad in ['0:29', '20:01', '3:60', '3:5', 'tres', '']) {
      expect(parseMatchLength(bad), isNull, reason: bad);
    }
    expect(formatMatchLength(const Duration(minutes: 2, seconds: 5)), '2:05');
  });

  // «Cómo compite» lists its parts, each a page: the format holds the groups and the length.
  Future<void> openFormat(WidgetTester tester) async {
    await tester.scrollUntilVisible(
      find.text('Format'),
      200,
      scrollable: find
          .descendant(
            of: find.byType(ListView).last,
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.ensureVisible(find.text('Format'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Format'));
    await tester.pumpAndSettle();
    final own = find.text("This category's own");
    await tester.ensureVisible(own);
    await tester.pumpAndSettle();
    await tester.tap(own);
    await tester.pumpAndSettle();
  }

  // Away from the ages taken: «Desde» pushes «Hasta» up to 17.
  Future<void> olderAges(WidgetTester tester) async {
    final more = find.byTooltip('One year more: From');
    await tester.ensureVisible(more);
    await tester.pumpAndSettle();
    for (var i = 0; i < 9; i++) {
      await tester.tap(more);
      await tester.pump();
    }
  }

  Future<void> tapOk(WidgetTester tester) async {
    // «Format» is a page of its own: back to the category first.
    if (find.widgetWithText(AppBar, 'Format').evaluate().isNotEmpty) {
      await tester.pageBack();
      await tester.pumpAndSettle();
    }
    if (find.text('Save').evaluate().isEmpty) {
      await tester.scrollUntilVisible(
        find.text('Save'),
        200,
        scrollable: find
            .descendant(
              of: find.byType(ListView).last,
              matching: find.byType(Scrollable),
            )
            .first,
      );
    }
    await tester.ensureVisible(find.text('Save').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save').last);
    await tester.pumpAndSettle();
  }

  Future<void> openCategories(WidgetTester tester) async {
    await openSettings(tester, 'categories');
    await tester.scrollUntilVisible(
      find.text('Add category'),
      200,
      // The settings list, not the text fields' own scrollables.
      scrollable: find
          .descendant(
            of: find.byType(ListView).last,
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.pumpAndSettle();
  }

  for (final MapEntry(key: device, value: size) in sizes.entries) {
    testWidgets('the club adds a team category on $device', (tester) async {
      final repository = FakeClubRepository(settings);
      await pumpPanel(tester, size, repository: repository);
      await openCategories(tester);

      expect(find.textContaining('· teams'), findsNothing);
      expect(find.textContaining('· Teams of 2 or 3'), findsOneWidget);
      expect(find.textContaining('· groups'), findsNWidgets(2));
      // Where their groups are, from «Tapices».
      expect(find.textContaining('· groups · Mat 1'), findsNWidgets(2));
      await tester.tap(find.text('Add category'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(LabeledField, 'Name'),
        '17-19',
      );
      await olderAges(tester);
      await openFormat(tester);
      await tester.scrollUntilVisible(
        find.text('By teams'),
        200,
        scrollable: find
            .descendant(
              of: find.byType(ListView).last,
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.ensureVisible(find.text('By teams'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('By teams'));
      await tester.pumpAndSettle();
      await tapOk(tester);

      final saved = repository.savedCategories.single;
      expect(saved, hasLength(4));
      expect(saved.last.name, '17-19');
      expect((saved.last.minAge, saved.last.maxAge), (17, 17));
      expect(saved.last.teamSize, 3);
      expect(find.text('Saved'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  // Grappling: U15 fight 4 minutes in an event of 5.
  testWidgets('a category takes its own match length', (tester) async {
    final repository = FakeClubRepository(settings);
    await pumpPanel(tester, const Size(800, 1280), repository: repository);
    await openCategories(tester);
    await tester.tap(find.text('Add category'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(LabeledField, 'Name'), 'U15');
    await olderAges(tester);
    await openFormat(tester);
    final length = find.widgetWithText(
      TextFormField,
      'Own match length (min:s)',
    );
    Future<void> showLength() => tester.scrollUntilVisible(
      length,
      200,
      scrollable: find
          .descendant(
            of: find.byType(ListView).last,
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await showLength();
    await tester.enterText(length, '9:99');
    await tapOk(tester);
    expect(repository.savedCategories, isEmpty);
    await openFormat(tester);

    await showLength();
    await tester.enterText(length, '4:00');
    await tapOk(tester);

    final saved = repository.savedCategories.single;
    expect(saved.last.matchLength, const Duration(minutes: 4));
    expect(saved.last.toJson()['matchSeconds'], 240);
  });

  // GR-5: the sizes the server keeps survive an edit made without them on screen.
  testWidgets('editing a category keeps its group sizes and return leg', (
    tester,
  ) async {
    final repository = FakeClubRepository(settings);
    await pumpPanel(tester, const Size(800, 1280), repository: repository);
    await openCategories(tester);
    expect(find.textContaining('· groups'), findsWidgets);

    await tester.tap(find.text('4-7'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(LabeledField, 'Name'), 'Mini');
    await tapOk(tester);

    final json = repository.savedCategories.single.first.toJson();
    expect(json['name'], 'Mini');
    expect(json['minGroupSize'], 3);
    expect(json['maxGroupSize'], 5);
    expect(json['returnLeg'], true);
  });

  testWidgets('the ages push each other instead of crossing', (tester) async {
    final repository = FakeClubRepository(settings);
    await pumpPanel(tester, const Size(800, 1280), repository: repository);
    await openCategories(tester);
    await tester.tap(find.text('Add category'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(LabeledField, 'Name'), 'X');
    await olderAges(tester);
    await tapOk(tester);

    final saved = repository.savedCategories.single.last;
    expect((saved.minAge, saved.maxAge), (17, 17));
  });

  // GR-5: from-to steppers that push each other, the return leg and how many matches come out.
  for (final MapEntry(key: device, value: size) in sizes.entries) {
    testWidgets('the club sets the groups of a category on $device', (
      tester,
    ) async {
      final repository = FakeClubRepository(settings);
      await pumpPanel(tester, size, repository: repository);
      await openCategories(tester);
      await tester.tap(find.text('Add category'));
      await tester.pumpAndSettle();
      await tester.enterText(find.widgetWithText(LabeledField, 'Name'), 'U9');
      await olderAges(tester);
      await openFormat(tester);

      Future<void> tap(String tooltip) async {
        await tester.ensureVisible(find.byTooltip(tooltip));
        await tester.tap(find.byTooltip(tooltip));
        await tester.pumpAndSettle();
      }

      // A new category starts at 3 to 5 (Raul, 2026-11-30).
      expect(find.bySemanticsLabel('From 3'), findsOneWidget);
      await tap('From: one less');
      for (var i = 0; i < 3; i++) {
        await tap('To: one less');
      }
      // "To" came down to "From": both are 2 now.
      expect(find.bySemanticsLabel('From 2'), findsOneWidget);
      expect(find.bySemanticsLabel('To 2'), findsOneWidget);
      await tap('From: one more');
      for (var i = 0; i < 2; i++) {
        await tap('To: one more');
      }
      await tester.ensureVisible(find.text('Home and away'));
      await tester.tap(find.text('Home and away'));
      await tester.pumpAndSettle();
      expect(find.textContaining('of 5: 20.'), findsOneWidget);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

      await tapOk(tester);
      final json = repository.savedCategories.single.last.toJson();
      expect(json['minGroupSize'], 3);
      expect(json['maxGroupSize'], 5);
      expect(json['returnLeg'], true);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('the groups block fits a phone with text at 200 %', (
    tester,
  ) async {
    await pumpPanel(tester, const Size(360, 800));
    await openCategories(tester);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.tap(find.text('Add category'));
    await tester.pumpAndSettle();
    await openFormat(tester);
    await tester.scrollUntilVisible(
      find.byTooltip('To: one more'),
      200,
      scrollable: find
          .descendant(
            of: find.byType(ListView).last,
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.ensureVisible(find.byTooltip('To: one more'));
    await tester.pumpAndSettle();

    // A new category: groups of 3 to 5; the largest says how many matches.
    expect(find.textContaining('of 5: 10.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a return leg that cannot change says why', (tester) async {
    final repository = FakeClubRepository(settings)
      ..refuseWith = 409
      ..refuseCode = 'RETURN_LEG_IN_USE';
    await pumpPanel(tester, const Size(800, 1280), repository: repository);
    await openCategories(tester);
    await tester.tap(find.text('4-7'));
    await tester.pumpAndSettle();
    await openFormat(tester);
    await tester.ensureVisible(find.text('Home and away'));
    await tester.tap(find.text('Home and away'));
    await tapOk(tester);

    expect(
      find.text(
        'This category already has groups: its home and away cannot change.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('removing a category in use explains why', (tester) async {
    final repository = FakeClubRepository(settings)..refuseWith = 409;
    await pumpPanel(tester, const Size(800, 1280), repository: repository);
    await openCategories(tester);

    await tester.tap(find.text('15-16'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Remove the category'),
      200,
      scrollable: find
          .descendant(
            of: find.byType(ListView).last,
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.ensureVisible(find.text('Remove the category'));
    await tester.tap(find.text('Remove the category'));
    await tester.pumpAndSettle();

    expect(
      find.text('A category with groups or teams can only change its name.'),
      findsOneWidget,
    );
    // Still on the category: back on the list it is there.
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.textContaining('· Teams of 2 or 3'), findsOneWidget);
  });

  testWidgets('a team member shows their team in the scores', (tester) async {
    await pumpPanel(
      tester,
      const Size(800, 1280),
      scores: [
        const StandingRow(
          position: 4,
          participantId: 'teen',
          firstName: 'Teo',
          lastName: 'Test',
          age: 15,
          categoryId: 'c3',
          categoryName: '15-16',
          attendancePoints: 10,
          matchPoints: 0,
          total: 10,
          matches: 3,
          teamNumber: 2,
        ),
      ],
    );
    await tester.tap(find.text('Results').last);
    await tester.pumpAndSettle();

    expect(find.textContaining('Team 2'), findsOneWidget);
  });

  test('age counts whole years up to the day before the birthday', () {
    final birth = DateTime(2019, 11, 14);
    expect(ageOn(birth, DateTime(2026, 11, 13)), 6);
    expect(ageOn(birth, DateTime(2026, 11, 14)), 7);
    expect(ageOn(DateTime(2008, 12, 1), DateTime(2026, 11, 14)), 17);
  });

  for (final MapEntry(key: device, value: size) in sizes.entries) {
    testWidgets(
      'the whole event downloads as a zip with the server name on $device',
      (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final server = _FileServer();
        final saved = <(String, String)>[];
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              clubRepositoryProvider.overrideWithValue(
                ClubRepository(Dio()..httpClientAdapter = server),
              ),
              saveFileProvider.overrideWithValue(
                (name, bytes, mimeType) async => saved.add((name, mimeType)),
              ),
            ],
            child: MaterialApp(
              builder: (_, child) => ToastHost(child: child!),
              theme: lightTheme(),
              localizationsDelegates: const [
                AppLocalizations.delegate,
                ...coreLocalizationsDelegates,
              ],
              supportedLocales: AppLocalizations.supportedLocales,
              home: const Scaffold(
                body: SingleChildScrollView(
                  child: DownloadsSection(eventId: 'e1'),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('The whole event (.zip)'));
        await tester.pumpAndSettle();

        expect(server.paths, contains('/api/v1/events/e1/export/full'));
        expect(saved, [('fase-1-2026-11-14.zip', 'application/zip')]);
      },
    );
  }

  Future<_FileServer> openImport(
    WidgetTester tester,
    _FileServer server,
  ) async {
    tester.view.physicalSize = sizes['tablet']!;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          clubRepositoryProvider.overrideWithValue(
            ClubRepository(Dio()..httpClientAdapter = server),
          ),
          pickFilesProvider.overrideWithValue(
            ({required accept, required multiple}) async => [
              const PickedFile(name: 'fase-1.zip', bytes: [80, 75, 3, 4]),
            ],
          ),
        ],
        child: MaterialApp(
          builder: (_, child) => ToastHost(child: child!),
          theme: lightTheme(),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...coreLocalizationsDelegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(
            body: SingleChildScrollView(child: DownloadsSection(eventId: 'e1')),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Import results from the sports hall'));
    await tester.pumpAndSettle();
    return server;
  }

  testWidgets('the hall results are counted, confirmed and then imported', (
    tester,
  ) async {
    final server = await openImport(tester, _FileServer());

    expect(server.imports, [true]);
    expect(find.textContaining('3 groups, 18 matches'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Import'));
    await tester.pumpAndSettle();

    expect(server.imports, [true, false]);
    expect(find.text('Results imported.'), findsOneWidget);
  });

  testWidgets('results into an event with its own groups are refused', (
    tester,
  ) async {
    await openImport(tester, _FileServer()..importStatus = 409);

    expect(find.byType(AlertDialog), findsNothing);
    expect(
      find.textContaining('already has groups of its own'),
      findsOneWidget,
    );
  });

  for (final MapEntry(key: device, value: size) in sizes.entries) {
    testWidgets('«Tapices» is a row a mat on $device', (tester) async {
      await pumpPanel(tester, size, at: '/events/e1/club/settings/mats');

      expect(find.text('4-7, 8-11 · 2 groups · playing'), findsOneWidget);
      expect(find.text('No groups'), findsOneWidget);
      expect(find.text('In use'), findsNWidgets(2));
      // The account under the name the club gave.
      expect(find.text('Juan Pérez'), findsOneWidget);
      expect(find.text('arbitro1'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('a person\'s page is titled with their name, or account', (
    tester,
  ) async {
    await pumpPanel(
      tester,
      sizes['phone']!,
      at: '/events/e1/club/settings/staff/r1',
    );
    expect(find.widgetWithText(AppBar, 'Juan Pérez'), findsOneWidget);

    router.go('/events/e1/club/settings/staff/h1');
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'ayudante1'), findsOneWidget);

    router.go('/events/e1/club/settings/staff/new');
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'Add person'), findsOneWidget);
  });

  for (final MapEntry(key: device, value: size) in sizes.entries) {
    testWidgets('blocked, Ajustes only opens the downloads on $device', (
      tester,
    ) async {
      await pumpPanel(
        tester,
        size,
        me: blockedEvent(clubEvent()),
        at: '/events/e1/club/settings',
      );

      expect(find.textContaining('Event blocked.'), findsOneWidget);
      Iterable<SettingsTile> tiles() =>
          tester.widgetList<SettingsTile>(find.byType(SettingsTile));
      expect(tiles().first.onTap, isNull);
      await tester.scrollUntilVisible(
        find.byWidgetPredicate(
          (w) => w is SettingsTile && w.title == 'Downloads and copies',
        ),
        200,
        scrollable: find
            .ancestor(
              of: find.byType(SettingsTile).first,
              matching: find.byType(Scrollable),
            )
            .first,
      );
      expect(tiles().where((t) => t.onTap != null).map((t) => t.title), [
        'Downloads and copies',
      ]);
      expect(find.byIcon(Icons.save_outlined), findsNothing);

      // The results of the sports hall's server would change it.
      router.go('/events/e1/club/settings/downloads');
      await tester.pumpAndSettle();
      expect(find.text('Import results from the sports hall'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('blocked, nobody is registered on $device', (tester) async {
      const at = '/events/e1/club/participants';
      await pumpPanel(tester, size, at: at);
      expect(find.byIcon(Icons.person_add_alt), findsWidgets);
      await tester.pumpWidget(const SizedBox());

      await pumpPanel(tester, size, me: blockedEvent(clubEvent()), at: at);
      expect(find.textContaining('Event blocked.'), findsOneWidget);
      expect(find.byIcon(Icons.person_add_alt), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }
}

/// Answers any download with a small file named by Content-Disposition, like the API.
class _FileServer implements HttpClientAdapter {
  final paths = <String>[];

  /// The dryRun flag of each results import.
  final imports = <bool>[];
  int importStatus = 200;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (options.uri.path.endsWith('/import/results')) {
      imports.add(options.uri.queryParameters['dryRun'] == 'true');
      return ResponseBody.fromString(
        importStatus == 200
            ? '{"alreadyImported":false,"newParticipants":2,"newMats":0,'
                  '"newCategories":0,"newOrganizations":0,"teams":0,'
                  '"groups":3,"matches":18,"actions":240}'
            : '{"code":"RESULTS_CONFLICT"}',
        importStatus,
        headers: {
          'content-type': ['application/json'],
        },
      );
    }
    paths.add(options.uri.path);
    final name = options.uri.path.endsWith('/full')
        ? 'fase-1-2026-11-14.zip'
        : 'fase-1-2026-11-14.brackety';
    return ResponseBody.fromString(
      '{"schemaVersion":1}',
      200,
      headers: {
        'content-disposition': ['attachment; filename="$name"'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

/// Opens Lucia's entry (beside the list or on its own screen) and then its form.
Future<void> editLucia(WidgetTester tester) async {
  await tester.tap(find.text('Entries').last);
  await tester.pumpAndSettle();
  await tester.tap(find.text('Lucia Test'));
  await tester.pumpAndSettle();
  final edit = find.widgetWithText(OutlinedButton, 'Edit details');
  await tester.scrollUntilVisible(
    edit,
    200,
    scrollable: find.byType(Scrollable).last,
  );
  await tester.tap(edit);
  await tester.pumpAndSettle();
}

Future<void> nextStep(WidgetTester tester) async {
  await tester.tap(find.widgetWithText(FilledButton, 'Next'));
  await tester.pumpAndSettle();
}

/// Marks kept in memory, as accepted by the server.
class _MemoryDeliveries extends PodiumDeliveries {
  @override
  Map<String, bool> build() => const {};

  @override
  Future<bool> mark(String eventId, String groupId, bool delivered) async {
    state = {...state, '$eventId/$groupId': delivered};
    return true;
  }
}
