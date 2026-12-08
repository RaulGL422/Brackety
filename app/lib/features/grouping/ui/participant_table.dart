import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/measure_rules.dart';
import '../../events/ui/measure_fields.dart';
import '../data/grouping_models.dart';
import '../state/group_draft.dart';
import '../state/grouping_providers.dart';
import 'participant_header.dart';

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
    final locale = Localizations.localeOf(context).toLanguageTag();
    final p = participant;
    final state = group.stateOf(p.id, grouped: p.isTaken);
    final picked = state == PickState.member || state == PickState.ghost;
    final slot = picked ? _slotOf(p.id) : null;
    final _Tone tone = (
      ink: picked ? colors.onActionContainer : scheme.onSurface,
      dim: picked ? colors.onActionContainer : scheme.onSurfaceVariant,
      warn: picked ? colors.onActionContainer : colors.warning,
    );
    final note = [
      if (state == PickState.ghost) l10n.ghostBadge,
      if (p.groupNumber case final n?) l10n.draftGroup(n),
      if (p.teamNumber case final n?) l10n.teamName(n),
    ].join(' · ');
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
              child: _row(l10n, tone, state, slot, note, locale),
            ),
          ),
        ),
      ),
    );
  }

  Widget _row(
    AppLocalizations l10n,
    _Tone tone,
    PickState state,
    int? slot,
    String note,
    String locale,
  ) {
    final p = participant;
    final picked = state == PickState.member || state == PickState.ghost;
    return Row(
      children: [
        _SlotBox(
          width: columns.box,
          slot: slot,
          unavailable: state == PickState.unavailable,
          picked: picked,
        ),
        Expanded(
          child: _NameCell(
            name: p.fullName,
            note: note,
            color: state == PickState.unavailable ? tone.dim : tone.ink,
            noteColor: tone.dim,
          ),
        ),
        if (columns.height)
          _measure(
            l10n,
            tone,
            width: columns.heightWidth,
            value: p.heightCm == null ? null : l10n.heightCm(p.heightCm!),
            requirement: rules.height,
            sorted: sort == ParticipantSort.height,
            // The height is how groups are made: always in full ink.
            strong: true,
          ),
        if (columns.weight)
          _measure(
            l10n,
            tone,
            width: columns.weightWidth,
            value: p.weightKg == null
                ? null
                : weightText(l10n, locale, p.weightKg!),
            requirement: rules.weight,
            sorted: sort == ParticipantSort.weight,
          ),
        if (columns.age)
          _Cell(
            width: columns.ageWidth,
            value: '${p.age}',
            color: tone.dim,
            bold: sort == ParticipantSort.age,
          ),
      ],
    );
  }

  /// A measure, or what its absence means: «Falta» when the event requires it, a dash otherwise.
  Widget _measure(
    AppLocalizations l10n,
    _Tone tone, {
    required double width,
    required String? value,
    required MeasureRequirement requirement,
    required bool sorted,
    bool strong = false,
  }) {
    if (value != null) {
      return _Cell(
        width: width,
        value: value,
        color: strong || sorted ? tone.ink : tone.dim,
        bold: sorted,
      );
    }
    final required = requirement == MeasureRequirement.required;
    return _Cell(
      width: width,
      value: required ? l10n.measureMissingShort : '—',
      color: required ? tone.warn : tone.dim,
      bold: required,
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
    required this.width,
    required this.slot,
    required this.unavailable,
    required this.picked,
  });

  /// The column it sits in, at its start.
  final double width;
  final int? slot;
  final bool unavailable;
  final bool picked;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final colors = BracketyColors.of(context);
    final fill = colors.onActionContainer;
    return SizedBox(
      width: width,
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: Container(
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
        ),
      ),
    );
  }
}

typedef _Tone = ({Color ink, Color dim, Color warn});

class _NameCell extends StatelessWidget {
  const _NameCell({
    required this.name,
    required this.note,
    required this.color,
    required this.noteColor,
  });

  final String name;

  /// Wildcard, group or team, when any.
  final String note;
  final Color color;
  final Color noteColor;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return ExcludeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            name,
            style: text.bodyLarge?.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (note.isNotEmpty)
            Text(note, style: text.bodySmall?.copyWith(color: noteColor)),
        ],
      ),
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell({
    required this.width,
    required this.value,
    required this.color,
    this.bold = false,
  });

  final double width;
  final String value;
  final Color color;
  final bool bold;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    child: Padding(
      padding: const EdgeInsetsDirectional.only(end: AppSpacing.l + 2),
      child: Text(
        value,
        textAlign: TextAlign.end,
        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
          color: color,
          fontWeight: bold ? FontWeight.w800 : FontWeight.w400,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    ),
  );
}
