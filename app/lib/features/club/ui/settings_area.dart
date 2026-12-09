import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/event_settings.dart';
import '../../events/state/club_providers.dart';
import 'settings_index.dart';
import 'settings_section_page.dart';

/// The pages of Ajustes, each at `/events/:eventId/club/settings/<name>`. The mats are in their own
/// tab, «Tapices» (docs/producto/panel-club-rediseno.md, 9).
enum SettingsSection {
  event,
  rulebook,
  categories,
  tests,
  podiums,
  measures,
  warnings,
  staff,
  organizations,
  downloads,
}

/// The index's themes, in order, each with its pages.
enum SettingsGroup {
  event([SettingsSection.event, SettingsSection.rulebook]),
  competition([
    SettingsSection.categories,
    SettingsSection.tests,
    SettingsSection.podiums,
    SettingsSection.measures,
    SettingsSection.warnings,
  ]),
  people([SettingsSection.staff, SettingsSection.organizations]),
  data([SettingsSection.downloads]);

  const SettingsGroup(this.sections);

  final List<SettingsSection> sections;
}

IconData sectionIcon(SettingsSection s) => switch (s) {
  SettingsSection.event => Icons.event_note_outlined,
  SettingsSection.rulebook => Icons.menu_book_outlined,
  SettingsSection.categories => Icons.category_outlined,
  SettingsSection.tests => Icons.format_list_numbered,
  SettingsSection.podiums => Icons.emoji_events_outlined,
  SettingsSection.measures => Icons.straighten,
  SettingsSection.warnings => Icons.flag_outlined,
  SettingsSection.staff => Icons.badge_outlined,
  SettingsSection.organizations => Icons.groups_outlined,
  SettingsSection.downloads => Icons.download_outlined,
};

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
          final index = SettingsIndex(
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
                SizedBox(width: 320, child: index),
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
  SettingsSection.staff => l10n.staffTitle,
  SettingsSection.categories => l10n.categoriesTitle,
  SettingsSection.tests => l10n.testsTitle,
  SettingsSection.podiums => l10n.settingsSectionPodiums,
  SettingsSection.measures => l10n.measuresTitle,
  SettingsSection.warnings => l10n.warningReasonsTitle,
  SettingsSection.organizations => l10n.organizationsTitle,
  SettingsSection.rulebook =>
    competition ? l10n.rulebookTitleEvent : l10n.rulebookTitle,
  SettingsSection.downloads => l10n.settingsSectionDownloads,
};

String groupTitle(AppLocalizations l10n, SettingsGroup g) => switch (g) {
  SettingsGroup.event => l10n.settingsGroupEvent,
  SettingsGroup.competition => l10n.settingsGroupCompetition,
  SettingsGroup.people => l10n.settingsGroupPeople,
  SettingsGroup.data => l10n.settingsGroupData,
};
