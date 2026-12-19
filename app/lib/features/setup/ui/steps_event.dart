import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/more_options.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../club/ui/podium_fields.dart';
import '../../events/data/measure_rules.dart';
import '../../league/data/league_models.dart';
import '../../league/ui/phase_fields.dart';
import '../data/setup_draft.dart';
import '../data/setup_repository.dart';
import 'podium_sheet.dart';
import 'setup_widgets.dart';

/// «Tipo»: a league of several phases or a one-day tournament.
class KindStep extends StatelessWidget {
  const KindStep({super.key, required this.draft, required this.onKind});

  final SetupDraft draft;
  final ValueChanged<SetupMode> onKind;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    Widget choice(SetupMode mode, IconData icon, String title, String hint) {
      final selected = draft.mode == mode;
      final scheme = Theme.of(context).colorScheme;
      return Card(
        margin: const EdgeInsets.only(bottom: AppSpacing.m),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.l),
          side: BorderSide(
            color: selected ? scheme.primary : scheme.outlineVariant,
            width: selected ? 2 : 1,
          ),
        ),
        child: RadioListTile<SetupMode>(
          value: mode,
          // ignore: deprecated_member_use
          groupValue: draft.mode,
          // ignore: deprecated_member_use
          onChanged: (m) => onKind(m!),
          secondary: Icon(icon),
          title: Text(title, style: Theme.of(context).textTheme.titleMedium),
          subtitle: Text(hint),
          contentPadding: const EdgeInsets.all(AppSpacing.m),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        StepHeading(title: l10n.setupKindTitle, hint: l10n.setupKindHint),
        choice(
          SetupMode.league,
          Icons.timeline,
          l10n.newEventLeague,
          l10n.setupKindLeagueHint,
        ),
        choice(
          SetupMode.tournament,
          Icons.emoji_events_outlined,
          l10n.newEventTournament,
          l10n.newEventTournamentHint,
        ),
      ],
    );
  }
}

/// «La liga», «El torneo» or, preparing a phase, «Fecha y lugar».
class EventStep extends StatefulWidget {
  const EventStep({
    super.key,
    required this.draft,
    required this.sports,
    required this.changed,
    this.phaseNumber,
  });

  final SetupDraft draft;
  final List<Sport> sports;
  final VoidCallback changed;

  /// Preparing a phase: its number.
  final int? phaseNumber;

  @override
  State<EventStep> createState() => _EventStepState();
}

class _EventStepState extends State<EventStep> {
  late final _name = TextEditingController(text: widget.draft.name);
  late final _place = TextEditingController(text: widget.draft.place);

  SetupDraft get d => widget.draft;

  @override
  void dispose() {
    _name.dispose();
    _place.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final league = d.mode == SetupMode.league;
    final phase = d.mode == SetupMode.phase;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        StepHeading(
          title: switch (d.mode) {
            SetupMode.league => l10n.setupLeagueTitle,
            SetupMode.tournament => l10n.setupTournamentTitle,
            SetupMode.phase => l10n.setupDateTitle,
          },
          hint: league ? l10n.setupLeagueHint : null,
        ),
        TextField(
          controller: _name,
          maxLength: 120,
          decoration: InputDecoration(
            labelText: phase ? l10n.setupPhaseName : l10n.newEventName,
          ),
          onChanged: (v) {
            d.name = v;
            widget.changed();
          },
        ),
        if (!league) ..._when(l10n),
        // Most keep the medals and measures as they come (Raul, 2026-12-14).
        if (!phase) ...[
          const SizedBox(height: AppSpacing.l),
          MoreOptions(
            title: l10n.testMoreOptions,
            summary: l10n.setupMoreHint,
            children: [
              _Medals(draft: d, changed: widget.changed),
              _measures(context, l10n),
            ],
          ),
        ],
        if (league)
          SwitchListTile(
            value: d.globalStandings,
            title: Text(l10n.setupGlobalStandings),
            subtitle: Text(l10n.setupGlobalStandingsHint),
            onChanged: (v) => setState(() {
              d.globalStandings = v;
              widget.changed();
            }),
          ),
      ],
    );
  }

  List<Widget> _when(AppLocalizations l10n) => [
    const SizedBox(height: AppSpacing.s),
    DateButton(
      label: l10n.setupDate,
      value: d.date,
      onChanged: (v) {
        d.date = v;
        widget.changed();
      },
    ),
    const SizedBox(height: AppSpacing.l),
    TextField(
      controller: _place,
      maxLength: 120,
      decoration: InputDecoration(
        labelText: l10n.setupPlace,
        helperText: l10n.setupOptional,
      ),
      onChanged: (v) {
        d.place = v;
        widget.changed();
      },
    ),
    const SizedBox(height: AppSpacing.s),
    SportAndTests(
      draft: d,
      sports: widget.sports,
      changed: () => setState(widget.changed),
    ),
    const SizedBox(height: AppSpacing.l),
    if (d.mode == SetupMode.tournament) ...[
      Text(l10n.setupMatsLabel),
      const SizedBox(height: AppSpacing.xs),
      MatsChooser(
        value: d.mats,
        onChanged: (v) => setState(() {
          d.mats = v;
          widget.changed();
        }),
      ),
      const SizedBox(height: AppSpacing.l),
    ],
  ];

  Widget _measures(BuildContext context, AppLocalizations l10n) => SetupSection(
    title: l10n.measuresTitle,
    children: [
      Text(l10n.measuresHint, style: Theme.of(context).textTheme.bodySmall),
      const SizedBox(height: AppSpacing.m),
      _Requirement(
        label: l10n.measureHeight,
        value: d.height,
        onChanged: (v) => setState(() {
          d.height = v;
          widget.changed();
        }),
      ),
      const SizedBox(height: AppSpacing.m),
      _Requirement(
        label: l10n.measureWeight,
        value: d.weight,
        onChanged: (v) => setState(() {
          d.weight = v;
          widget.changed();
        }),
      ),
    ],
  );
}

