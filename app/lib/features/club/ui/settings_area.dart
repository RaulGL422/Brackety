import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/settings_style.dart';
import '../../../core/settings_tile.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/event_settings.dart';
import '../../events/state/club_providers.dart';
import '../../events/state/events_providers.dart';
import 'settings_index.dart';
import 'settings_section_page.dart';

/// The pages of Ajustes, each at `/events/:eventId/club/settings/<name>`.
enum SettingsSection {
  event,
  rulebook,
  mats,
  prizes,
  categories,
  tests,
  staff,
  organizations,
  downloads,
}

/// The index's themes, in order, each with its pages.
enum SettingsGroup {
  event([
    SettingsSection.event,
    SettingsSection.rulebook,
    SettingsSection.mats,
    SettingsSection.categories,
    SettingsSection.prizes,
  ]),
  competition([SettingsSection.tests]),
  people([SettingsSection.staff, SettingsSection.organizations]),
  data([SettingsSection.downloads]);

  const SettingsGroup(this.sections);

  final List<SettingsSection> sections;
}

/// Every page of Ajustes changes the event but the downloads: with it blocked the rest stay closed
/// and the index sums them up.
bool opensBlocked(SettingsSection s) => s == SettingsSection.downloads;

IconData sectionIcon(SettingsSection s) => switch (s) {
  SettingsSection.event => Icons.event_note_outlined,
  SettingsSection.rulebook => Icons.menu_book_outlined,
  SettingsSection.mats => Icons.grid_view_outlined,
  SettingsSection.prizes => Icons.workspace_premium_outlined,
  SettingsSection.categories => Icons.category_outlined,
  SettingsSection.tests => Icons.format_list_numbered,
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
    this.item,
  });

  final String eventId;

  /// True while the event's fields have changes not saved, for the panel to ask before leaving.
  final ValueNotifier<bool> unsaved;

  /// Asks before leaving unsaved fields; false keeps the page.
  final Future<bool> Function() mayLeave;

  /// The open page's name; null on the index.
  final String? section;

  /// One thing inside the open page (a person, a club); null on the page itself.
  final String? item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = eventSettingsProvider(eventId);
    final blocked = ref.watch(eventBlockedProvider(eventId));
    return AsyncView(
      value: ref.watch(provider),
      onRetry: () => ref.invalidate(provider),
      data: (settings) => SettingsStyle(
        child: LayoutBuilder(
          builder: (context, box) {
            final asked = SettingsSection.values.asNameMap()[section];
            final open = blocked && asked != null && !opensBlocked(asked)
                ? null
                : asked;
            final first = blocked
                ? SettingsSection.downloads
                : SettingsSection.event;
            final index = SettingsIndex(
              eventId: eventId,
              settings: settings,
              selected: box.maxWidth >= 900 ? open ?? first : null,
              onOpen: (s) => _open(context, s),
            );
            if (box.maxWidth >= 900) {
              return _wide(index, open ?? first, settings);
            }
            if (open == null) return index;
            // A phone's app bar already has the title and the way back.
            if (WindowSize.of(context) == WindowSize.compact) {
              return _page(open, settings);
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _BackToIndex(
                  eventId: eventId,
                  mayLeave: mayLeave,
                  // Inside a page, back goes to the page.
                  to: item == null ? null : section,
                ),
                Expanded(child: _page(open, settings)),
              ],
            );
          },
        ),
      ),
    );
  }

  /// The index at the left and the page at the right; inside a page, the way back to it.
  Widget _wide(Widget index, SettingsSection open, EventSettings settings) =>
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 320, child: index),
          const VerticalDivider(width: 1),
          Expanded(
            child: item == null
                ? _page(open, settings)
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _BackToIndex(
                        eventId: eventId,
                        mayLeave: mayLeave,
                        to: section,
                      ),
                      Expanded(child: _page(open, settings)),
                    ],
                  ),
          ),
        ],
      );

  Future<void> _open(BuildContext context, SettingsSection s) async {
    if (s.name == section && item == null) return;
    if (await mayLeave() && context.mounted) {
      context.replace('/events/$eventId/club/settings/${s.name}');
    }
  }

  Widget _page(SettingsSection open, EventSettings settings) =>
      SettingsSectionPage(
        key: ValueKey((open, item)),
        eventId: eventId,
        section: open,
        item: item,
        settings: settings,
        unsaved: unsaved,
      );
}

class _BackToIndex extends StatelessWidget {
  const _BackToIndex({required this.eventId, required this.mayLeave, this.to});

  final String eventId;
  final Future<bool> Function() mayLeave;
  final String? to;

  @override
  Widget build(BuildContext context) => SettingsBackToIndex(
    onPressed: () async {
      if (await mayLeave() && context.mounted) {
        context.replace(
          '/events/$eventId/club/settings${to == null ? '' : '/$to'}',
        );
      }
    },
  );
}

/// [competition]: a single event has no phases, so its rulebook is the event's (TN-1).
String sectionTitle(
  AppLocalizations l10n,
  SettingsSection s, {
  required bool competition,
  bool oneSport = false,
}) => switch (s) {
  SettingsSection.event => l10n.settingsSectionEvent,
  SettingsSection.staff => l10n.staffTitle,
  SettingsSection.categories => l10n.categoriesTitle,
  SettingsSection.tests => oneSport ? l10n.testsTitleOne : l10n.testsTitle,
  SettingsSection.organizations => l10n.organizationsTitle,
  SettingsSection.rulebook =>
    competition ? l10n.rulebookTitleEvent : l10n.rulebookTitle,
  SettingsSection.mats => l10n.clubMats,
  SettingsSection.prizes => l10n.settingsSectionPrizes,
  SettingsSection.downloads => l10n.settingsSectionDownloads,
};

String groupTitle(AppLocalizations l10n, SettingsGroup g) => switch (g) {
  SettingsGroup.event => l10n.settingsGroupEvent,
  SettingsGroup.competition => l10n.settingsGroupCompetition,
  SettingsGroup.people => l10n.settingsGroupPeople,
  SettingsGroup.data => l10n.settingsGroupData,
};
