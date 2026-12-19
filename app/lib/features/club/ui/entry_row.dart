import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../auth/ui/widgets/account_identity.dart';
import '../../events/data/measure_rules.dart';
import '../../events/data/participant.dart';

/// What still needs doing before they can compete: the amber chips of the list and the detail.
List<String> entryWarnings(
  AppLocalizations l10n,
  Participant p,
  MeasureRules measures,
) => [
  if (p.needsGuardian) l10n.needsGuardian,
  if ((measures.height == MeasureRequirement.required ||
          p.missingMeasure == 'HEIGHT') &&
      p.heightCm == null)
    l10n.entriesNoHeight,
  if ((measures.weight == MeasureRequirement.required ||
          p.missingMeasure == 'WEIGHT') &&
      p.weightKg == null)
    l10n.entriesNoWeight,
  if (p.missingMeasure == 'SEX') l10n.entriesNoSex,
];

/// One amber chip: a detail to fill in.
class EntryWarningChip extends StatelessWidget {
  const EntryWarningChip(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final warning = BracketyColors.of(context).warning;
    return Chip(
      avatar: Icon(Icons.warning_amber, size: 16, color: warning),
      label: Text(text),
      labelStyle: Theme.of(context).textTheme.labelMedium
          ?.copyWith(color: warning),
      backgroundColor: warning.withValues(alpha: 0.12),
      side: BorderSide.none,
      visualDensity: VisualDensity.compact,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
  }
}

/// One person in the list: initials, name, age, category and club, and what needs doing.
class EntryRow extends StatelessWidget {
  const EntryRow({
    super.key,
    required this.p,
    required this.warnings,
    required this.selected,
    required this.onTap,
  });

  final Participant p;
  final List<String> warnings;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final name = '${p.firstName} ${p.lastName}';
    return ListTile(
      selected: selected,
      selectedTileColor: theme.colorScheme.secondaryContainer,
      onTap: onTap,
      leading: ExcludeSemantics(
        child: Container(
          width: 40,
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: theme.colorScheme.onSurface,
            borderRadius: BorderRadius.circular(AppRadius.m),
          ),
          child: Text(
            initialsOf(name),
            style: theme.textTheme.titleSmall?.copyWith(
              color: theme.colorScheme.surface,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
      title: Text(name),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            [
              l10n.participantAgeCategory(
                p.age,
                p.categoryName ?? l10n.noCategory,
              ),
              ?p.organizationName,
            ].join(' · '),
          ),
          if (warnings.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xs),
              child: Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [for (final w in warnings) EntryWarningChip(w)],
              ),
            ),
        ],
      ),
    );
  }
}
