import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../appearance/data/device_prefs.dart';
import '../../appearance/state/device_prefs_provider.dart';
import '../state/account_controller.dart';
import 'settings/appearance_section.dart';
import 'settings/connection_tile.dart';
import 'settings/device_sections.dart';
import 'settings/language_section.dart';
import 'settings/settings_area.dart';

/// «Ajustes de la app» (Raul, 2026-11-26): how Brackety looks, speaks and rings on this device,
/// and what version it runs. The account's own matters are in «Mi cuenta».
class AppSettingsScreen extends ConsumerWidget {
  const AppSettingsScreen({super.key, this.section});

  /// The open page (`/app-settings/<section>`); null on the index.
  final String? section;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final core = CoreLocalizations.of(context);
    final prefs = ref.watch(devicePrefsProvider);
    final debug = ref.watch(debugStatusProvider).value != null;
    return SettingsArea(
      title: l10n.appSettingsTitle,
      basePath: '/app-settings',
      section: section,
      other: (l10n.appGoToAccount, '/settings'),
      footer: const _Version(),
      groups: [
        _preferences(l10n, prefs),
        SettingsEntryGroup(l10n.appGroupAbout, [
          // The changes are only published against the debug server.
          if (debug)
            SettingsEntry(
              id: 'changelog',
              title: core.changelogMenu,
              onTap: (context) => context.push('/changelog'),
            ),
          SettingsEntry(
            id: 'licenses',
            title: core.licenses,
            onTap: (context) => showLicensePage(context: context),
          ),
        ]),
      ],
    );
  }
}

/// Language and appearance, text, my events and the scoreboard: each row sums up its page.
SettingsEntryGroup _preferences(AppLocalizations l10n, DevicePrefs prefs) =>
    SettingsEntryGroup(l10n.appGroupPrefs, [
      SettingsEntry(
        id: 'language',
        title: l10n.appLanguageAppearance,
        // On a phone they stand on the index itself, as on the canvas.
        inline: true,
        page: (_) => const _LanguageAndAppearance(),
      ),
      SettingsEntry(
        id: 'text',
        title: l10n.prefsText,
        subtitle: switch (prefs.textScale) {
          final scale? => textSizeLabel(l10n, scale),
          null => l10n.prefsTextDevice,
        },
        page: (_) => const TextContrastSection(),
      ),
      SettingsEntry(
        id: 'events',
        title: l10n.eventsTitle,
        subtitle: switch (prefs.finished) {
          FinishedShown.latest => l10n.prefsFinishedLatest,
          FinishedShown.all => l10n.prefsFinishedAll,
          FinishedShown.none => l10n.prefsFinishedNone,
        },
        page: (_) => const MyEventsPrefsSection(),
      ),
      SettingsEntry(
        id: 'scoreboard',
        title: l10n.prefsScoreboard,
        subtitle: _scoreboardSummary(l10n, prefs),
        page: (_) => const ScoreboardPrefsSection(),
      ),
    ]);

/// «Campana, vibración»: what is on while scoring, or that nothing is.
String _scoreboardSummary(AppLocalizations l10n, DevicePrefs prefs) {
  final on = [
    if (prefs.bell) l10n.prefsBellShort,
    if (prefs.vibrate) l10n.prefsVibrateShort,
    if (prefs.keepScreenOn) l10n.prefsScreenOnShort,
  ].join(l10n.listSeparator);
  if (on.isEmpty) return l10n.prefsAllOff;
  return on.characters.first.toUpperCase() + on.characters.skip(1).string;
}

class _LanguageAndAppearance extends ConsumerWidget {
  const _LanguageAndAppearance();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // The language travels with the account (its emails use it too): shown once it is loaded.
    final locale = ref.watch(accountProvider.select((a) => a.value?.locale));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (locale != null) LanguageSection(locale: locale),
        const AppearanceSection(),
      ],
    );
  }
}

/// Which server this device talks to and what version it runs.
class _Version extends StatelessWidget {
  const _Version();

  @override
  Widget build(BuildContext context) => const Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      ConnectionTile(),
      Padding(
        padding: EdgeInsets.symmetric(vertical: AppSpacing.m),
        child: AppVersionText(),
      ),
    ],
  );
}
