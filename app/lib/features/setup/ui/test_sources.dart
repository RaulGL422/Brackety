import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/event_category.dart';
import '../../events/data/event_test.dart';
import '../../events/data/my_event.dart';
import '../../events/data/test_plays.dart';
import '../../events/state/club_providers.dart';
import '../../events/state/events_providers.dart';
import '../../league/data/league_models.dart';
import '../../match/data/scoring.dart';

/// Where a new test starts: a sport's rules, blank, or copied from another event.
sealed class TestSource {}

class FromTests extends TestSource {
  FromTests(this.tests);
  final List<EventTest> tests;
}

class CopyFromEvent extends TestSource {}

/// A test with a sport's rules ([Sport.template]), named after it.
EventTest testFromSport(Sport sport, String language) {
  final t = sport.template!;
  return EventTest(
    name: sport.name(language),
    matchLength: Duration(seconds: t['matchSeconds'] as int),
    pointsLimit: t['pointsLimit'] as int,
    scoring: t['scoring'] as Map<String, dynamic>,
    minRestSeconds: t['minRestSeconds'] as int?,
  );
}

/// «Añadir prueba»: the sports with rules, those still without (Raul writes them), blank, or
/// copied from another event or phase.
Future<TestSource?> pickTestSource(
  BuildContext context, {
  required List<Sport> sports,
  required Map<String, dynamic> blankScoring,
}) => showModalBottomSheet<TestSource>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (context) {
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    return SafeArea(
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.only(bottom: AppSpacing.l),
        children: [
          ListTile(
            title: Text(
              l10n.setupTemplateTitle,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            subtitle: Text(l10n.setupTemplateHint),
          ),
          for (final s in sports)
            ListTile(
              leading: const Icon(Icons.sports_martial_arts),
              title: Text(s.name(language)),
              subtitle: Text(
                s.template == null
                    ? l10n.setupTemplateNoRules
                    : l10n.setupTemplateRules(
                        _length(s.template!['matchSeconds'] as int),
                        ((s.template!['scoring'] as Map)['actions'] as List)
                            .length,
                      ),
              ),
              enabled: s.template != null,
              onTap: () =>
                  Navigator.of(context)
                      .pop(FromTests([testFromSport(s, language)])),
            ),
          ListTile(
            leading: const Icon(Icons.content_copy),
            title: Text(l10n.setupCopyFrom),
            subtitle: Text(l10n.setupCopyFromHint),
            onTap: () => Navigator.of(context).pop(CopyFromEvent()),
          ),
          ListTile(
            leading: const Icon(Icons.add),
            title: Text(l10n.setupBlankTest),
            onTap: () => Navigator.of(context).pop(
              FromTests([
                EventTest(
                  name: '',
                  matchLength: const Duration(minutes: 2),
                  pointsLimit: 0,
                  scoring: {
                    ...blankScoring,
                    'actions': [
                      ScoringAction(
                        value: 1,
                        label: l10n.setupPointAction,
                      ).toJson(),
                    ],
                  },
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  },
);

String _length(int seconds) =>
    '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';

/// «Copiar de otro evento o fase»: the club's other events, then their tests. Each copy keeps
/// the categories of the same name that play it here, and their variants.
Future<List<EventTest>?> copyTests(
  BuildContext context, {
  required List<String> categories,
  String? exceptEventId,
}) => Navigator.of(context).push<List<EventTest>>(
  MaterialPageRoute(
    fullscreenDialog: true,
    builder: (_) =>
        _CopyScreen(categories: categories, exceptEventId: exceptEventId),
  ),
);

class _CopyScreen extends ConsumerStatefulWidget {
  const _CopyScreen({required this.categories, this.exceptEventId});

  final List<String> categories;
  final String? exceptEventId;

  @override
  ConsumerState<_CopyScreen> createState() => _CopyScreenState();
}

class _CopyScreenState extends ConsumerState<_CopyScreen> {
  String? _eventId;
  final _chosen = <int>{};

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final events = [
      for (final e in ref.watch(myEventsProvider).value ?? const <MyEvent>[])
        if (e.isClub && e.id != widget.exceptEventId) e,
    ];
    final settings = _eventId == null
        ? null
        : ref.watch(eventSettingsProvider(_eventId!));
    final tests = settings?.value == null
        ? null
        : testsWithPlays(settings!.value!);
    final names = {
      for (final c in settings?.value?.categories ?? const <EventCategory>[])
        c.id: c.name,
    };
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.setupCopyFrom),
        actions: [
          if (tests != null)
            TextButton(
              onPressed: _chosen.isEmpty
                  ? null
                  : () => Navigator.of(context).pop([
                      for (final i in _chosen.toList()..sort())
                        _copy(tests[i], names),
                    ]),
              child: Text(l10n.setupCopyAdd(_chosen.length)),
            ),
        ],
      ),
      body: tests == null
          ? ListView(
              children: [
                if (events.isEmpty)
                  ListTile(title: Text(l10n.setupCopyNoEvents)),
                for (final e in events)
                  ListTile(
                    title: Text(e.name),
                    subtitle: Text(e.leagueName),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => setState(() => _eventId = e.id),
                  ),
                if (settings?.isLoading ?? false)
                  const Padding(
                    padding: EdgeInsets.all(AppSpacing.l),
                    child: Center(child: CircularProgressIndicator()),
                  ),
              ],
            )
          : ListView(
              children: [
                if (tests.isEmpty) ListTile(title: Text(l10n.setupCopyNoTests)),
                for (final (i, t) in tests.indexed)
                  CheckboxListTile(
                    value: _chosen.contains(i),
                    title: Text(t.name),
                    subtitle: Text(
                      [
                        for (final p in t.plays ?? const <TestPlay>[])
                          names[p.category],
                      ].whereType<String>().join(', '),
                    ),
                    onChanged: (on) => setState(
                      () => on! ? _chosen.add(i) : _chosen.remove(i),
                    ),
                  ),
              ],
            ),
    );
  }

  /// A new test here: its categories by name, only those this event has.
  EventTest _copy(EventTest t, Map<String?, String> names) => EventTest(
    name: t.name,
    matchLength: t.matchLength,
    pointsLimit: t.pointsLimit,
    scoring: t.scoring,
    minRestSeconds: t.minRestSeconds,
    warningReasons: t.warningReasons,
    format: t.format,
    plays: [
      for (final p in t.plays ?? const <TestPlay>[])
        if (names[p.category] case final name?
            when widget.categories.contains(name))
          TestPlay(
            category: name,
            teamSize: p.teamSize,
            matchLength: p.matchLength,
            pointsLimit: p.pointsLimit,
            actions: p.actions,
          ),
    ],
  );
}
