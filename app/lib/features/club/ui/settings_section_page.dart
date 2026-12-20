import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/sheet_card.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/event_settings.dart';
import '../../events/state/events_providers.dart';
import '../../rulebook/documents_ui.dart';
import '../../rulebook/rulebook_ui.dart';
import 'categories_editor.dart';
import 'downloads_section.dart';
import 'export_audit_section.dart';
import 'mats_tab.dart';
import 'organizations_editor.dart';
import 'podium_editor.dart';
import 'prizes_editor.dart';
import 'settings_area.dart';
import 'settings_tab.dart';
import 'tests_editor.dart';

/// The title and intro of a page inside another: a person, a club.
typedef ItemHeading = ({String title, String about});

ItemHeading? itemHeading(
  AppLocalizations l10n,
  EventSettings? settings,
  SettingsSection section,
  String? item,
) {
  if (settings == null || item == null) return null;
  switch (section) {
    case SettingsSection.staff:
      if (item == 'new') {
        return (title: l10n.staffPageAdd, about: l10n.staffNewAbout);
      }
      if (item.startsWith('qr-')) {
        return (title: l10n.qrAccessTitle, about: l10n.staffQrAbout);
      }
      final person = settings.staff.where((m) => m.id == item).firstOrNull;
      if (person == null) return null;
      return (
        title: person.personName ?? person.username,
        about: l10n.staffPersonAbout,
      );
    case SettingsSection.organizations:
      final club = settings.organizations
          .where((o) => o.id == item)
          .firstOrNull;
      return club == null ? null : (title: club.name, about: l10n.clubAbout);
    default:
      return null;
  }
}

/// One page of Ajustes: its title and what it edits.
class SettingsSectionPage extends StatelessWidget {
  const SettingsSectionPage({
    super.key,
    required this.eventId,
    required this.section,
    this.item,
    required this.settings,
    required this.unsaved,
  });

  final String eventId;
  final SettingsSection section;

  /// One thing inside the page: a person of Personal, a club of Clubes.
  final String? item;
  final EventSettings settings;
  final ValueNotifier<bool> unsaved;

