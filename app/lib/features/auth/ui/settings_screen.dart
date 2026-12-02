import 'package:brackety_core/brackety_core.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/up_button.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../data/account.dart';
import '../data/api_error.dart';
import '../state/account_controller.dart';
import 'settings/account_section.dart';
import 'settings/data_sections.dart';
import 'settings/legal_section.dart';
import 'settings/profiles_section.dart';
import 'settings/settings_area.dart';
import 'settings/sign_in_methods_section.dart';
import 'widgets/account_identity.dart';
import 'widgets/form_message.dart';

/// «Mi cuenta»: what belongs to the account. It needs the server (Offline rule): without it, an error and a retry.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key, this.section});

  /// The open page (`/settings/<section>`); null on the index.
  final String? section;

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  @override
  void initState() {
    super.initState();
    // The account loaded at sign-in may be old (a validation, a verification elsewhere).
    // Once on entering, at the index: every page reloading it would, offline, swap the open
    // page for the load error.
    if (widget.section != null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.invalidate(accountProvider);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final account = ref.watch(accountProvider);
    if (account case AsyncValue(:final value?, hasError: false)) {
      return _Area(account: value, section: widget.section);
    }
    return Scaffold(
      appBar: AppBar(
        leading: UpButton(label: l10n.eventsTitle, fallback: '/'),
        leadingWidth: UpButton.leadingWidth(context),
        title: Text(l10n.settingsTitle),
      ),
      body: switch (account) {
        AsyncValue(:final error?, isLoading: false) => _LoadError(
          noServer: error is DioException && ApiError.from(error).noResponse,
          onRetry: () => ref.invalidate(accountProvider),
        ),
        AsyncValue(isLoading: true) => const Center(
          child: CircularProgressIndicator(),
        ),
        // Signed out: the router is already leaving.
        _ => const SizedBox.shrink(),
      },
    );
  }
}

/// What belongs to the account wherever it signs in, one page per row as on Raul's canvas
/// (2026-11-26); the device's own choices are in «Ajustes de la app».
class _Area extends StatelessWidget {
  const _Area({required this.account, required this.section});

  final Account account;
  final String? section;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SettingsArea(
      title: l10n.settingsTitle,
      basePath: '/settings',
      section: section,
      other: (l10n.appGoToAppSettings, '/app-settings'),
      header: const Padding(
        padding: EdgeInsets.only(bottom: AppSpacing.xl),
        child: AccountIdentity(large: true),
      ),
      footer: const LogoutButton(),
      groups: [
        _access(l10n),
        SettingsEntryGroup(l10n.accountGroupWho, [
          SettingsEntry(
            id: 'profiles',
            title: l10n.settingsProfiles,
            page: (_) => ProfilesSection(account: account),
          ),
        ]),
        _privacy(l10n),
      ],
    );
  }

  SettingsEntryGroup _access(AppLocalizations l10n) {
    final verified = account.emailVerified
        ? l10n.settingsEmailVerified
        : l10n.settingsEmailUnverified;
    return SettingsEntryGroup(l10n.accountGroupAccess, [
      SettingsEntry(
        id: 'email',
        title: l10n.settingsEmailRow,
        subtitle: l10n.settingsEmailRowSummary(account.email, verified),
        page: (_) => AccountSection(account: account),
      ),
      SettingsEntry(
        id: 'access',
        title: l10n.settingsAccessRow,
        subtitle: [
          if (account.hasPassword) l10n.passwordLabel,
          if (account.google != null) l10n.signInGoogle,
        ].join(l10n.listSeparator),
        page: (_) => SignInMethodsSection(account: account),
      ),
    ]);
  }

  static SettingsEntryGroup _privacy(AppLocalizations l10n) =>
      SettingsEntryGroup(l10n.accountGroupPrivacy, [
        SettingsEntry(
          id: 'data',
          title: l10n.settingsDataRow,
          subtitle: l10n.settingsDataRowHint,
          page: (_) => const ExportSection(),
        ),
        SettingsEntry(
          id: 'legal',
          title: l10n.settingsLegalRow,
          subtitle: [
            l10n.legalPrivacyShort,
            l10n.legalTermsShort,
            l10n.legalCookiesShort,
          ].join(l10n.listSeparator),
          page: (_) => const LegalSection(),
        ),
        SettingsEntry(
          id: 'delete',
          title: l10n.settingsDeleteRow,
          danger: true,
          page: (_) => const DangerZoneSection(),
        ),
      ]);
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.noServer, required this.onRetry});

  final bool noServer;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.l),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.formMaxWidth),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FormMessage.error(
                noServer
                    ? l10n.noServer
                    : CoreLocalizations.of(context).loadError,
              ),
              const SizedBox(height: AppSpacing.l),
              OutlinedButton(
                onPressed: onRetry,
                child: Text(CoreLocalizations.of(context).retry),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
