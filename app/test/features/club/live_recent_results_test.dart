import 'package:brackety/features/club/ui/live_recent_results.dart';
import 'package:brackety/features/events/data/mat_overview.dart';
import 'package:brackety/l10n/gen/app_localizations.dart';
import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

/// «Últimos resultados» in Directo: five at first, «Ver más» adds five.
void main() {
  MatOverview mat(int results) => MatOverview(
    id: 'm1',
    number: 1,
    groups: 1,
    pendingMatches: 0,
    matchInProgress: false,
    remaining: Duration.zero,
    estimatedEnd: DateTime(2026, 12, 20, 19),
    matchesInReview: 0,
    played: results,
    total: results,
    timeline: const [],
    recent: [
      for (var i = 0; i < results; i++)
        MatResult(
          matchId: 'match-$i',
          match: MatMatch(
            red: 'Rojo $i',
            blue: 'Azul $i',
            redScore: 2,
            blueScore: 0,
            group: 1,
            category: '4-7 años',
          ),
          winner: CompetitorSide.red,
          finishedAt: DateTime(2026, 12, 20, 18, i),
          length: const Duration(seconds: 90),
        ),
    ],
  );

  Future<void> pump(WidgetTester tester, int results) => tester.pumpWidget(
    MaterialApp(
      locale: const Locale('es'),
      theme: lightTheme(),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...coreLocalizationsDelegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: SingleChildScrollView(child: RecentResults(mats: [mat(results)])),
      ),
    ),
  );

  testWidgets('five newest first, then «Ver más» shows the rest', (
    tester,
  ) async {
    await pump(tester, 7);
    expect(find.byType(ListTile), findsNWidgets(5));
    expect(find.text('Rojo 6'), findsOneWidget);
    expect(find.text('Rojo 1'), findsNothing);

    await tester.tap(find.text('Ver más (quedan 2)'));
    await tester.pump();
    expect(find.byType(ListTile), findsNWidgets(7));
    expect(find.textContaining('Ver más'), findsNothing);
  });

  testWidgets('five or fewer: no «Ver más»', (tester) async {
    await pump(tester, 5);
    expect(find.byType(ListTile), findsNWidgets(5));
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
}
