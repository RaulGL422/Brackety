import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/settings_tile.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/event_settings.dart';
import '../../events/data/my_event.dart';
import '../../events/data/podium_rules.dart';
import '../../events/state/club_providers.dart';
import '../../events/state/events_providers.dart';
import 'pending_card.dart';
import 'settings_area.dart';

class SettingsIndex extends ConsumerWidget {
  const SettingsIndex({
    super.key,
    required this.eventId,
    required this.settings,
    required this.selected,
    required this.onOpen,
  });

  final String eventId;
  final EventSettings settings;

  /// On a wide window, the page open at the right.
  final SettingsSection? selected;
  final ValueChanged<SettingsSection> onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final blocked = ref.watch(eventBlockedProvider(eventId));
    final missing = _missing(context, ref, l10n);
    final competition = ref.watch(isCompetitionProvider(eventId));
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.l),
      children: [
        if (missing.isNotEmpty) ...[
          PendingCard(title: l10n.settingsMissingTitle, items: missing),
          const SizedBox(height: AppSpacing.l),
        ],
        for (final g in SettingsGroup.values) ...[
          SettingsGroupHeading(groupTitle(l10n, g)),
          Card(
            margin: const EdgeInsets.only(bottom: AppSpacing.l),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                // Tests only with «Varias pruebas por categoría» (docs/producto/montar-evento.md).
                for (final (i, s) in g.sections.indexed) ...[
                  if (i > 0) const Divider(height: 1),
                  SettingsTile(
                    title: sectionTitle(
                      l10n,
                      s,
                      competition: competition,
                      oneSport: settings.tests.length == 1,
                    ),
                    hint: _hint(l10n, s),
                    selected: s == selected,
                    onTap: blocked && !opensBlocked(s) ? null : () => onOpen(s),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }

  String _hint(AppLocalizations l10n, SettingsSection s) {
    return switch (s) {
      SettingsSection.event => l10n.settingsSectionEventHint,
      SettingsSection.staff => l10n.settingsSectionStaffHint(
        settings.staff.length,
      ),
      SettingsSection.categories => l10n.settingsSectionCategoriesHint(
        settings.categories.length,
      ),
      SettingsSection.tests =>
        settings.tests.length == 1
            ? l10n.settingsSectionTestsHintOne(settings.tests.single.name)
            : l10n.settingsSectionTestsHint(settings.tests.length),
      SettingsSection.organizations => l10n.settingsSectionOrganizationsHint(
        settings.organizations.length,
      ),
      SettingsSection.rulebook => l10n.settingsSectionRulebookHint,
      SettingsSection.prizes =>
        settings.podium.prizes == Prizes.none
            ? l10n.prizesNone
            : '${l10n.prizesByGroup} · ${l10n.podiumPreset(settings.podium.firsts, settings.podium.seconds, settings.podium.thirds)}',
      SettingsSection.mats => l10n.settingsSectionMatsHint(
        settings.managersByMat.length,
        settings.managersByMat.whereType<String>().length,
      ),
      SettingsSection.downloads => l10n.settingsSectionDownloadsHint,
    };
  }

  /// What the day still needs, each item opening where it is fixed. Tests only in an event that has
  /// them (most have none: one match per pair).
  List<({String title, String hint, String action, VoidCallback go})> _missing(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
  ) {
    final me = ref.watch(myEventProvider(eventId)).value;
    if (me == null || me.blocked || me.phaseState == PhaseState.finished) {
      return const [];
    }
    final participants = ref.watch(participantsProvider(eventId)).value;
    final withoutTests = settings.tests.isEmpty
        ? 0
        : settings.categories.where((c) => c.testIds.isEmpty).length;
    final withMatManager = settings.managersByMat.whereType<String>().length;
    final open = l10n.settingsMissingOpen;
    return [
      if (settings.categories.isEmpty)
        (
          title: l10n.settingsMissingCategories,
          hint: l10n.settingsMissingCategoriesHint,
          action: open,
          go: () => onOpen(SettingsSection.categories),
        ),
      if (withoutTests > 0)
        (
          title: l10n.settingsMissingTests,
          hint: l10n.settingsMissingTestsHint(withoutTests),
          action: open,
          go: () => onOpen(SettingsSection.tests),
        ),
      if (withMatManager < settings.managersByMat.length)
        (
          title: l10n.settingsMissingMatManagers,
          hint: l10n.liveOf(withMatManager, settings.managersByMat.length),
          action: l10n.liveAssign,
          go: () => onOpen(SettingsSection.mats),
        ),
      if (participants != null && participants.isEmpty)
        (
          title: l10n.settingsMissingParticipants,
          hint: l10n.settingsMissingParticipantsHint,
          action: l10n.clubEntries,
          go: () => context.replace('/events/$eventId/club/participants'),
        ),
    ];
  }
}
