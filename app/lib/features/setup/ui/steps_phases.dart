import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/my_event.dart';
import '../../league/data/league_models.dart';
import '../../league/ui/phase_fields.dart';
import '../data/setup_draft.dart';
import 'setup_widgets.dart';

/// «Fases»: how many, the same sport or not, and what is known of each. Only the first is
/// created now; the others are prepared when their turn comes.
class PhasesStep extends StatefulWidget {
  const PhasesStep({
    super.key,
    required this.draft,
    required this.sports,
    required this.changed,
  });

  final SetupDraft draft;
  final List<Sport> sports;
  final VoidCallback changed;

  @override
  State<PhasesStep> createState() => _PhasesStepState();
}

class _PhasesStepState extends State<PhasesStep> {
  SetupDraft get d => widget.draft;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _fit(AppLocalizations.of(context));
  }

  /// One planned entry for each phase after the first.
  void _fit(AppLocalizations l10n) {
    final byNumber = {for (final p in d.phases) p.number: p};
    d.phases = [
      for (var n = 2; n <= d.plannedPhases; n++)
        byNumber[n] ?? PlannedPhase(number: n, name: l10n.setupPhaseN(n)),
    ];
  }

  void _set(VoidCallback change) {
    setState(change);
    widget.changed();
  }

  void _replace(PlannedPhase p) => _set(
    () => d.phases = [for (final x in d.phases) x.number == p.number ? p : x],
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        StepHeading(title: l10n.setupPhasesTitle, hint: l10n.setupPhasesHint),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          value: d.sameSport,
          title: Text(l10n.setupSameSport),
          onChanged: (v) => _set(() => d.sameSport = v),
        ),
        SportField(
          sports: widget.sports,
          value: d.discipline,
          label: d.sameSport ? l10n.setupSport : l10n.setupFirstPhaseSport,
          onChanged: (v) => _set(() => d.discipline = v),
        ),
        const SizedBox(height: AppSpacing.l),
        numberStepper(
          context,
          label: l10n.setupPhaseCount,
          value: d.plannedPhases,
          min: 1,
          max: 20,
          onChanged: (v) => _set(() {
            d.plannedPhases = v;
            _fit(l10n);
          }),
        ),
        const SizedBox(height: AppSpacing.l),
        _first(l10n),
        for (final p in d.phases)
          PlannedPhaseCard(
            key: ValueKey(p.number),
            phase: p,
            sports: d.sameSport ? null : widget.sports,
            onChanged: _replace,
          ),
      ],
    );
  }

  /// The phase created now.
  Widget _first(AppLocalizations l10n) => SetupSection(
    title: l10n.setupPhaseN(1),
    children: [
      DateButton(
        label: l10n.setupDate,
        value: d.date,
        onChanged: (v) => _set(() => d.date = v),
      ),
      const SizedBox(height: AppSpacing.m),
      PlaceField(
        value: d.place,
        onChanged: (v) {
          d.place = v;
          widget.changed();
        },
      ),
      const SizedBox(height: AppSpacing.m),
      Text(l10n.setupMatsLabel),
      const SizedBox(height: AppSpacing.xs),
      MatsChooser(value: d.mats, onChanged: (v) => _set(() => d.mats = v)),
    ],
  );
}
