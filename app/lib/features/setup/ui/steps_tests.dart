import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../club/ui/ordered_picker.dart';
import '../../club/ui/test_page.dart';
import '../../club/ui/test_plays_section.dart';
import '../../events/data/event_test.dart';
import '../../league/data/league_models.dart';
import '../../league/ui/phase_fields.dart';
import '../data/setup_draft.dart';
import 'setup_widgets.dart';
import 'test_sources.dart';

/// «Pruebas»: each test with its rules, how its categories compete and their variants; the
/// order each category plays them in; and whether helpers may use wildcards.
class TestsStep extends StatelessWidget {
  const TestsStep({
    super.key,
    required this.draft,
    required this.sports,
    required this.changed,
    this.phaseCategories = const [],
    this.fromEventId,
  });

  final SetupDraft draft;
  final List<Sport> sports;
  final VoidCallback changed;

  /// Preparing a phase: the categories of the phase it comes from.
  final List<String> phaseCategories;
  final String? fromEventId;

  List<String> get _categories => draft.categoryNames(phaseCategories);

  /// Without a listed sport, «Otro deporte»: a blank test still needs whole scoring rules.
  Sport? get _sport => sports
      .where((s) => s.code == (draft.discipline ?? otherSport))
      .firstOrNull;

  Future<EventTest?> _open(
    BuildContext context,
    EventTest initial,
    int? index,
  ) {
    final template = _sport?.template;
    return Navigator.of(context).push<EventTest>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => TestPage(
          initial: initial,
          eventId: '',
          eventRest: Duration(
            seconds: template?['minRestSeconds'] as int? ?? 30,
          ),
          eventReasons: [
            for (final r in template?['warningReasons'] as List? ?? const [])
              r as String,
          ],
          otherNames: [
            for (final (i, t) in draft.tests.indexed)
              if (i != index) t.name,
          ],
          categories: [for (final c in _categories) (key: c, label: c)],
        ),
      ),
    );
  }

  Future<void> _add(BuildContext context) async {
    final source = await pickTestSource(
      context,
      sports: sports,
      blankScoring:
          _sport?.template?['scoring'] as Map<String, dynamic>? ?? const {},
    );
    if (source == null || !context.mounted) return;
    final List<EventTest> picked = switch (source) {
      FromTests(:final tests) => tests,
      CopyFromEvent() =>
        await copyTests(
              context,
              categories: _categories,
              exceptEventId: fromEventId,
            ) ??
            const [],
    };
    if (picked.isEmpty || !context.mounted) return;
    if (source is CopyFromEvent) {
      draft.tests = [...draft.tests, ...picked];
      changed();
      return;
    }
    final initial = picked.single.withPlays(const TestFormat(), [
      for (final c in _categories) TestPlay(category: c),
    ]);
    final edited = await _open(context, initial, null);
    if (edited == null) return;
    draft.tests = [...draft.tests, edited];
    changed();
  }

  Future<void> _edit(BuildContext context, int index) async {
    final edited = await _open(context, draft.tests[index], index);
    if (edited == null) return;
    draft.tests = [
      for (final (i, t) in draft.tests.indexed) i == index ? edited : t,
    ];
    changed();
  }

  Future<void> _order(BuildContext context, String category) async {
    final l10n = AppLocalizations.of(context);
    final current = draft.testsOf(category);
    final picked = await pickInOrder<String>(
      context,
      title: l10n.testsPickTitle(category),
      items: current,
      selected: current,
      label: (t) => t,
    );
    if (picked == null) return;
    draft.order[category] = [
      ...picked,
      for (final t in current)
        if (!picked.contains(t)) t,
    ];
    changed();
  }

  String _summary(AppLocalizations l10n, EventTest t) => [
    formatTestLength(l10n, t.matchLength),
    if (t.pointsLimit > 0) l10n.testSummaryLimit(t.pointsLimit),
    l10n.testSummaryActions(t.actions.length),
    if (t.format?.teamSize case final size?) l10n.testTeamsOf(size),
  ].join(', ');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ordered = [
      for (final c in _categories)
        if (draft.testsOf(c).length > 1) c,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        StepHeading(title: l10n.setupTestsTitle, hint: l10n.setupTestsHint),
        if (draft.tests.isEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.l),
            child: Text(
              draft.mode == SetupMode.phase
                  ? l10n.setupTestsEmptyPhase
                  : l10n.setupTestsEmpty,
            ),
          ),
        for (final (i, t) in draft.tests.indexed) _card(context, l10n, i, t),
        const SizedBox(height: AppSpacing.s),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: FilledButton.icon(
            onPressed: () => _add(context),
            icon: const Icon(Icons.add),
            label: Text(l10n.setupTemplateTitle),
          ),
        ),
        if (ordered.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xl),
          _orderSection(context, l10n, ordered),
        ],
        if (draft.mode != SetupMode.phase)
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: draft.wildcards,
            title: Text(l10n.testWildcards),
            subtitle: Text(l10n.testWildcardsHint),
            onChanged: (v) {
              draft.wildcards = v;
              changed();
            },
          ),
      ],
    );
  }

  Widget _card(
    BuildContext context,
    AppLocalizations l10n,
    int i,
    EventTest t,
  ) => Card(
    margin: const EdgeInsets.only(bottom: AppSpacing.s),
    child: ListTile(
      title: Text(t.name),
      subtitle: Text(
        '${_summary(l10n, t)}\n${l10n.setupTestPlayedBy([for (final p in t.plays ?? const <TestPlay>[]) p.category].join(', '))}',
      ),
      isThreeLine: true,
      onTap: () => _edit(context, i),
      trailing: IconButton(
        tooltip: l10n.testRemove,
        icon: const Icon(Icons.delete_outline),
        onPressed: () {
          draft.tests = [...draft.tests]..removeAt(i);
          changed();
        },
      ),
    ),
  );

  Widget _orderSection(
    BuildContext context,
    AppLocalizations l10n,
    List<String> ordered,
  ) => SetupSection(
    title: l10n.setupOrderTitle,
    children: [
      for (final c in ordered)
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(c),
          subtitle: Text(draft.testsOf(c).join(' → ')),
          trailing: TextButton(
            onPressed: () => _order(context, c),
            child: Text(l10n.setupOrder),
          ),
        ),
    ],
  );
}
