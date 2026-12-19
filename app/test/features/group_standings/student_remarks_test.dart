import 'package:brackety/features/events/data/my_event.dart';
import 'package:brackety/features/events/state/events_providers.dart';
import 'package:brackety/features/group_standings/data/group_remark.dart';
import 'package:brackety/features/group_standings/data/group_standings.dart';
import 'package:brackety/features/match/data/mat_board.dart';
import 'package:brackety/features/offline/state/board_providers.dart';
import 'package:brackety/features/staff_event/ui/mat_standings.dart';
import 'package:brackety/l10n/gen/app_localizations.dart';
import 'package:brackety_core/brackety_core.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/offline_fakes.dart';

/// The server as the student's card sees it: one warning in a match, a note, and what was added.
class _Repository extends Fake implements GroupStandingsRepository {
  final added = <PendingRemark>[];
  var offline = false;

  @override
  Future<GroupStandings> load(GroupRef group) async => GroupStandings(
    groupNumber: 1,
    complete: false,
    awaitsMatManager: false,
    rows: [
      _row('lucia', 'Lucía García', 1, 3, 7, 0),
      _row('hugo', 'Hugo Martín', 2, 2, 5, 1 + added.length, note: true),
    ],
  );

  @override
  Future<GroupRemarks> remarks(GroupRef group) async => GroupRemarks(
    reasons: const ['Golpear', 'Pellizcar', 'Actitud violenta'],
    remarks: [
      for (final a in added)
        GroupRemark(
          id: a.id,
          competitorId: a.competitorId,
          kind: a.kind,
          text: a.text,
          by: 'arbitro1',
          at: DateTime.utc(2027, 3, 10, 10, 34),
        ),
      GroupRemark(
        id: 'n1',
        competitorId: 'hugo',
        kind: RemarkKind.note,
        text: 'Se va al baño',
        by: 'arbitro1',
        at: DateTime.utc(2027, 3, 10, 10, 5),
      ),
      const GroupRemark(
        competitorId: 'hugo',
        kind: RemarkKind.matchWarning,
        text: 'Pasar la línea del kombo',
        match: 3,
        test: 'El duelo (kombo)',
      ),
    ],
  );

  @override
  Future<GroupRemarks> addRemark(PendingRemark remark) async {
    if (offline) {
      throw DioException(
        requestOptions: RequestOptions(),
        type: DioExceptionType.connectionError,
      );
    }
    added.add(remark);
    return remarks((eventId: remark.eventId, groupId: remark.groupId));
  }
}

StandingsRow _row(
  String id,
  String name,
  int place,
  int wins,
  int points,
  int warnings, {
  bool note = false,
}) => StandingsRow(
  competitorId: id,
  name: name,
  wins: wins,
  points: points,
  warnings: warnings,
  offMatchWarnings: warnings > 1 ? warnings - 1 : 0,
  note: note,
  place: place,
  tied: false,
);

/// Warnings and notes away from any match, from «Clasificación» (Raul, 2026-12-18).
void main() {
  const sizes = {
    'phone': Size(360, 800),
    'tablet': Size(800, 1280),
    'desktop': Size(1440, 900),
  };

  Future<_Repository> open(
    WidgetTester tester, {
    Size size = const Size(1440, 900),
    bool dark = false,
    Set<EventPermission> permissions = const {EventPermission.ownMat},
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final repository = _Repository();
    const board = MatBoard(
      eventId: 'e1',
      matNumber: 1,
      groups: [
        BoardGroup(id: 'g1', number: 1, categoryName: '4-7 años', members: []),
      ],
      matches: [],
      recommendedMatchId: null,
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...quietQueueOverrides(),
          cachedBoardProvider.overrideWith((ref, matId) async => board),
          groupStandingsRepositoryProvider.overrideWithValue(repository),
          myPermissionsProvider.overrideWith((ref, eventId) => permissions),
        ],
        child: MaterialApp(
          theme: dark ? darkTheme() : lightTheme(),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...coreLocalizationsDelegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (_, child) => ToastHost(child: child!),
          home: const Scaffold(
            body: MatStandings(eventId: 'e1', matId: 'mat1'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return repository;
  }

  Future<void> openHugo(WidgetTester tester) async {
    await tester.tap(find.text('Hugo Martín'));
    await tester.pumpAndSettle();
  }

  for (final MapEntry(key: device, value: size) in sizes.entries) {
    testWidgets('a student opens with their warnings and notes on $device', (
      tester,
    ) async {
      await open(tester, size: size, dark: device == 'tablet');
      await openHugo(tester);

      expect(find.text('Give a warning'), findsOneWidget);
      expect(find.text('Add a note'), findsOneWidget);
      expect(find.text('Se va al baño'), findsOneWidget);
      expect(find.text('Warning · match 3 · El duelo (kombo)'), findsOneWidget);
      expect(find.text('removed from the match'), findsOneWidget);
      // Only the note is removed here; the match's warning is removed from the match.
      expect(find.text('Remove'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
    });
  }

  testWidgets('a warning picked from the list counts at once', (tester) async {
    final repository = await open(tester);
    await openHugo(tester);
    await tester.tap(find.text('Give a warning'));
    await tester.pumpAndSettle();

    expect(
      find.text("Hugo Martín's warnings in the group: 1 → 2."),
      findsOneWidget,
    );
    // Nothing picked: it asks for a reason and sends nothing.
    await tester.tap(find.widgetWithText(FilledButton, 'Give a warning'));
    await tester.pumpAndSettle();
    expect(find.text('Pick a reason or write another.'), findsOneWidget);
    expect(repository.added, isEmpty);

    await tester.tap(find.text('Actitud violenta'));
    await tester.tap(find.widgetWithText(FilledButton, 'Give a warning'));
    await tester.pumpAndSettle();

    expect(repository.added.single.kind, RemarkKind.warning);
    expect(repository.added.single.text, 'Actitud violenta');
    expect(repository.added.single.competitorId, 'hugo');
    expect(find.text('Warning given to Hugo Martín'), findsOneWidget);
    expect(find.text('Warning · away from matches'), findsOneWidget);
    expect(find.text('1 in matches · 1 away'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a note is written and saved', (tester) async {
    final repository = await open(tester, size: const Size(360, 800));
    await openHugo(tester);
    await tester.tap(find.text('Add a note'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Llega tarde al 7');
    await tester.tap(find.text('Save note'));
    await tester.pumpAndSettle();

    expect(repository.added.single.kind, RemarkKind.note);
    expect(repository.added.single.text, 'Llega tarde al 7');
    expect(find.text('Note saved'), findsOneWidget);
  });

  testWidgets('without the permission it is read only', (tester) async {
    await open(tester, permissions: const {EventPermission.podiums});
    await openHugo(tester);

    expect(find.textContaining('Read only.'), findsOneWidget);
    expect(find.text('Give a warning'), findsNothing);
    expect(find.text('Remove'), findsNothing);
  });

  testWidgets('without network the warning waits on the device', (
    tester,
  ) async {
    final repository = await open(tester);
    repository.offline = true;
    await openHugo(tester);
    await tester.tap(find.text('Give a warning'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Escrito a mano');
    await tester.tap(find.widgetWithText(FilledButton, 'Give a warning'));
    await tester.pumpAndSettle();

    expect(find.textContaining('No network.'), findsOneWidget);
    expect(find.text('Waiting to be sent'), findsOneWidget);
    expect(find.text('Escrito a mano'), findsOneWidget);
    expect(repository.added, isEmpty);
  });
}
