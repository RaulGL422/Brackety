import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/event_category.dart';
import '../../events/data/podium_rules.dart';
import '../../events/data/settings_input.dart';
import 'category_groups_field.dart';
import 'participant_sheet_parts.dart' show SheetCard;
import 'podium_fields.dart';

enum HowPart { tests, format, mats, podium }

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
    required this.onOpen,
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
  final ValueChanged<HowPart> onOpen;

  /// What «Cómo compite» offers: the format and the mats only without tests.
  List<HowPart> get parts => [
    if (format) ...[HowPart.format, HowPart.mats] else HowPart.tests,
    HowPart.podium,
  ];

  String titleOf(AppLocalizations l10n, HowPart part) => switch (part) {
    HowPart.tests => l10n.categoryTestsTitle,
    HowPart.format => l10n.categoryFormatTitle,
    HowPart.mats => l10n.categoryMatsTitle,
    HowPart.podium => l10n.categoryPodium,
  };

  String _summary(AppLocalizations l10n, HowPart part) => switch (part) {
    HowPart.tests =>
      testNames.isEmpty ? l10n.categoryTestsNone : testNames.join(', '),
    HowPart.format =>
      minGroup == maxGroup
          ? l10n.categoryGroupSize(maxGroup)
          : l10n.categoryGroupSizes(minGroup, maxGroup),
    HowPart.mats =>
      matMode == MatMode.shared
          ? l10n.categoryMatsShared
          : l10n.categoryMatsOwn,
    HowPart.podium =>
      podium != null ? l10n.categoryPodiumOwn : l10n.categoryPodiumEvent,
  };

  /// The inside of one part, for its own page.
  List<Widget> childrenOf(
    BuildContext context,
    AppLocalizations l10n,
    HowPart part,
  ) => switch (part) {
    HowPart.tests => _tests(l10n),
    HowPart.format => _format(context, l10n),
    HowPart.mats => _mats(l10n),
    HowPart.podium => _medals(l10n),
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        for (final part in parts)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(titleOf(l10n, part)),
            subtitle: Text(_summary(l10n, part)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => onOpen(part),
          ),
      ],
    );
  }

  List<Widget> _format(BuildContext context, AppLocalizations l10n) => [
    TextFormField(
      controller: length,
      decoration: InputDecoration(
        labelText: l10n.categoryMatchLength,
        helperText: l10n.categoryMatchLengthHint,
        helperMaxLines: 3,
      ),
      keyboardType: TextInputType.datetime,
      autovalidateMode: AutovalidateMode.onUserInteraction,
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
  ];

  List<Widget> _mats(AppLocalizations l10n) => [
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
  ];

  List<Widget> _tests(AppLocalizations l10n) => [
    Text(
      testNames.isEmpty
          ? l10n.categoryTestsNone
          : l10n.categoryTestsPlays(testNames.join(', ')),
    ),
  ];

  List<Widget> _medals(AppLocalizations l10n) => [
    ChoiceOf<bool>(
      label: l10n.categoryPodium,
      value: podium != null,
      options: {false: l10n.categoryPodiumEvent, true: l10n.categoryPodiumOwn},
      onChanged: (own) => onPodium(own ? eventPodium : null),
    ),
    if (podium case final podium?) ...[
      const SizedBox(height: AppSpacing.m),
      PodiumFields(framed: false, value: podium, onChanged: onPodium),
    ],
  ];
}

/// One part of «Cómo compite» as a page; it redraws when [tick] changes what [how] reads.
class HowPartPage extends StatelessWidget {
  const HowPartPage({
    super.key,
    required this.part,
    required this.tick,
    required this.how,
  });

  final HowPart part;
  final Listenable tick;
  final CategoryHow Function() how;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: tick,
    builder: (context, _) {
      final l10n = AppLocalizations.of(context);
      final current = how();
      return Scaffold(
        appBar: AppBar(title: Text(current.titleOf(l10n, part))),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.l),
              children: [
                SheetCard(children: current.childrenOf(context, l10n, part)),
              ],
            ),
          ),
        ),
      );
    },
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
