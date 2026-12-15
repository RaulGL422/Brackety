import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/category_division.dart';

/// «Dividir por peso o estatura»: its title, what it is for and no, weight or height.
class DivisionMeasureChoice extends StatelessWidget {
  const DivisionMeasureChoice({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final DivisionMeasure? value;
  final ValueChanged<DivisionMeasure?> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s,
      children: [
        Text(l10n.divisionTitle, style: theme.textTheme.titleSmall),
        Text(
          l10n.divisionHint,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        SegmentedButton<DivisionMeasure?>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment(value: null, label: Text(l10n.divisionNone)),
            ButtonSegment(
              value: DivisionMeasure.weight,
              label: Text(l10n.divisionWeight),
            ),
            ButtonSegment(
              value: DivisionMeasure.height,
              label: Text(l10n.divisionHeight),
            ),
          ],
          selected: {value},
          onSelectionChanged: (s) => onChanged(s.single),
        ),
      ],
    );
  }
}

/// One class's limits, side by side: «Más de» and «Hasta», either empty for no limit.
class ClassLimitsFields extends StatelessWidget {
  const ClassLimitsFields({
    super.key,
    required this.over,
    required this.upTo,
    required this.unit,
    required this.onChanged,
  });

  final TextEditingController over;
  final TextEditingController upTo;
  final String unit;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    Widget field(TextEditingController c, String label) => Expanded(
      child: TextFormField(
        controller: c,
        decoration: InputDecoration(
          labelText: label,
          hintText: l10n.divisionOpen,
          suffixText: unit,
        ),
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        onChanged: (_) => onChanged(),
      ),
    );
    return Row(
      spacing: AppSpacing.m,
      children: [
        field(over, l10n.divisionOver),
        field(upTo, l10n.divisionUpTo),
      ],
    );
  }
}

/// The class [over] and [upTo] say, or null when both are empty or out of range.
CategoryDivision? classOf(DivisionMeasure? measure, String over, String upTo) {
  if (measure == null) return null;
  int? limit(String v) => switch (int.tryParse(v.trim())) {
    final n? when n >= 1 && n <= 300 => n,
    _ => null,
  };
  final o = limit(over);
  final u = limit(upTo);
  if (o == null && u == null) return null;
  return CategoryDivision(measure: measure, over: o, upTo: u);
}
