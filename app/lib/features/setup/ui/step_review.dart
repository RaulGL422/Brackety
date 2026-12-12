import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../club/ui/podium_fields.dart';
import '../../league/data/league_models.dart';
import '../data/setup_draft.dart';
import 'setup_widgets.dart';

/// What still stops the assistant, each with the step where it is fixed.
List<({SetupStep step, String text})> setupProblems(
  AppLocalizations l10n,
  SetupDraft d,
  List<String> phaseCategories,
) => [
  if (d.name.trim().isEmpty)
    (step: SetupStep.event, text: l10n.setupProblemName),
  if (d.date == null)
    (
      step: d.mode == SetupMode.league ? SetupStep.phases : SetupStep.event,
      text: l10n.setupProblemDate,
    ),
  if (d.discipline == null)
    (
      step: d.mode == SetupMode.league ? SetupStep.phases : SetupStep.event,
      text: l10n.setupProblemSport,
    ),
  if (d.mode != SetupMode.phase && d.categories.isEmpty)
    (step: SetupStep.categories, text: l10n.setupProblemCategories),
  if (d.mode != SetupMode.phase && d.tests.isEmpty)
    (step: SetupStep.tests, text: l10n.setupProblemTests),
];

/// What does not stop it but the club should know.
List<({SetupStep step, String text})> setupWarnings(
  AppLocalizations l10n,
  SetupDraft d,
  List<String> phaseCategories,
) => [
  if (d.tests.isNotEmpty)
    for (final c in d.categoryNames(phaseCategories))
      if (d.testsOf(c).isEmpty)
        (step: SetupStep.tests, text: l10n.setupWarnCategoryWithoutTests(c)),
  for (final t in d.tests)
    if (t.plays?.isEmpty ?? true)
      (
        step: SetupStep.tests,
        text: l10n.setupWarnTestWithoutCategories(t.name),
      ),
  if (d.mode != SetupMode.phase && d.mats == null)
    (
      step: d.mode == SetupMode.league ? SetupStep.phases : SetupStep.event,
      text: l10n.setupWarnNoMats,
    ),
];

/// «Revisar»: everything at a glance, each line with «Cambiar».
class ReviewStep extends StatelessWidget {
  const ReviewStep({
    super.key,
    required this.draft,
    required this.sports,
    required this.phaseCategories,
    required this.goTo,
    this.error,
  });

  final SetupDraft draft;
  final List<Sport> sports;
  final List<String> phaseCategories;
  final ValueChanged<SetupStep> goTo;

  /// The last try failed: why, and that nothing was created.
  final String? error;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final language = Localizations.localeOf(context).languageCode;
    final d = draft;
    final sport = sports.where((s) => s.code == d.discipline).firstOrNull;
    final problems = setupProblems(l10n, d, phaseCategories);
    final warnings = setupWarnings(l10n, d, phaseCategories);
    Widget row(SetupStep step, String title, String value) => ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(title),
      subtitle: Text(value),
      trailing: TextButton(
        onPressed: () => goTo(step),
        child: Text(l10n.setupChange),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        StepHeading(title: l10n.setupReviewTitle, hint: l10n.setupReviewHint),
        if (error != null) _Notice(text: error!, problem: true),
        for (final p in problems)
          _Notice(text: p.text, problem: true, onTap: () => goTo(p.step)),
        for (final w in warnings)
          _Notice(text: w.text, onTap: () => goTo(w.step)),
        SetupSection(
          title: d.name.isEmpty ? l10n.setupNoName : d.name,
          children: [
            row(
              d.mode == SetupMode.league ? SetupStep.phases : SetupStep.event,
              l10n.setupDate,
              [
                d.date == null
                    ? l10n.setupNoDate
                    : DateFormat.yMMMMd(locale).format(d.date!),
                if (d.place.trim().isNotEmpty) d.place.trim(),
              ].join(' · '),
            ),
            row(
              d.mode == SetupMode.league ? SetupStep.phases : SetupStep.event,
              l10n.setupSport,
              sport?.name(language) ?? '—',
            ),
            if (d.mode == SetupMode.league)
              row(
                SetupStep.phases,
                l10n.setupPhasesTitle,
                l10n.setupReviewPhases(d.plannedPhases),
              ),
            if (d.mode != SetupMode.phase) ...[
              row(
                SetupStep.event,
                l10n.setupMedals,
                podiumSummary(l10n, d.podium),
              ),
              row(
                SetupStep.categories,
                l10n.setupCategoriesTitle,
                [for (final c in d.categories) c.name].join(', '),
              ),
            ],
            row(
              SetupStep.tests,
              l10n.setupTestsTitle,
              d.tests.isEmpty
                  ? '—'
                  : [for (final t in d.tests) t.name].join(', '),
            ),
            if (d.mode != SetupMode.phase)
              row(
                SetupStep.team,
                l10n.setupTeamTitle,
                d.staff.isEmpty
                    ? '—'
                    : [for (final p in d.staff) p.label].join(', '),
              ),
            if (d.mode == SetupMode.phase) ...[
              row(
                SetupStep.carry,
                l10n.setupCarryTitle,
                [
                  for (final e in SetupDraft.carryDefaults.keys)
                    if (d.carries(e)) _carryName(l10n, e),
                ].join(', '),
              ),
              row(SetupStep.entries, l10n.setupEntriesTitle, switch (d
                  .entries) {
                EntriesChoice.all => l10n.setupEntriesAllShort,
                EntriesChoice.some => l10n.setupEntriesChosen(d.chosen.length),
                EntriesChoice.none => l10n.setupEntriesNone,
              }),
            ],
          ],
        ),
      ],
    );
  }

  static String _carryName(AppLocalizations l10n, String key) => switch (key) {
    'staff' => l10n.setupCarryStaff,
    'mats' => l10n.setupCarryMats,
    'categories' => l10n.setupCarryCategories,
    'organizations' => l10n.setupCarryClubs,
    'measures' => l10n.setupCarryMeasures,
    _ => l10n.setupCarryTests,
  };
}

class _Notice extends StatelessWidget {
  const _Notice({required this.text, this.problem = false, this.onTap});

  final String text;
  final bool problem;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.s),
      color: problem ? scheme.errorContainer : scheme.surfaceContainerHigh,
      child: ListTile(
        leading: Icon(
          problem ? Icons.error_outline : Icons.info_outline,
          color: problem ? scheme.onErrorContainer : null,
        ),
        title: Text(
          text,
          style: TextStyle(color: problem ? scheme.onErrorContainer : null),
        ),
        trailing: onTap == null ? null : const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