  @override
  Widget build(BuildContext context) {
    final title = _Title(
      eventId: eventId,
      section: section,
      oneSport: settings.tests.length == 1,
      item: itemHeading(AppLocalizations.of(context), settings, section, item),
    );
    if (section == SettingsSection.event) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          title,
          Expanded(
            child: _Readable(
              child: EventSettingsForm(
                eventId: eventId,
                initial: settings,
                unsaved: unsaved,
              ),
            ),
          ),
        ],
      );
    }
    return ListView(
      // Room under the last button, so a toast never covers it.
      padding: const EdgeInsets.only(bottom: 96),
      children: [
        title,
        _Readable(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.l),
            child: _content(context),
          ),
        ),
      ],
    );
  }

  /// The page of a section saved on its own.
  Widget _content(BuildContext context) {
    return switch (section) {
      SettingsSection.staff => StaffSettings(
        eventId: eventId,
        settings: settings,
        item: item,
      ),
      SettingsSection.categories => CategoriesEditor(
        eventId: eventId,
        categories: settings.categories,
        // Without tests (an older event) the category still says how it competes.
        teams: true,
        sharedMats: settings.sharedMats,
        eventPodium: settings.podium,
        format: settings.tests.isEmpty,
        tests: settings.tests,
        variants: settings.variants,
        settings: settings,
        eventDate: settings.date,
      ),
      SettingsSection.tests => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.l,
        children: [
          TestsEditor(eventId: eventId, settings: settings),
          PodiumEditor(eventId: eventId, settings: settings, ties: true),
        ],
      ),
      SettingsSection.prizes => PrizesEditor(
        eventId: eventId,
        settings: settings,
      ),
      SettingsSection.mats => MatsTab(eventId: eventId, embedded: true),
      SettingsSection.organizations => OrganizationsEditor(
        eventId: eventId,
        organizations: settings.organizations,
        item: item,
      ),
      // Files are saved from the web, on a computer; who downloaded shows everywhere.
      SettingsSection.downloads =>
        kIsWeb
            ? DownloadsSection(eventId: eventId)
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.l,
                children: [
                  Text(AppLocalizations.of(context).downloadsWebOnly),
                  ExportAuditSection(eventId: eventId),
                ],
              ),
      _ => _rulebookCards(context, settings),
    };
  }

  // The general rulebook, each test's own, and the documents of interest: one card each.
  Widget _rulebookCards(BuildContext context, EventSettings settings) {
    final l10n = AppLocalizations.of(context);
    final tests = [
      for (final t in settings.tests)
        if (t.id != null) t,
    ];
    final several = tests.length > 1;
    final sport = settings.discipline;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.l,
      children: [
        SheetCard(
          title: several || sport == null
              ? l10n.rulebookGeneral
              : l10n.rulebookOfSport(sport),
          children: [
            Text(l10n.rulebookGeneralAbout),
            RulebookSection(eventId: eventId, row: true),
          ],
        ),
        if (several)
          SheetCard(
            title: l10n.rulebookPerTest,
            children: [
              Text(l10n.rulebookPerTestHint),
              for (final test in tests) ...[
                const Divider(height: 1),
                RulebookSection(
                  key: ValueKey(test.id),
                  eventId: eventId,
                  testId: test.id,
                  label: test.name,
                  row: true,
                ),
              ],
              const Divider(height: 1),
              Text(
                l10n.rulebookPerTestLater,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        SheetCard(
          title: l10n.documentsTitle,
          children: [
            Text(l10n.documentsHint),
            DocumentsSection(eventId: eventId),
          ],
        ),
      ],
    );
  }
}

/// The page's icon and name, and a line on what it is for.
class _Title extends ConsumerWidget {
  const _Title({
    required this.eventId,
    required this.section,
    required this.oneSport,
    this.item,
  });

  final String eventId;
  final SettingsSection section;
  final bool oneSport;
  final ItemHeading? item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final about = Text(
      item?.about ??
          (section == SettingsSection.tests && oneSport
              ? l10n.settingsAboutTestsOne
              : _about(l10n, section)),
      style: theme.textTheme.bodyMedium?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
    // On a phone the app bar names the page: only what it is for.
    final compact = WindowSize.of(context) == WindowSize.compact;
    return Padding(
      padding: const EdgeInsetsDirectional.only(
        start: AppSpacing.l,
        top: AppSpacing.l,
        end: AppSpacing.l,
      ),
      child: _Readable(child: compact ? about : _header(context, ref, about)),
    );
  }

  Widget _header(BuildContext context, WidgetRef ref, Widget about) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: BracketyColors.of(context).actionContainer,
            borderRadius: BorderRadius.circular(AppRadius.l),
          ),
          child: Icon(
            sectionIcon(section),
            color: BracketyColors.of(context).onActionContainer,
          ),
        ),
        const SizedBox(width: AppSpacing.m),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text(
                  item?.title ??
                      sectionTitle(
                        l10n,
                        section,
                        competition: ref.watch(isCompetitionProvider(eventId)),
                        oneSport: oneSport,
                      ),
                  style: theme.textTheme.headlineSmall,
                ),
              ),
              about,
            ],
          ),
        ),
      ],
    );
  }

  static String _about(AppLocalizations l10n, SettingsSection s) => switch (s) {
    SettingsSection.event => l10n.settingsAboutEvent,
    SettingsSection.rulebook => l10n.settingsAboutRulebook,
    SettingsSection.mats => l10n.settingsAboutMats,
    SettingsSection.prizes => l10n.settingsAboutPrizes,
    SettingsSection.categories => l10n.settingsAboutCategories,
    SettingsSection.tests => l10n.settingsAboutTests,
    SettingsSection.staff => l10n.settingsAboutStaff,
    SettingsSection.organizations => l10n.settingsAboutOrganizations,
    SettingsSection.downloads => l10n.settingsAboutDownloads,
  };
}

/// Forms keep a readable width on wide windows instead of stretching across them.
class _Readable extends StatelessWidget {
  const _Readable({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.topStart,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: AppSizes.readingMaxWidth),
      child: child,
    ),
  );
}
