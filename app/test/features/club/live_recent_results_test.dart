import 'package:brackety/features/club/ui/live_recent_results.dart';
import 'package:brackety/features/events/data/mat_overview.dart';
import 'package:brackety/features/match/data/match_view.dart' show EndReason;
import 'package:brackety/features/match/ui/winner_tag.dart';
import 'package:brackety/l10n/gen/app_localizations.dart';
import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

/// «Últimos resultados» in Directo: five at first, «Ver más» adds five; «Gana» beside the winner.
void main() {
  MatResult result(
    int i, {
    int red = 2,
    int blue = 0,
    CompetitorSide? winner = CompetitorSide.red,
    EndReason? endReason = EndReason.points,
    CompetitorSide? disqualified,
  }) => MatResult(
    matchId: 'match-$i',
    match: MatMatch(
      red: 'Rojo $i',
      blue: 'Azul $i',
      redScore: red,
      blueScore: blue,
      group: 1,
      category: '4-7 años',
    ),
    winner: winner,
    endReason: endReason,
    disqualified: disqualified,
    finishedAt: DateTime(2026, 12, 20, 18, i),
    length: const Duration(seconds: 90),
  );

  MatOverview mat(int results, {int number = 1, List<MatResult>? recent}) =>
      MatOverview(
        id: 'm$number',
        number: number,
        groups: 1,
        pendingMatches: 0,
        matchInProgress: false,
        remaining: Duration.zero,
        estimatedEnd: DateTime(2026, 12, 20, 19),
        matchesInReview: 0,
        played: results,
        total: results,
        timeline: const [],
        recent: recent ?? [for (var i = 0; i < results; i++) result(i)],
      );

  Future<void> pump(
    WidgetTester tester,
    int results, {
    List<MatOverview>? mats,
  }) => tester.pumpWidget(
    MaterialApp(
      locale: const Locale('es'),
      theme: lightTheme(),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...coreLocalizationsDelegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: SingleChildScrollView(
          child: RecentResults(mats: mats ?? [mat(results)]),
        ),
      ),
    ),
  );

  testWidgets('five newest first, then «Ver más» shows the rest', (
    tester,
  ) async {
    await pump(tester, 7);
    expect(find.byType(ResultLine, skipOffstage: false), findsNWidgets(10));
    expect(find.text('Rojo 6'), findsOneWidget);
    expect(find.text('Rojo 1'), findsNothing);

    await tester.ensureVisible(find.text('Ver más (quedan 2)'));
    await tester.tap(find.text('Ver más (quedan 2)'));
    await tester.pump();
    expect(find.byType(ResultLine, skipOffstage: false), findsNWidgets(14));
    expect(find.textContaining('Ver más'), findsNothing);
  });

  testWidgets('five or fewer: no «Ver más»', (tester) async {
    await pump(tester, 5);
    expect(find.byType(ResultLine, skipOffstage: false), findsNWidgets(10));
    expect(find.textContaining('Ver más'), findsNothing);
  });

  testWidgets('tapping a result opens its match', (tester) async {
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => Scaffold(
            body: SingleChildScrollView(child: RecentResults(mats: [mat(2)])),
          ),
        ),
        GoRoute(
          path: '/club/matches/:matchId',
          builder: (_, state) =>
              Text('Combate ${state.pathParameters['matchId']}'),
        ),
      ],
    );
    await tester.pumpWidget(
      MaterialApp.router(
        locale: const Locale('es'),
        theme: lightTheme(),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...coreLocalizationsDelegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    );
    await tester.tap(find.text('Rojo 1'));
    await tester.pumpAndSettle();
    expect(find.text('Combate match-1'), findsOneWidget);
  });

  testWidgets('a disqualified side with more points still loses', (
    tester,
  ) async {
    await pump(
      tester,
      0,
      mats: [
        mat(
          1,
          recent: [
            result(
              0,
              red: 4,
              blue: 6,
              endReason: EndReason.disqualification,
              disqualified: CompetitorSide.blue,
            ),
          ],
        ),
      ],
    );
    final winner = tester.widget<ResultLine>(
      find.widgetWithText(ResultLine, 'Rojo 0'),
    );
    expect(winner.winner, isTrue);
    expect(find.text('Descalificación'), findsOneWidget);
    expect(find.textContaining('Descalificación de Azul 0'), findsOneWidget);
  });

  testWidgets('a tie the mat manager decided says so', (tester) async {
    await pump(
      tester,
      0,
      mats: [
        mat(
          1,
          recent: [
            result(
              0,
              red: 0,
              blue: 0,
              winner: CompetitorSide.blue,
              endReason: EndReason.matManager,
            ),
          ],
        ),
      ],
    );
    expect(find.text('Decidió el encargado'), findsOneWidget);
    expect(find.text('Gana'), findsOneWidget);
  });

  testWidgets('the mat filter shows only that mat', (tester) async {
    await pump(
      tester,
      0,
      mats: [
        mat(1, recent: [result(1)]),
        mat(2, number: 2, recent: [result(2)]),
      ],
    );
    expect(find.text('Rojo 1'), findsOneWidget);
    expect(find.text('Rojo 2'), findsOneWidget);
    await tester.tap(find.widgetWithText(ChoiceChip, 'Tapiz 2'));
    await tester.pump();
    expect(find.text('Rojo 1'), findsNothing);
    expect(find.text('Rojo 2'), findsOneWidget);
  });
}
