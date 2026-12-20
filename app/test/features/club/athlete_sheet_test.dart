import 'package:brackety/features/club/ui/club_page.dart';
import 'package:brackety/features/club/ui/participant_detail.dart';
import 'package:brackety/features/events/data/club_repository.dart';
import 'package:brackety/features/events/data/entrant_state.dart';
import 'package:brackety/features/events/data/measure_rules.dart';
import 'package:brackety/features/events/data/my_event.dart';
import 'package:brackety/features/events/data/participant.dart';
import 'package:brackety/features/events/data/participant_record.dart';
import 'package:brackety/features/events/data/standing_row.dart';
import 'package:brackety/features/events/state/club_providers.dart';
import 'package:brackety/features/events/state/events_providers.dart';
import 'package:brackety/features/group_standings/data/group_standings.dart';
import 'package:brackety/features/group_standings/data/podium.dart';
import 'package:brackety/features/group_standings/state/group_standings_providers.dart';
import 'package:brackety/features/match/data/mat_board.dart';
import 'package:brackety/l10n/gen/app_localizations.dart';
import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _Repository extends Fake implements ClubRepository {
  final marked = <(String, bool)>[];

  @override
  Future<void> markPaid(
    String eventId,
    String participantId,
    bool paid,
  ) async => marked.add((participantId, paid));
}