class _Requirement extends StatelessWidget {
  const _Requirement({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final MeasureRequirement value;
  final ValueChanged<MeasureRequirement> onChanged;

  // As «Ajustes → Peso y estatura» (MeasuresEditor).
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return DropdownButtonFormField<MeasureRequirement>(
      initialValue: value,
      // Sized by the form, not by its longest choice: inside «Más opciones» on a phone.
      isExpanded: true,
      decoration: InputDecoration(labelText: label),
      items: [
        for (final r in MeasureRequirement.values)
          DropdownMenuItem(value: r, child: Text(requirementText(l10n, r))),
      ],
      onChanged: (r) => onChanged(r!),
    );
  }
}

/// The medals: what they are now, and «Cambiar» opens the full sheet.
class _Medals extends StatelessWidget {
  const _Medals({required this.draft, required this.changed});

  final SetupDraft draft;
  final VoidCallback changed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final own = draft.categoryPodiums.length;
    return SetupSection(
      title: l10n.setupMedals,
      trailing: TextButton(
        onPressed: () async {
          final changedAny = await showPodiumSheet(context, draft);
          if (changedAny) changed();
        },
        child: Text(l10n.setupChange),
      ),
      children: [
        Text(podiumSummary(l10n, draft.podium)),
        if (own > 0) Text(l10n.setupMedalsOwn(own)),
      ],
    );
  }
}

/// The event's sport, if it is listed, and whether it has several tests: with one, every
/// category plays the sport's rules and «Pruebas» is skipped (Raul, 2026-12-14).
class SportAndTests extends StatelessWidget {
  const SportAndTests({
    super.key,
    required this.draft,
    required this.sports,
    required this.changed,
    this.label,
  });

  final SetupDraft draft;
  final List<Sport> sports;
  final VoidCallback changed;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final sport = sports.where((s) => s.code == draft.discipline).firstOrNull;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SportField(
          sports: sports,
          onCreated: () =>
              ProviderScope.containerOf(context)
                  .invalidate(setupSportsProvider),
          value: draft.discipline,
          label: label,
          onChanged: (v) {
            draft.discipline = v;
            changed();
          },
        ),
        if (draft.mode != SetupMode.phase && sport?.template != null)
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: draft.severalTests,
            title: Text(l10n.setupSeveralTests),
            subtitle: Text(l10n.setupSeveralTestsHint(sport!.name(language))),
            onChanged: (v) {
              draft.severalTests = v;
              changed();
            },
          ),
      ],
    );
  }
}

String requirementText(AppLocalizations l10n, MeasureRequirement r) =>
    switch (r) {
      MeasureRequirement.off => l10n.requirementOff,
      MeasureRequirement.optional => l10n.requirementOptional,
      MeasureRequirement.required => l10n.requirementRequired,
    };
