import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/count_stepper.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/my_event.dart';
import '../data/league_models.dart';

// The fields of a phase, used where a league is made (the assistant) and where it is planned
// (the league's own screen).

/// A group of fields with a title, as a card.
class SetupSection extends StatelessWidget {
  const SetupSection({
    super.key,
    required this.title,
    required this.children,
    this.trailing,
  });

  final String title;
  final List<Widget> children;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: AppSpacing.l),
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.l),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ),
              ?trailing,
            ],
          ),
          const SizedBox(height: AppSpacing.m),
          ...children,
        ],
      ),
    ),
  );
}

/// [CountStepper] with the assistant's tooltips.
Widget numberStepper(
  BuildContext context, {
  required String label,
  required int value,
  required ValueChanged<int> onChanged,
  int min = 0,
  int max = 99,
  String? hint,
}) {
  final l10n = AppLocalizations.of(context);
  return CountStepper(
    label: label,
    value: value,
    min: min,
    max: max,
    hint: hint,
    lessTooltip: l10n.setupLess(label),
    moreTooltip: l10n.setupMore(label),
    onChanged: onChanged,
  );
}

/// A date as a button that opens the calendar; [optional] lets it be cleared.
class DateButton extends StatelessWidget {
  const DateButton({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.optional = false,
  });

  final String label;
  final DateTime? value;
  final ValueChanged<DateTime?> onChanged;
  final bool optional;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final text = value == null
        ? l10n.setupNoDate
        : DateFormat.yMMMMEEEEd(locale).format(value!);
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(AppSizes.touchTarget),
              alignment: AlignmentDirectional.centerStart,
            ),
            onPressed: () async {
              final now = DateTime.now();
              final picked = await showDatePicker(
                context: context,
                helpText: label,
                initialDate: value ?? now,
                firstDate: DateTime(now.year - 1),
                lastDate: DateTime(now.year + 3),
              );
              if (picked != null) onChanged(picked);
            },
            icon: const Icon(Icons.event),
            label: Text('$label: $text'),
          ),
        ),
        if (optional && value != null)
          IconButton(
            tooltip: l10n.setupClearDate,
            onPressed: () => onChanged(null),
            icon: const Icon(Icons.close),
          ),
      ],
    );
  }
}

/// The sports to choose from; those without a scoreboard yet say so and cannot be played.
class SportField extends StatelessWidget {
  const SportField({
    super.key,
    required this.sports,
    required this.value,
    required this.onChanged,
    this.label,
    this.playableOnly = true,
    this.optional = false,
    this.helper,
  });

  final List<Sport> sports;
  final String? value;
  final ValueChanged<String?> onChanged;
  final String? label;

  /// «Ninguno de la lista»: the event's sport is not listed (the server's «Otro deporte»).
  final bool optional;
  final String? helper;

  /// Off for a phase planned ahead: its sport may get its rules later (Suelo, Derribos…).
  final bool playableOnly;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final listed = [
      for (final s in sports)
        if (s.code != otherSport) s,
    ];
    return DropdownButtonFormField<String>(
      initialValue: listed.any((s) => s.code == value) ? value : null,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: label ?? l10n.setupSport,
        helperText: helper,
        helperMaxLines: 3,
      ),
      items: [
        if (optional)
          DropdownMenuItem(value: null, child: Text(l10n.setupSportNone)),
        for (final s in listed)
          DropdownMenuItem(
            value: s.code,
            enabled: s.available || !playableOnly,
            child: Text(
              s.available
                  ? s.name(language)
                  : l10n.setupSportNoRules(s.name(language)),
            ),
          ),
      ],
      onChanged: onChanged,
    );
  }
}

/// Mats are optional (Raul, 2026-12-12): known now, or decided on the day. Null: on the day.
class MatsChooser extends StatelessWidget {
  const MatsChooser({super.key, required this.value, required this.onChanged});

  final int? value;
  final ValueChanged<int?> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SegmentedButton<bool>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment(value: true, label: Text(l10n.setupMatsKnown)),
            ButtonSegment(value: false, label: Text(l10n.setupMatsOnTheDay)),
          ],
          selected: {value != null},
          onSelectionChanged: (s) => onChanged(s.first ? (value ?? 2) : null),
        ),
        if (value != null) ...[
          const SizedBox(height: AppSpacing.s),
          numberStepper(
            context,
            label: l10n.newEventMats,
            value: value!,
            min: 1,
            max: 20,
            onChanged: onChanged,
          ),
        ],
      ],
    );
  }
}

class PlaceField extends StatefulWidget {
  const PlaceField({super.key, required this.value, required this.onChanged});

  final String value;
  final ValueChanged<String> onChanged;

  @override
  State<PlaceField> createState() => _PlaceFieldState();
}

class _PlaceFieldState extends State<PlaceField> {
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
        PlaceField(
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
