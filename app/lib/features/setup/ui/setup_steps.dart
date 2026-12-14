import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../league/data/league_models.dart';
import '../data/setup_draft.dart';
import 'step_review.dart';
import 'steps_categories.dart';
import 'steps_event.dart';
import 'steps_mats.dart';
import 'steps_phases.dart';
import 'steps_prepare.dart';
import 'steps_team.dart';
import 'steps_tests.dart';

String stepName(AppLocalizations l10n, SetupStep step) => switch (step) {
  SetupStep.kind => l10n.setupStepKind,
  SetupStep.event => l10n.setupStepEvent,
  SetupStep.phases => l10n.setupPhasesTitle,
  SetupStep.categories => l10n.setupCategoriesTitle,
  SetupStep.tests => l10n.setupTestsTitle,
  SetupStep.team => l10n.setupTeamTitle,
  SetupStep.mats => l10n.setupMatsManagersTitle,
  SetupStep.carry => l10n.setupCarryTitle,
  SetupStep.entries => l10n.setupEntriesTitle,
  SetupStep.review => l10n.setupReviewTitle,
};

/// The open step's content.
class SetupStepBody extends StatelessWidget {
  const SetupStepBody({
    super.key,
    required this.step,
    required this.draft,
    required this.sports,
    required this.changed,
    required this.onKind,
    required this.goTo,
    required this.phaseCategories,
    this.previous = const PreviousMats([], []),
    this.phaseNumber,
    this.error,
  });

  final SetupStep step;
  final SetupDraft draft;
  final List<Sport> sports;
  final VoidCallback changed;
  final ValueChanged<SetupMode> onKind;
  final ValueChanged<SetupStep> goTo;
  final List<String> phaseCategories;
  final PreviousMats previous;
  final int? phaseNumber;
  final String? error;

  @override
  Widget build(BuildContext context) => switch (step) {
    SetupStep.kind => KindStep(draft: draft, onKind: onKind),
    SetupStep.event => EventStep(
      key: ValueKey(draft.mode),
      draft: draft,
      sports: sports,
      changed: changed,
      phaseNumber: phaseNumber,
    ),
    SetupStep.phases => PhasesStep(
      draft: draft,
      sports: sports,
      changed: changed,
    ),
    SetupStep.categories => CategoriesStep(draft: draft, changed: changed),
    SetupStep.tests => TestsStep(
      draft: draft,
      sports: sports,
      changed: changed,
      phaseCategories: phaseCategories,
      fromEventId: draft.fromEventId,
    ),
    SetupStep.team => TeamStep(draft: draft, changed: changed),
    SetupStep.mats => MatsStep(
      draft: draft,
      previous: previous,
      changed: changed,
    ),
    SetupStep.carry => CarryStep(draft: draft, changed: changed),
    SetupStep.entries => EntriesStep(
      draft: draft,
      fromEventId: draft.fromEventId!,
      changed: changed,
    ),
    SetupStep.review => ReviewStep(
      draft: draft,
      sports: sports,
      phaseCategories: phaseCategories,
      previous: previous,
      goTo: goTo,
      error: error,
    ),
  };
}

/// The steps down the side on a wide window: each one opens, the current one marked.
class SetupRail extends StatelessWidget {
  const SetupRail({
    super.key,
    required this.steps,
    required this.current,
    required this.onTap,
  });

  final List<SetupStep> steps;
  final int current;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      width: 240,
      child: ListView(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.l),
        children: [
          for (final (i, s) in steps.indexed)
            ListTile(
              selected: i == current,
              selectedTileColor: scheme.secondaryContainer,
              leading: CircleAvatar(
                radius: 14,
                backgroundColor: i < current
                    ? scheme.primary
                    : scheme.surfaceContainerHighest,
                foregroundColor: i < current
                    ? scheme.onPrimary
                    : scheme.onSurface,
                child: i < current
                    ? const Icon(Icons.check, size: 16)
                    : Text('${i + 1}'),
              ),
              title: Text(stepName(l10n, s)),
              onTap: () => onTap(i),
            ),
        ],
      ),
    );
  }
}

/// The step and how far along, above the content on a narrow window.
class CompactProgress extends StatelessWidget {
  const CompactProgress({
    super.key,
    required this.steps,
    required this.current,
  });

  final List<SetupStep> steps;
  final int current;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.l,
        AppSpacing.s,
        AppSpacing.l,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.setupStepOf(
              current + 1,
              steps.length,
              stepName(l10n, steps[current]),
            ),
            style: Theme.of(context).textTheme.labelLarge,
          ),
          const SizedBox(height: AppSpacing.xs),
          LinearProgressIndicator(value: (current + 1) / steps.length),
        ],
      ),
    );
  }
}
