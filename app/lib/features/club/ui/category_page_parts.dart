import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

import '../../../core/settings_style.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/event_category.dart';
import '../../events/data/event_test.dart';
import '../../events/data/podium_rules.dart';
import 'category_how_pages.dart';

export 'category_how_pages.dart';

enum HowPart { tests, format, mats, podium, ties }

/// The test behind [id], which may be a category's variant of it.
String baseTestId(String id, List<EventTest> variants) =>
    variants.where((v) => v.id == id).firstOrNull?.variantOf ?? id;

/// «Cómo compite»: one row per part, each opening its page.
class CategoryHow extends StatelessWidget {
  const CategoryHow({
    super.key,
    required this.name,
    required this.withoutTests,
    required this.teams,
    required this.teamSize,
    required this.length,
    required this.tests,
    required this.variants,
    required this.testIds,
    required this.onVariant,
    required this.ownFormat,
    required this.minGroup,
    required this.maxGroup,
    required this.returnLeg,
    required this.matMode,
    required this.podium,
    required this.ownMedals,
    required this.ownTies,
    required this.eventPodium,
    required this.onTeams,
    required this.onTests,
    required this.onOwnFormat,
    required this.onGroups,
    required this.onMats,
    required this.onOwnMedals,
    required this.onOwnTies,
    required this.onPodium,
    required this.onOpen,
  });

  /// The category's name, for the pages' lines.
  final String name;

  /// An event without tests: the category says its match length and whether it is by teams.
  final bool withoutTests;
  final bool teams;
  final int? teamSize;
  final TextEditingController length;

  /// The event's tests, and those it plays in order.
  final List<EventTest> tests;

  /// A category's own variants: [testIds] may name one instead of its test.
  final List<EventTest> variants;
  final List<String> testIds;

  /// Edits what the category changes of a test; null while it cannot.
  final ValueChanged<String>? onVariant;
  final bool ownFormat;
  final int minGroup;
  final int maxGroup;
  final bool returnLeg;
  final MatMode matMode;

  /// Its own medals and ties; what [ownMedals] or [ownTies] leave out is the event's.
  final PodiumRules? podium;
  final bool ownMedals;
  final bool ownTies;
  final PodiumRules eventPodium;
  final ValueChanged<bool> onTeams;
  final ValueChanged<List<String>> onTests;
  final ValueChanged<bool> onOwnFormat;
  final void Function(int min, int max, bool returnLeg) onGroups;
  final ValueChanged<MatMode> onMats;
  final ValueChanged<bool> onOwnMedals;
  final ValueChanged<bool> onOwnTies;
  final ValueChanged<PodiumRules> onPodium;
  final ValueChanged<HowPart> onOpen;

  List<HowPart> get parts => [
    if (!withoutTests) HowPart.tests,
    HowPart.format,
    HowPart.mats,
    HowPart.podium,
    HowPart.ties,
  ];

  String titleOf(AppLocalizations l10n, HowPart part) => switch (part) {
    HowPart.tests => l10n.categoryTestsTitle,
    HowPart.format => l10n.categoryFormatTitle,
    HowPart.mats => l10n.categoryMatsTitle,
    HowPart.podium => l10n.settingsSectionPrizes,
    HowPart.ties => l10n.categoryTiesTitle,
  };

  String aboutOf(AppLocalizations l10n, HowPart part) => switch (part) {
    HowPart.tests => l10n.categoryTestsAbout(name),
    HowPart.format => l10n.categoryFormatAbout(name),
    HowPart.mats => l10n.categoryMatsAbout(name),
    HowPart.podium => l10n.categoryPrizesAbout(name),
    HowPart.ties => l10n.categoryTiesAbout(name),
  };

  String sizesText(AppLocalizations l10n, int min, int max, bool leg) {
    final sizes = min == max
        ? l10n.categoryGroupSize(max)
        : l10n.categoryGroupSizes(min, max);
    return '$sizes, ${leg ? l10n.categoryReturnLeg : l10n.categoryOneLeg}';
  }

  String _summary(AppLocalizations l10n, HowPart part) => switch (part) {
    HowPart.tests =>
      testIds.isEmpty
          ? l10n.categoryTestsNone
          : [for (final t in chosenTests) t.name].join(' · '),
    HowPart.format =>
      (ownFormat ? l10n.categoryOwnSummary : l10n.categoryEventSummary)(
        sizesText(l10n, minGroup, maxGroup, returnLeg),
      ),
    HowPart.mats =>
      matMode == MatMode.shared
          ? l10n.categoryMatsShared
          : l10n.categoryMatsOwn,
    HowPart.podium => ownMedals ? l10n.categoryPodiumOwn : l10n.categoryAsEvent,
    HowPart.ties => ownTies ? l10n.categoryTiesOwn : l10n.categoryTiesEvent,
  };

  /// The tests it plays, in order.
  List<EventTest> get chosenTests => [
    for (final id in testIds)
      ...tests.where((t) => t.id == baseTestId(id, variants)),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Column(
      children: [
        for (final part in parts) ...[
          const Divider(height: 1),
          Semantics(
            button: true,
            child: InkWell(
              onTap: () => onOpen(part),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.m),
                child: Row(
                  spacing: AppSpacing.m,
                  children: [
                    SizedBox(
                      width: 96,
                      child: Text(
                        titleOf(l10n, part),
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        _summary(l10n, part),
                        style: TextStyle(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.chevron_right,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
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
      return SettingsPage(
        title: current.titleOf(l10n, part),
        trail: settingsTrail(l10n.categoriesTitle, [current.name]),
        about: current.aboutOf(l10n, part),
        children: current.childrenOf(context, l10n, part),
      );
    },
  );
}
