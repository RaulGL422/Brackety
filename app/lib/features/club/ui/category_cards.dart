import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/settings_style.dart';
import '../../../core/sheet_card.dart';
import '../../../l10n/gen/app_localizations.dart';

/// «Edades» of a category, and who that lets in on the day of the event.
class CategoryAgesCard extends StatelessWidget {
  const CategoryAgesCard({
    super.key,
    required this.min,
    required this.max,
    required this.eventDate,
    required this.onChanged,
  });

  final int min;
  final int max;
  final DateTime? eventDate;
  final void Function(int min, int max) onChanged;

  String _day(DateTime d) => DateFormat('dd-MM-y').format(d);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    Widget age(String label, int value, ValueChanged<int> onChanged) =>
        PillStepper(
          label: label,
          value: value,
          text: l10n.categoryAge(value),
          min: 0,
          max: 120,
          lessTooltip: l10n.categoryAgeLess(label),
          moreTooltip: l10n.categoryAgeMore(label),
          onChanged: onChanged,
        );
    return SheetCard(
      title: l10n.categoryAgesTitle,
      children: [
        Wrap(
          spacing: AppSpacing.xl,
          runSpacing: AppSpacing.m,
          children: [
            // The two ends push each other.
            age(
              l10n.categoryMinAge,
              min,
              (v) => onChanged(v, v > max ? v : max),
            ),
            age(
              l10n.categoryMaxAge,
              max,
              (v) => onChanged(v < min ? v : min, v),
            ),
          ],
        ),
        if (eventDate case final date?)
          Text(
            // Age on the event's day, as the server counts it.
            l10n.categoryBornBetween(
              min,
              max,
              _day(DateTime(date.year - max - 1, date.month, date.day + 1)),
              _day(DateTime(date.year - min, date.month, date.day)),
            ),
          ),
      ],
    );
  }
}

class CategoryNameCard extends StatelessWidget {
  const CategoryNameCard({
    super.key,
    required this.controller,
    required this.onChanged,
  });

  final TextEditingController controller;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SheetCard(
      children: [
        LabeledField(
          label: l10n.categoryNameLabel,
          child: TextFormField(
            controller: controller,
            decoration: const InputDecoration(counterText: ''),
            maxLength: 40,
            validator: (v) =>
                v == null || v.trim().isEmpty ? l10n.fieldRequired : null,
            onChanged: (_) => onChanged(),
          ),
        ),
      ],
    );
  }
}

/// «Guardar» and, for a saved category, «Quitar la categoría».
class CategoryActions extends StatelessWidget {
  const CategoryActions({super.key, required this.onSave, this.onRemove});

  final VoidCallback? onSave;
  final Future<bool> Function()? onRemove;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: AppSpacing.m,
    runSpacing: AppSpacing.m,
    children: [
      FilledButton(
        onPressed: onSave,
        child: Text(CoreLocalizations.of(context).save),
      ),
      if (onRemove case final remove?)
        OutlinedButton(
          onPressed: () async {
            final navigator = Navigator.of(context);
            if (await remove() && context.mounted) navigator.pop();
          },
          child: Text(AppLocalizations.of(context).categoryRemove),
        ),
    ],
  );
}