/// The athlete's sheet (docs/producto/ajustes-rediseno.md, sesión 4) and a club's page, at the
/// three sizes, with the Trofeo's names.
void main() {
  var entrants = <String, EntrantState>{};
  setUp(() => entrants = {});

  const sizes = {
    'phone': Size(360, 800),
    'tablet': Size(800, 1280),
    'desktop': Size(1440, 900),
  };

  final daniel = Participant(
    id: 'p1',
    firstName: 'Daniel',
    lastName: 'López',
    birthDate: DateTime(2017, 1, 30),
    guardianConsent: true,
    age: 9,
    categoryName: '8-10 años',
    organizationId: 'o1',
    organizationName: 'Club Budo Sur',
  );
  final paula = Participant(
    id: 'p2',
    firstName: 'Paula',
    lastName: 'Romero',
    birthDate: DateTime(2021, 9, 2),
    guardianConsent: false,
    age: 5,
    categoryName: '4-7 años',
    organizationId: 'o1',
    organizationName: 'Club Budo Sur',
  );

  const record = ParticipantRecord(
    standing: StandingRow(
      position: 2,
      participantId: 'p1',
      firstName: 'Daniel',
      lastName: 'López',
      age: 9,
      attendancePoints: 0,
      matchPoints: 20,
      total: 20,
      matches: 3,
    ),
    groupId: 'g2',
    matches: [
      RecordMatch(
        matchId: 'm1',
        matNumber: 2,
        groupNumber: 2,
        status: MatchStatus.finished,
        red: false,
        asGhost: false,
        rival: 'Hugo Martín',
        points: 6,
        rivalPoints: 4,
        warnings: 0,
        oneHandWarnings: 0,
        disqualified: true,
        rivalDisqualified: false,
        won: false,
        incidents: [
          Incident(
            kind: IncidentKind.disqualification,
            reason: 'Estrangulación',
            clock: Duration(seconds: 72),
            by: 'arbitro2',
          ),
        ],
      ),
    ],
    notes: [OffMatchWarning(groupNumber: 2, reason: 'Se va al baño')],
  );

  const standings = GroupStandings(
    groupNumber: 2,
    complete: true,
    awaitsMatManager: false,
    rows: [
      StandingsRow(
        competitorId: 'p3',
        name: 'Hugo Martín',
        wins: 3,
        points: 17,
        warnings: 0,
        place: 1,
        tied: false,
      ),
      StandingsRow(
        competitorId: 'p1',
        name: 'Daniel López',
        wins: 2,
        losses: 1,
        points: 20,
        warnings: 0,
        place: 2,
        tied: false,
      ),
    ],
  );

  Future<_Repository> open(WidgetTester tester, Size size, Widget body) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final repository = _Repository();
    final event = MyEvent(
      id: 'e1',
      name: 'XIV Trofeo de Navidad',
      date: DateTime(2026, 12, 20),
      roles: {EventRole.club},
      permissions: {...EventPermission.values},
      isCompetition: true,
      phaseState: PhaseState.inProgress,
      measures: const MeasureRules(),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          clubRepositoryProvider.overrideWithValue(repository),
          myEventsProvider.overrideWith((ref) async => [event]),
          participantsProvider.overrideWith((ref, _) async => [daniel, paula]),
          groupNumbersProvider.overrideWith((ref, _) async => {'p1': 2}),
          entrantStatesProvider.overrideWith((ref, _) async => entrants),
          participantRecordProvider.overrideWith(
            (ref, key) async => key.participantId == 'p1'
                ? record
                : const ParticipantRecord(
                    standing: StandingRow(
                      position: 1,
                      participantId: 'p2',
                      firstName: 'Paula',
                      lastName: 'Romero',
                      age: 5,
                      attendancePoints: 0,
                      matchPoints: 0,
                      total: 0,
                      matches: 0,
                    ),
                    matches: [],
                  ),
          ),
          groupStandingsProvider.overrideWith((ref, _) async => standings),
          podiumsProvider.overrideWith(
            (ref, _) async => [
              Podium(
                groupId: 'g2',
                groupNumber: 2,
                awaitsMatManager: false,
                places: const [],
                deliveredAt: DateTime(2026, 12, 20, 11, 52),
                deliveredBy: 'ayudante2',
              ),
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
          home: Scaffold(body: body),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return repository;
  }

  for (final MapEntry(key: device, value: size) in sizes.entries) {
    testWidgets('the sheet of someone who finished shows it all on $device', (
      tester,
    ) async {
      final repository = await open(
        tester,
        size,
        const ParticipantDetail(eventId: 'e1', participantId: 'p1'),
      );
      final sheet = find.byType(Scrollable).first;

      expect(find.text('Finished: 2 in the group'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Group 2 · finished 2 of 2'),
        200,
        scrollable: sheet,
      );
      // Wins and losses only: in a competition the points decide nothing.
      expect(find.text('2 won · 1 lost'), findsOneWidget);
      expect(find.text('Not needed (adult)'), findsNothing);
      await tester.scrollUntilVisible(
        find.text('Silver of group 2'),
        200,
        scrollable: sheet,
      );
      expect(find.text('Handed out at 11:52 by ayudante2'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Note · Se va al baño'),
        200,
        scrollable: sheet,
      );
      expect(find.textContaining('Estrangulación'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Matches (1)'),
        200,
        scrollable: sheet,
      );
      expect(find.text('See their matches'), findsNothing);

      await tester.scrollUntilVisible(
        find.text('Paid'),
        -200,
        scrollable: sheet,
      );
      await tester.tap(find.text('Paid'));
      await tester.pumpAndSettle();
      expect(repository.marked, [('p1', true)]);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a club shows its figures and who it entered on $device', (
      tester,
    ) async {
      await open(
        tester,
        size,
        SingleChildScrollView(
          child: ClubPage(
            eventId: 'e1',
            club: const Organization(id: 'o1', name: 'Club Budo Sur'),
            onEdit: () {},
          ),
        ),
      );

      expect(find.text('entered'), findsOneWidget);
      expect(find.text('Daniel López'), findsOneWidget);
      expect(find.text('8-10 años · Group 2'), findsOneWidget);
      expect(find.text('4-7 años · Not in a group'), findsOneWidget);
      // Paula's guardian has not agreed yet: one with a warning.
      expect(find.text('Guardian missing'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  for (final (stage, position, text) in [
    (EntrantStage.waiting, 0, 'waiting'),
    (EntrantStage.playing, 1, 'in place 1'),
    (EntrantStage.finished, 2, 'finished in place 2'),
  ]) {
    testWidgets('the club page says an entrant is ${stage.name}', (
      tester,
    ) async {
      entrants = {
        'p1': (stage: stage, position: position, disqualified: false),
      };
      await open(tester, sizes['phone']!, _clubPage());

      expect(find.text('8-10 años · Group 2 · $text'), findsOneWidget);
      // Who is in no group has no state.
      expect(find.text('4-7 años · Not in a group'), findsOneWidget);
      expect(find.text('Disqualified in a match'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('a disqualification is marked on the club page', (tester) async {
    entrants = {
      'p1': (stage: EntrantStage.playing, position: 3, disqualified: true),
    };
    await open(tester, sizes['phone']!, _clubPage());

    expect(find.text('Disqualified in a match'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

Widget _clubPage() => SingleChildScrollView(
  child: ClubPage(
    eventId: 'e1',
    club: const Organization(id: 'o1', name: 'Club Budo Sur'),
    onEdit: () {},
  ),
);
