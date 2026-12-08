import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/measure_rules.dart';
import '../../events/ui/measure_fields.dart';
import '../data/grouping_models.dart';
import '../state/group_draft.dart';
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
              // Clear of the numbers' right edge, which sits under it.
              if (end) const SizedBox(width: AppSpacing.l),
            ],
          ),
        ),
      ),
    );
  }
}

/// One participant: a box with their slot number once picked, the name, and a column per measure.
/// A measure the event requires and is missing reads «Falta»: tapping the row asks for it.
class ParticipantRow extends StatelessWidget {
  const ParticipantRow({
    super.key,
    required this.participant,
    required this.group,
    required this.rules,
    required this.columns,
    required this.sort,
    required this.onTap,
  });

  final CategoryParticipant participant;
  final DraftGroup group;
  final MeasureRules rules;
  final ParticipantColumns columns;
  final ParticipantSort sort;

  /// Null for whoever may not pick (nor measure, when a measure is missing).
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final colors = BracketyColors.of(context);
    final text = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final p = participant;
    final state = group.stateOf(p.id, grouped: p.isTaken);
    final picked = state == PickState.member || state == PickState.ghost;
    final slot = picked ? _slotOf(p.id) : null;
    final unavailable = state == PickState.unavailable;
    final ink = picked ? colors.onActionContainer : scheme.onSurface;
    final dim = picked ? colors.onActionContainer : scheme.onSurfaceVariant;
    final note = [
      if (state == PickState.ghost) l10n.ghostBadge,
      if (p.groupNumber case final n?) l10n.draftGroup(n),
      if (p.teamNumber case final n?) l10n.teamName(n),
    ].join(' · ');

    Widget cell(
      double width,
      String value, {
      Color? color,
      bool bold = false,
    }) => SizedBox(
      width: width,
      child: Padding(
        padding: const EdgeInsetsDirectional.only(end: AppSpacing.l + 2),
        child: Text(
          value,
          textAlign: TextAlign.end,
          style: text.bodyLarge?.copyWith(
            color: color ?? dim,
            fontWeight: bold ? FontWeight.w800 : FontWeight.w400,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ),
    );
    String? missing(MeasureRequirement requirement) =>
        requirement == MeasureRequirement.required
        ? l10n.measureMissingShort
        : null;
    final warn = picked ? colors.onActionContainer : colors.warning;

    return Semantics(
      button: onTap != null,
      selected: picked,
      label: slot == null
          ? p.fullName
          : l10n.participantInSlot(p.fullName, slot),
      child: Material(
        color: picked ? colors.actionContainer : Colors.transparent,
        shape: Border(bottom: BorderSide(color: scheme.outlineVariant)),
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 58),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: columns.padding,
                vertical: AppSpacing.xs,
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: columns.box,
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: _SlotBox(
                        slot: slot,
                        unavailable: unavailable,
                        picked: picked,
                      ),
                    ),
                  ),
                  Expanded(
                    child: ExcludeSemantics(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            p.fullName,
                            style: text.bodyLarge?.copyWith(
                              color: unavailable ? dim : ink,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (note.isNotEmpty)
                            Text(
                              note,
                              style: text.bodySmall?.copyWith(color: dim),
                            ),
                        ],
                      ),
                    ),
                  ),
                  if (columns.height)
                    p.heightCm != null
                        ? cell(
                            columns.heightWidth,
                            l10n.heightCm(p.heightCm!),
                            color: ink,
                            bold: sort == ParticipantSort.height,
                          )
                        : cell(
                            columns.heightWidth,
                            missing(rules.height) ?? '—',
                            color: rules.height == MeasureRequirement.required
                                ? warn
                                : dim,
                            bold: rules.height == MeasureRequirement.required,
                          ),
                  if (columns.weight)
                    p.weightKg != null
                        ? cell(
                            columns.weightWidth,
                            weightText(l10n, locale, p.weightKg!),
                            color: sort == ParticipantSort.weight ? ink : dim,
                            bold: sort == ParticipantSort.weight,
                          )
                        : cell(
                            columns.weightWidth,
                            missing(rules.weight) ?? '—',
                            color: rules.weight == MeasureRequirement.required
                                ? warn
                                : dim,
                            bold: rules.weight == MeasureRequirement.required,
                          ),
                  if (columns.age)
                    cell(
                      columns.ageWidth,
                      '${p.age}',
                      bold: sort == ParticipantSort.age,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Its place in the group, wildcards after the real ones, as the slots show it.
  int _slotOf(String id) {
    final i = group.members.indexOf(id);
    return i >= 0 ? i + 1 : group.members.length + group.ghosts.indexOf(id) + 1;
  }
}

class _SlotBox extends StatelessWidget {
  const _SlotBox({
    required this.slot,
    required this.unavailable,
    required this.picked,
  });

  final int? slot;
  final bool unavailable;
  final bool picked;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final colors = BracketyColors.of(context);
    final fill = colors.onActionContainer;
    return Container(
      width: 28,
      height: 28,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: picked ? fill : null,
        borderRadius: BorderRadius.circular(AppRadius.s),
        border: Border.all(
          width: 2,
          color: picked
              ? fill
              : unavailable
              ? scheme.outlineVariant
              : scheme.outline,
        ),
      ),
      child: slot == null
          ? null
          : Text(
              '$slot',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: colors.actionContainer,
                fontWeight: FontWeight.w800,
              ),
            ),
    );
  }
}
