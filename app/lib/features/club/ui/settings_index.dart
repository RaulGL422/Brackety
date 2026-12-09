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
import 'podium_fields.dart';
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
          _GroupHeading(groupTitle(l10n, g)),
          Card(
            margin: const EdgeInsets.only(bottom: AppSpacing.l),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                // Tests only with «Varias pruebas por categoría» (docs/producto/montar-evento.md).
                for (final (i, s) in g.sections.where(_shown).indexed) ...[
                  if (i > 0) const Divider(height: 1, indent: 72),
                  _SectionTile(
                    section: s,
                    title: sectionTitle(l10n, s, competition: competition),
                    hint: _hint(l10n, s),
                    selected: s == selected,
                    onTap: () => onOpen(s),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }

  bool _shown(SettingsSection s) =>
      s != SettingsSection.tests || settings.multipleTests;

  String _hint(AppLocalizations l10n, SettingsSection s) {
    return switch (s) {
      SettingsSection.event => l10n.settingsSectionEventHint,
      SettingsSection.staff => l10n.settingsSectionStaffHint(
        settings.staff.length,
      ),
      SettingsSection.categories => l10n.settingsSectionCategoriesHint(
        settings.categories.length,
      ),
      SettingsSection.tests => l10n.settingsSectionTestsHint(
        settings.tests.length,
      ),
      SettingsSection.podiums => podiumSummary(l10n, settings.podium),
      SettingsSection.measures => l10n.settingsSectionMeasuresHint,
      SettingsSection.warnings => l10n.settingsSectionWarningsHint,
      SettingsSection.organizations => l10n.settingsSectionOrganizationsHint(
        settings.organizations.length,
      ),
      SettingsSection.rulebook => l10n.settingsSectionRulebookHint,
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
    if (me == null || me.phaseState == PhaseState.finished) return const [];
    final participants = ref.watch(participantsProvider(eventId)).value;
    final withoutTests = !settings.multipleTests || settings.tests.isEmpty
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
          go: () => context.replace('/events/$eventId/club/control'),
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

class _GroupHeading extends StatelessWidget {
  const _GroupHeading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: AppSpacing.s,
      ),
      child: Semantics(
        header: true,
        child: Text(
          text,
          style: theme.textTheme.titleSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

/// A page of the index: its icon in a square, its name and what it holds now. Selected (wide
/// windows), an action-coloured bar on its edge as well as the fill.
class _SectionTile extends StatelessWidget {
  const _SectionTile({
    required this.section,
    required this.title,
    required this.hint,
    required this.selected,
    required this.onTap,
  });

  final SettingsSection section;
  final String title;
  final String hint;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = BracketyColors.of(context);
    return Material(
      color: selected ? colors.actionContainer : Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Semantics(
          selected: selected,
          button: true,
          child: Container(
            constraints: const BoxConstraints(minHeight: 64),
            decoration: BoxDecoration(
              border: BorderDirectional(
                start: BorderSide(
                  color: selected ? colors.action : Colors.transparent,
                  width: 4,
                ),
              ),
            ),
            padding: const EdgeInsetsDirectional.fromSTEB(
              AppSpacing.m,
              AppSpacing.m,
              AppSpacing.m,
              AppSpacing.m,
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: selected
                        ? colors.action
                        : scheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(AppRadius.l),
                  ),
                  child: Icon(
                    sectionIcon(section),
                    size: 22,
                    color: selected ? colors.onAction : scheme.onSurface,
                  ),
                ),
                const SizedBox(width: AppSpacing.m),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: selected ? colors.onActionContainer : null,
                        ),
                      ),
                      Text(
                        hint,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: selected
                              ? colors.onActionContainer
                              : scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right,
                  color: selected
                      ? colors.onActionContainer
                      : scheme.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
