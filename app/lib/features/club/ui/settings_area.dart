import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/event_settings.dart';
import '../../events/data/my_event.dart';
import '../../events/state/club_providers.dart';
import '../../events/state/events_providers.dart';
import 'pending_card.dart';
import 'settings_section_page.dart';

/// The pages of Ajustes, each at `/events/:eventId/club/settings/<name>`.
enum SettingsSection {
  event,
  mats,
  staff,
  categories,
  tests,
  measures,
  warnings,
  organizations,
  rulebook,
}

/// «Ajustes» (TN-2, option B): what is still missing for the day, then an index of sections, each
/// its own page. On a phone the index and the page take turns; on a wide window they stand side by
/// side, as in «Mi cuenta».
class SettingsTab extends ConsumerWidget {
  const SettingsTab({
    super.key,
    required this.eventId,
    required this.unsaved,
    required this.mayLeave,
    this.section,
  });

  final String eventId;

  /// True while the event's fields have changes not saved, for the panel to ask before leaving.
  final ValueNotifier<bool> unsaved;

  /// Asks before leaving unsaved fields; false keeps the page.
  final Future<bool> Function() mayLeave;

  /// The open page's name; null on the index.
  final String? section;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = eventSettingsProvider(eventId);
    return AsyncView(
      value: ref.watch(provider),
      onRetry: () => ref.invalidate(provider),
      data: (settings) => LayoutBuilder(
        builder: (context, box) {
          final open = SettingsSection.values.asNameMap()[section];
          final index = _Index(
            eventId: eventId,
            settings: settings,
            selected: box.maxWidth >= 900
                ? open ?? SettingsSection.event
                : null,
            onOpen: (s) => _open(context, s),
          );
          if (box.maxWidth >= 900) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(width: 340, child: index),
                const VerticalDivider(width: 1),
                Expanded(child: _page(open ?? SettingsSection.event, settings)),
              ],
            );
          }
          if (open == null) return index;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _BackToIndex(eventId: eventId, mayLeave: mayLeave),
              Expanded(child: _page(open, settings)),
            ],
          );
        },
      ),
    );
  }

  Future<void> _open(BuildContext context, SettingsSection s) async {
    if (s.name == section) return;
    if (await mayLeave() && context.mounted) {
      context.replace('/events/$eventId/club/settings/${s.name}');
    }
  }

  Widget _page(SettingsSection open, EventSettings settings) =>
      SettingsSectionPage(
        key: ValueKey(open),
        eventId: eventId,
        section: open,
        settings: settings,
        unsaved: unsaved,
      );
}

class _BackToIndex extends StatelessWidget {
  const _BackToIndex({required this.eventId, required this.mayLeave});

  final String eventId;
  final Future<bool> Function() mayLeave;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: AppSpacing.s, top: AppSpacing.xs),
    child: Align(
      alignment: AlignmentDirectional.centerStart,
      child: TextButton.icon(
        style: TextButton.styleFrom(
          minimumSize: const Size(0, AppSizes.touchTarget),
        ),
        icon: const Icon(Icons.arrow_back),
        label: Text(AppLocalizations.of(context).settingsBackToIndex),
        onPressed: () async {
          if (await mayLeave() && context.mounted) {
            context.replace('/events/$eventId/club/settings');
          }
        },
      ),
    ),
  );
}

/// [competition]: a single event has no phases, so its rulebook is the event's (TN-1).
String sectionTitle(
  AppLocalizations l10n,
  SettingsSection s, {
  required bool competition,
}) => switch (s) {
  SettingsSection.event => l10n.settingsSectionEvent,
  SettingsSection.mats => l10n.settingsSectionMats,
  SettingsSection.staff => l10n.staffTitle,
  SettingsSection.categories => l10n.categoriesTitle,
  SettingsSection.tests => l10n.testsTitle,
  SettingsSection.measures => l10n.measuresTitle,
  SettingsSection.warnings => l10n.warningReasonsTitle,
  SettingsSection.organizations => l10n.organizationsTitle,
  SettingsSection.rulebook =>
    competition ? l10n.rulebookTitleEvent : l10n.rulebookTitle,
};

class _Index extends ConsumerWidget {
  const _Index({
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
    final theme = Theme.of(context);
    final missing = _missing(context, ref, l10n);
    final competition = ref.watch(isCompetitionProvider(eventId));
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.l),
      children: [
        if (missing.isNotEmpty) ...[
          PendingCard(title: l10n.settingsMissingTitle, items: missing),
          const SizedBox(height: AppSpacing.l),
        ],
        Card(
          margin: EdgeInsets.zero,
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              // Tests only with «Varias pruebas por categoría» (docs/producto/montar-evento.md).
              for (final (i, s)
                  in SettingsSection.values
                      .where(
                        (s) =>
                            s != SettingsSection.tests ||
                            settings.multipleTests,
                      )
                      .indexed) ...[
                if (i > 0) const Divider(height: 1),
                ListTile(
                  selected: s == selected,
                  selectedTileColor: theme.colorScheme.secondaryContainer,
                  selectedColor: theme.colorScheme.onSecondaryContainer,
                  minTileHeight: 64,
                  title: Text(
                    sectionTitle(l10n, s, competition: competition),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(_hint(l10n, s)),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => onOpen(s),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  String _hint(AppLocalizations l10n, SettingsSection s) {
    final withReferee = settings.matReferees.whereType<String>().length;
    return switch (s) {
      SettingsSection.event => l10n.settingsSectionEventHint,
      SettingsSection.mats => l10n.settingsSectionMatsHint(
        settings.matReferees.length,
        withReferee,
      ),
      SettingsSection.staff => l10n.settingsSectionStaffHint(
        settings.staff.length,
      ),
      SettingsSection.categories => l10n.settingsSectionCategoriesHint(
        settings.categories.length,
      ),
      SettingsSection.tests => l10n.settingsSectionTestsHint(
        settings.tests.length,
      ),
      SettingsSection.measures => l10n.settingsSectionMeasuresHint,
      SettingsSection.warnings => l10n.settingsSectionWarningsHint,
      SettingsSection.organizations => l10n.settingsSectionOrganizationsHint(
        settings.organizations.length,
      ),
      SettingsSection.rulebook => l10n.settingsSectionRulebookHint,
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
    if (me == null || me.phaseState == PhaseState.finished) return const [];
    final participants = ref.watch(participantsProvider(eventId)).value;
    final withoutTests = !settings.multipleTests || settings.tests.isEmpty
        ? 0
        : settings.categories.where((c) => c.testIds.isEmpty).length;
    final withReferee = settings.matReferees.whereType<String>().length;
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
      if (withReferee < settings.matReferees.length)
        (
          title: l10n.settingsMissingReferees,
          hint: l10n.liveOf(withReferee, settings.matReferees.length),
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
