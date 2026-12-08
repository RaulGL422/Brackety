import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/measure_rules.dart';
import '../state/grouping_providers.dart';

/// The columns of the participants list: what the event measures, and the age on a wide screen
/// (on a phone the ages go in headings, or not at all). Their titles sort the list.
class ParticipantColumns {
  const ParticipantColumns({
    required this.height,
    required this.weight,
    required this.age,
    required this.wide,
  });

  factory ParticipantColumns.of(MeasureRules rules, {required bool wide}) =>
      ParticipantColumns(
        height: rules.height != MeasureRequirement.off,
        weight: rules.weight != MeasureRequirement.off,
        age: wide,
        wide: wide,
      );

  final bool height;
  final bool weight;
  final bool age;
  final bool wide;

  double get box => wide ? 48 : 40;
  double get heightWidth => wide ? 120 : 92;
  double get weightWidth => wide ? 100 : 72;
  double get ageWidth => 90;
  double get padding => wide ? AppSpacing.l : AppSpacing.m;
}

/// The titles of the list, kept on top while it scrolls. The sorted one is bold with an arrow, and
/// tapping it again turns the order round; the others show they sort too.
class ParticipantHeader extends StatelessWidget {
  const ParticipantHeader({
    super.key,
    required this.columns,
    required this.sort,
    required this.descending,
    required this.onSort,
  });

  final ParticipantColumns columns;
  final ParticipantSort sort;
  final bool descending;
  final ValueChanged<ParticipantSort> onSort;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    Widget title(ParticipantSort column, String label, {bool end = true}) =>
        _HeaderButton(
          label: label,
          active: sort == column,
          descending: descending,
          alphabetical: column == ParticipantSort.name,
          end: end,
          onTap: () => onSort(column),
        );
    return Material(
      color: scheme.surfaceContainerLowest,
      shape: Border(bottom: BorderSide(color: scheme.onSurface, width: 2)),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: columns.padding),
        child: Row(
          children: [
            SizedBox(width: columns.box),
            Expanded(
              child: title(
                ParticipantSort.name,
                l10n.columnStudent,
                end: false,
              ),
            ),
            if (columns.height)
              SizedBox(
                width: columns.heightWidth,
                child: title(ParticipantSort.height, l10n.sortByHeight),
              ),
            if (columns.weight)
              SizedBox(
                width: columns.weightWidth,
                child: title(ParticipantSort.weight, l10n.columnWeight),
              ),
            if (columns.age)
              SizedBox(
                width: columns.ageWidth,
                child: title(ParticipantSort.age, l10n.columnAge),
              ),
          ],
        ),
      ),
    );
  }
}

class _HeaderButton extends StatelessWidget {
  const _HeaderButton({
    required this.label,
    required this.active,
    required this.descending,
    required this.alphabetical,
    required this.end,
    required this.onTap,
  });

  final String label;
  final bool active;
  final bool descending;
  final bool alphabetical;
  final bool end;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final color = active ? scheme.onSurface : scheme.onSurfaceVariant;
    final said = !active
        ? l10n.sortBy(label.toLowerCase())
        : alphabetical
        ? (descending ? l10n.sortedZa(label) : l10n.sortedAz(label))
        : (descending
              ? l10n.sortedDescending(label)
              : l10n.sortedAscending(label));
    return Semantics(
      button: true,
      label: said,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSizes.touchTarget),
          child: Row(
            mainAxisAlignment: end
                ? MainAxisAlignment.end
                : MainAxisAlignment.start,
            spacing: 2,
            children: [
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: text.labelLarge?.copyWith(
                    color: color,
                    fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                  ),
                ),
              ),
              Icon(
                !active
                    ? Icons.unfold_more
                    : descending
                    ? Icons.arrow_downward
                    : Icons.arrow_upward,
                size: active ? 16 : 14,
                color: color,
              ),
              if (end) const SizedBox(width: AppSpacing.xs),
            ],
          ),
        ),
      ),
    );
  }
}
