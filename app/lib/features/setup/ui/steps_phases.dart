import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/my_event.dart';
import '../../league/data/league_models.dart';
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
    () => d.phases = [
      for (final x in d.phases) x.number == p.number ? p : x,
    ],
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
        SetupSection(
          title: l10n.setupPhaseN(1),
          children: [
            DateButton(
              label: l10n.setupDate,
              value: d.date,
              onChanged: (v) => _set(() => d.date = v),
            ),
            const SizedBox(height: AppSpacing.m),
            _PlaceField(
              value: d.place,
              onChanged: (v) {
                d.place = v;
                widget.changed();
              },
            ),
            const SizedBox(height: AppSpacing.m),
            Text(l10n.setupMatsLabel),
            const SizedBox(height: AppSpacing.xs),
            MatsChooser(
              value: d.mats,
              onChanged: (v) => _set(() => d.mats = v),
            ),
          ],
        ),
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
}

class _PlaceField extends StatefulWidget {
  const _PlaceField({required this.value, required this.onChanged});

  final String value;
  final ValueChanged<String> onChanged;

  @override
  State<_PlaceField> createState() => _PlaceFieldState();
}

class _PlaceFieldState extends State<_PlaceField> {
  late final _controller = TextEditingController(text: widget.value);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return TextField(
      controller: _controller,
      maxLength: 120,
      decoration: InputDecoration(
        labelText: l10n.setupPlace,
        helperText: l10n.setupOptional,
      ),
      onChanged: widget.onChanged,
    );
  }
}

/// A phase to prepare later: its name and, if known, sport, date, place and mats. Also in the
/// league's panel, to change what is planned.
class PlannedPhaseCard extends StatefulWidget {
  const PlannedPhaseCard({
    super.key,
    required this.phase,
    required this.sports,
    required this.onChanged,
  });

  final PlannedPhase phase;

  /// Null when every phase has the league's sport.
  final List<Sport>? sports;
  final ValueChanged<PlannedPhase> onChanged;

  @override
  State<PlannedPhaseCard> createState() => _PlannedPhaseCardState();
}

class _PlannedPhaseCardState extends State<PlannedPhaseCard> {
  late final _name = TextEditingController(text: widget.phase.name);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  PlannedPhase _with({
    String? name,
    String? Function()? discipline,
    DateTime? Function()? date,
    String? Function()? place,
    int? Function()? mats,
  }) {
    final p = widget.phase;
    return PlannedPhase(
      number: p.number,
      name: name ?? p.name,
      discipline: discipline == null ? p.discipline : discipline(),
      date: date == null ? p.date : date(),
      place: place == null ? p.place : place(),
      mats: mats == null ? p.mats : mats(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = widget.phase;
    return SetupSection(
      title: l10n.setupPhaseN(p.number),
      children: [
        TextField(
          controller: _name,
          maxLength: 120,
          decoration: InputDecoration(labelText: l10n.setupPhaseName),
          onChanged: (v) => widget.onChanged(_with(name: v)),
        ),
        if (widget.sports != null) ...[
          SportField(
            sports: widget.sports!,
            value: p.discipline,
            playableOnly: false,
            onChanged: (v) => widget.onChanged(_with(discipline: () => v)),
          ),
          const SizedBox(height: AppSpacing.m),
        ],
        DateButton(
          label: l10n.setupDate,
          value: p.date,
          optional: true,
          onChanged: (v) => widget.onChanged(_with(date: () => v)),
        ),
        const SizedBox(height: AppSpacing.m),
        _PlaceField(
          value: p.place ?? '',
          onChanged: (v) =>
              widget.onChanged(_with(place: () => v.trim().isEmpty ? null : v)),
        ),
        const SizedBox(height: AppSpacing.m),
        Text(l10n.setupMatsLabel),
        const SizedBox(height: AppSpacing.xs),
        MatsChooser(
          value: p.mats,
          onChanged: (v) => widget.onChanged(_with(mats: () => v)),
        ),
      ],
    );
  }
}
