import 'dart:async';

import 'package:brackety/features/club/ui/live_mat_card.dart';
import 'package:brackety/features/club/ui/live_mat_ties.dart';
import 'package:brackety/features/events/data/mat_overview.dart';
import 'package:brackety/features/events/data/my_event.dart';
import 'package:brackety/features/events/state/events_providers.dart';
import 'package:brackety/features/group_standings/data/group_result.dart';
import 'package:brackety/features/group_standings/data/group_standings.dart';
import 'package:brackety/l10n/gen/app_localizations.dart';
import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// «Directo»'s mat card: each value under «Ahora», «Después» or «Todo el tapiz», said once.
void main() {
  const sizes = {
    'phone': Size(360, 800),
    'tablet': Size(800, 1280),
    'desktop': Size(1440, 900),
  };
  final at = DateTime(2026, 12, 20, 19);

  MatMatch match(String red, String blue, int group, {DateTime? startedAt}) =>
      MatMatch(
        red: red,
        blue: blue,
        redScore: 0,
        blueScore: 0,
        group: group,
        category: '4-7 años',
        startedAt: startedAt,
      );

  MatOverview mat({
    MatMatch? current,
    MatMatch? next,
    String? matManager = 'arbitro1',
    int played = 21,
    int total = 36,
    int inReview = 0,
    List<MatResult> recent = const [],
  }) => MatOverview(
    id: 'm1',
    number: 1,
    groups: 2,
    pendingMatches: total - played,
    matchInProgress: current != null && inReview == 0,
    remaining: const Duration(minutes: 25),
    estimatedEnd: at.add(const Duration(minutes: 25)),
    matManager: matManager,
    matchesInReview: inReview,
    current: current,
    next: next,
    played: played,
    total: total,
    recent: recent,
    timeline: [
      Stretch(
        group: 1,
        category: '4-7 años',
        from: at,
        to: at.add(const Duration(minutes: 30)),
        state: StretchState.live,
        played: 12,
        matches: 18,
      ),
    ],
  );

  Future<void> pump(
    WidgetTester tester,
    MatOverview mat, {
    Size size = const Size(1440, 900),
    bool withForecast = false,
    List<GroupResult> ties = const [],
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          myEventProvider.overrideWith(
            (ref, id) => Completer<MyEvent>().future,
          ),
          liveTiesProvider.overrideWith((ref, at) => ties),
        ],
        child: MaterialApp(
          locale: const Locale('es'),
          theme: lightTheme(),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...coreLocalizationsDelegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: SingleChildScrollView(
              child: LiveMatCard(
                eventId: 'e1',
                mat: mat,
                withForecast: withForecast,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('under way: now, the next match with its own group and the mat', (
    tester,
  ) async {
    await pump(
      tester,
      mat(
        current: match('Martina', 'Pablo', 2, startedAt: at),
        next: match('Mateo', 'Lucas', 1),
      ),
    );
    expect(find.text('Ahora'), findsOneWidget);
    expect(find.text('Grupo 2, 4-7 años'), findsOneWidget);
    expect(find.text('Empezó a las 19:00'), findsOneWidget);
    expect(find.text('Después'), findsOneWidget);
    expect(find.text('Grupo 1, 4-7 años'), findsOneWidget);
    expect(find.text('21 de 36 combates'), findsOneWidget);
    expect(find.text('Termina hacia las 19:25'), findsOneWidget);
    expect(find.text('Encargado: arbitro1'), findsOneWidget);
    expect(find.text('12 de 18'), findsNothing);
  });

  testWidgets('on a phone the mat lists each group', (tester) async {
    await pump(tester, mat(), size: sizes['phone']!, withForecast: true);
    expect(find.text('12 de 18'), findsOneWidget);
  });

  testWidgets('in review: the warning and its button, no score', (
    tester,
  ) async {
    await pump(
      tester,
      mat(current: match('Hugo', 'Alba', 5), inReview: 1, played: 0, total: 6),
    );
    expect(find.text('Parado: revisar'), findsOneWidget);
    expect(find.text('Revisar resultado'), findsOneWidget);
    expect(find.text('Hugo contra Alba, Grupo 5, 4-7 años'), findsOneWidget);
    expect(find.text('Hugo'), findsNothing);
  });

  testWidgets('a tie that waits colours the head and comes first', (
    tester,
  ) async {
    ResultRow row(String name) => ResultRow(
      competitorId: name,
      name: name,
      position: 1,
      place: 1,
      tied: true,
    );
    await pump(
      tester,
      mat(played: 24, total: 24),
      ties: [
        GroupResult(
          groupId: 'g3',
          categoryId: 'c1',
          categoryName: '8-10 años',
          groupNumber: 3,
          matNumber: 1,
          state: GroupState.done,
          played: 6,
          matches: 6,
          pendingTie: PendingTie.decide,
          rows: [row('Lucía'), row('Leo')],
        ),
      ],
    );
    expect(find.text('Empate por decidir'), findsNWidgets(2));
    expect(find.text('Acabado'), findsNothing);
    expect(
      find.text('Grupo 3, 8-10 años: el 1.º puesto está sin decidir.'),
      findsOne,
    );
    expect(find.text('Decidir ahora'), findsOneWidget);
  });

  testWidgets('finished: how many and the last one, nothing queued', (
    tester,
  ) async {
    await pump(
      tester,
      mat(
        played: 24,
        total: 24,
        recent: [
          MatResult(
            match: match('A', 'B', 3),
            finishedAt: DateTime(2026, 12, 20, 18, 48),
            length: const Duration(seconds: 90),
          ),
        ],
      ),
    );
    expect(find.text('Acabado'), findsOneWidget);
    expect(find.text('Ha terminado sus 24 combates.'), findsOneWidget);
    expect(find.text('Último a las 18:48'), findsOneWidget);
    expect(find.text('Después'), findsNothing);
    expect(find.textContaining('Termina hacia'), findsNothing);
  });

  testWidgets('idle and without a mat manager say why there is no match', (
    tester,
  ) async {
    await pump(tester, mat(next: match('Lucía', 'Hugo', 6)));
    expect(
      find.text(
        'Sin combate. Esperando a que el encargado empiece el siguiente.',
      ),
      findsOneWidget,
    );
    await pump(tester, mat(matManager: null));
    expect(
      find.text('Nadie puede arbitrar aquí hasta que le asignes un encargado.'),
      findsOneWidget,
    );
    expect(find.textContaining('Encargado:'), findsNothing);
  });

  testWidgets('text at 200 % on a phone does not overflow', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pump(
      tester,
      mat(
        current: match(
          'Martina Díaz Gómez',
          'Pablo Ruiz Moreno',
          2,
          startedAt: at,
        ),
        next: match('Mateo Ruiz García', 'Pablo Ruiz Moreno', 1),
      ),
      size: sizes['phone']!,
      withForecast: true,
    );
    expect(tester.takeException(), isNull);
  });

  for (final MapEntry(key: name, value: size) in sizes.entries) {
    testWidgets('meets the accessibility guidelines on $name', (tester) async {
      final handle = tester.ensureSemantics();
      await pump(
        tester,
        mat(
          current: match('Martina', 'Pablo', 2, startedAt: at),
          next: match('Mateo', 'Lucas', 1),
        ),
        size: size,
        withForecast: name == 'phone',
      );
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      handle.dispose();
    });
  }
}
