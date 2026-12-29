import 'package:brackety/features/club/ui/live_mat_ties.dart';
import 'package:brackety/features/events/data/my_event.dart';
import 'package:brackety/features/events/state/events_providers.dart';
import 'package:brackety/features/group_standings/data/group_result.dart';
import 'package:brackety/features/group_standings/data/group_standings.dart';
import 'package:brackety/features/group_standings/state/group_standings_providers.dart';
import 'package:brackety/l10n/gen/app_localizations.dart';
import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/fakes.dart';

/// The club sees, and settles, a tie that waits on the mat's card in «Directo» (Raul, 2026-12-09).
void main() {
  ResultRow row(String name) => ResultRow(
    competitorId: name,
    name: name,
    position: 2,
    place: 2,
    tied: true,
  );
  GroupResult group(int mat, PendingTie? pending) => GroupResult(
    groupId: 'g$mat',
    categoryId: 'c1',
    categoryName: '4-7 años',
    groupNumber: 2,
    matNumber: mat,
    state: GroupState.done,
    played: 1,
    matches: 1,
    pendingTie: pending,
    rows: [row('Martina Díaz Gómez'), row('Pablo Ruiz Moreno')],
  );

  Future<void> open(
    WidgetTester tester,
    List<GroupResult> groups, {
    MyEvent? me,
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          myEventsProvider.overrideWith((ref) async => [me ?? clubEvent()]),
          groupResultsProvider.overrideWith((ref, eventId) async => groups),
        ],
        child: MaterialApp(
          theme: lightTheme(),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...coreLocalizationsDelegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Consumer(
              builder: (context, ref, _) => ListView(
                children: [
                  for (final g in ref.watch(
                    liveTiesProvider((eventId: 'e1', mat: 1)),
                  ))
                    LiveTieAlert(eventId: 'e1', group: g),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('only the ties of this mat that wait', (tester) async {
    await open(tester, [
      group(1, PendingTie.decide),
      group(2, PendingTie.decide),
      group(1, PendingTie.matchRunning),
    ]);

    expect(find.text('Group 2, 4-7 años: place 2 is not settled.'), findsOne);
    await tester.tap(find.text('Decide now'));
    await tester.pumpAndSettle();
    expect(find.text('Tie in group 2'), findsOneWidget);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
  });

  testWidgets('in a blocked event the tie is seen but not settled', (
    tester,
  ) async {
    await open(tester, [
      group(1, PendingTie.decide),
    ], me: blockedEvent(clubEvent()));

    expect(find.text('Group 2, 4-7 años: place 2 is not settled.'), findsOne);
    expect(find.text('Decide now'), findsNothing);
  });

  testWidgets('nothing when no tie waits', (tester) async {
    await open(tester, [group(1, null)]);

    expect(find.text('Decide now'), findsNothing);
  });
}
