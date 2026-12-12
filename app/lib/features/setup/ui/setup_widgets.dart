import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/count_stepper.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../league/data/league_models.dart';

/// A step's title and what it is for, as in the canvas.
class StepHeading extends StatelessWidget {
  const StepHeading({super.key, required this.title, this.hint});

  final String title;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.l),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(title, style: theme.textTheme.headlineSmall),
          ),
          if (hint != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              hint!,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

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
  });

  final List<Sport> sports;
  final String? value;
  final ValueChanged<String?> onChanged;
  final String? label;

  /// Off for a phase planned ahead: its sport may get its rules later (Suelo, Derribos…).
  final bool playableOnly;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    return DropdownButtonFormField<String>(
      initialValue: sports.any((s) => s.code == value) ? value : null,
      isExpanded: true,
      decoration: InputDecoration(labelText: label ?? l10n.setupSport),
      items: [
        for (final s in sports)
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
