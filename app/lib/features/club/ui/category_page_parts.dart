import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/event_category.dart';
import '../../events/data/podium_rules.dart';
import '../../events/data/settings_input.dart';
import 'category_groups_field.dart';
import 'podium_fields.dart';

/// «Cómo compite»: with tests, those and the medals; without them, the format and the mats too.
class CategoryHow extends StatelessWidget {
  const CategoryHow({
    super.key,
    required this.format,
    required this.teams,
    required this.teamSize,
    required this.length,
    required this.minGroup,
    required this.maxGroup,
    required this.returnLeg,
    required this.matMode,
    required this.podium,
    required this.eventPodium,
    required this.testNames,
    required this.onTeams,
    required this.onGroups,
    required this.onMats,
    required this.onPodium,
  });

  final bool format;
  final bool teams;
  final int? teamSize;
  final TextEditingController length;
  final int minGroup;
  final int maxGroup;
  final bool returnLeg;
  final MatMode matMode;
  final PodiumRules? podium;
  final PodiumRules eventPodium;
  final List<String> testNames;
  final ValueChanged<bool> onTeams;
  final void Function(int min, int max, bool returnLeg) onGroups;
  final ValueChanged<MatMode> onMats;
  final ValueChanged<PodiumRules?> onPodium;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        if (format) ...[_format(context, l10n), _mats(l10n)] else _tests(l10n),
        _medals(l10n),
      ],
    );
  }

  Widget _format(BuildContext context, AppLocalizations l10n) =>
      CategorySection(
        title: l10n.categoryFormatTitle,
        children: [
          TextFormField(
            controller: length,
            decoration: InputDecoration(
              labelText: l10n.categoryMatchLength,
              helperText: l10n.categoryMatchLengthHint,
              helperMaxLines: 3,
            ),
            keyboardType: TextInputType.datetime,
            validator: (v) =>
                v == null || v.trim().isEmpty || parseMatchLength(v) != null
                ? null
                : l10n.settingsMatchLengthInvalid,
          ),
          // A team category stays editable as one even if the option went off.
          if (teams || teamSize != null)
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.categoryByTeams),
              value: teamSize != null,
              onChanged: onTeams,
            ),
          // Teams are always of 2 or 3 (Raul, 2026-11-13): nothing to choose.
          Text(
            l10n.categoryFormatGroupsTitle,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          CategoryGroupsField(
            min: minGroup,
            max: maxGroup,
            returnLeg: returnLeg,
            onChanged: onGroups,
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            enabled: false,
            title: Text(l10n.categoryFormatElimination),
            trailing: Text(l10n.categoryFormatEliminationSoon),
          ),
        ],
      );

  Widget _mats(AppLocalizations l10n) => CategorySection(
    title: l10n.categoryMatsTitle,
    children: [
      ChoiceOf<MatMode>(
        label: l10n.categoryMats,
        value: matMode,
        options: {
          MatMode.own: l10n.categoryMatsOwn,
          MatMode.shared: l10n.categoryMatsShared,
        },
        hint:
            '${matMode == MatMode.shared ? l10n.categoryMatsSharedHint : l10n.categoryMatsOwnHint} '
            '${l10n.categoryMatsLater}',
        onChanged: onMats,
      ),
    ],
  );

  Widget _tests(AppLocalizations l10n) => CategorySection(
    title: l10n.categoryTestsTitle,
    children: [
      Text(
        testNames.isEmpty
            ? l10n.categoryTestsNone
            : l10n.categoryTestsPlays(testNames.join(', ')),
      ),
    ],
  );

  Widget _medals(AppLocalizations l10n) => CategorySection(
    title: l10n.categoryPodium,
    initiallyExpanded: podium != null,
    children: [
      ChoiceOf<bool>(
        label: l10n.categoryPodium,
        value: podium != null,
        options: {
          false: l10n.categoryPodiumEvent,
          true: l10n.categoryPodiumOwn,
        },
        onChanged: (own) => onPodium(own ? eventPodium : null),
      ),
      if (podium case final podium?) ...[
        const SizedBox(height: AppSpacing.m),
        PodiumFields(framed: false, value: podium, onChanged: onPodium),
      ],
    ],
  );
}

/// A part of «Cómo compite», folded away until it is needed.
class CategorySection extends StatelessWidget {
  const CategorySection({
    super.key,
    required this.title,
    required this.children,
    this.initiallyExpanded = false,
  });

  final String title;
  final List<Widget> children;
  final bool initiallyExpanded;

  @override
  Widget build(BuildContext context) => ExpansionTile(
    tilePadding: EdgeInsets.zero,
    childrenPadding: const EdgeInsets.only(bottom: AppSpacing.m),
    expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
    initiallyExpanded: initiallyExpanded,
    title: Text(title),
    children: children,
  );
}

/// A titled choice of two, as segments; [hint] says what the chosen one does.
class ChoiceOf<T> extends StatelessWidget {
  const ChoiceOf({
    super.key,
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
    this.hint,
  });

  final String label;
  final T value;
  final Map<T, String> options;
  final ValueChanged<T> onChanged;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s,
      children: [
        Text(
          label,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        SegmentedButton<T>(
          segments: [
            for (final MapEntry(:key, :value) in options.entries)
              ButtonSegment(value: key, label: Text(value)),
          ],
          selected: {value},
          onSelectionChanged: (s) => onChanged(s.single),
        ),
        if (hint case final hint?)
          Text(
            hint,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
      ],
    );
  }
}

/// A new category split by sex, weight and height: the limits typed as «30, 40».
class CategorySplitFields extends StatelessWidget {
  const CategorySplitFields({
    super.key,
    required this.splitSex,
    required this.weight,
    required this.height,
    required this.onSex,
    required this.onChanged,
  });

  final bool splitSex;
  final TextEditingController weight;
  final TextEditingController height;
  final ValueChanged<bool> onSex;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    Widget limits(TextEditingController c, String label) => TextFormField(
      controller: c,
      decoration: InputDecoration(
        labelText: label,
        helperText: l10n.categorySplitLimitsHint,
      ),
      onChanged: (_) => onChanged(),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.m,
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.categorySplitSex),
          value: splitSex,
          onChanged: onSex,
        ),
        limits(weight, l10n.categorySplitWeight),
        limits(height, l10n.categorySplitHeight),
      ],
    );
  }
}
