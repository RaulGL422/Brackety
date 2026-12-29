import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../auth/state/account_controller.dart';
import '../../auth/ui/confirm_sign_out.dart';
import '../../auth/ui/widgets/account_identity.dart';

enum _AccountItem { account, appSettings, changelog, legal, report, signOut }

/// One labelled button instead of three bare icons: people did not know what each one did.
/// Inside, who is signed in, then «Mi cuenta» apart from «Ajustes de la app» (Raul, 2026-11-26).
class AccountMenu extends ConsumerWidget {
  const AccountMenu({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final error = Theme.of(context).colorScheme.error;
    // An account let in by QR has no settings of its own.
    final temporary =
        ref.watch(accountProvider.select((a) => a.value?.temporary)) ?? false;
    // Only against the debug server: what each build brings, to know what to try.
    final debug = ref.watch(debugStatusProvider).value != null;
    return PopupMenuButton<_AccountItem>(
      tooltip: l10n.accountMenu,
      onSelected: (item) => switch (item) {
        _AccountItem.account => context.push('/settings'),
        _AccountItem.appSettings => context.push('/app-settings'),
        _AccountItem.changelog => context.push('/changelog'),
        _AccountItem.legal => _openLegal(context),
        _AccountItem.report => context.push('/report'),
        _AccountItem.signOut => confirmSignOut(context, ref),
      },
      itemBuilder: (_) => [
        const PopupMenuItem(enabled: false, child: AccountIdentity()),
        const PopupMenuDivider(),
        if (!temporary) ...[
          _item(
            _AccountItem.account,
            Icons.person_outline,
            l10n.settingsTitle,
            l10n.menuAccountHint,
          ),
          _item(
            _AccountItem.appSettings,
            Icons.tune,
            l10n.appSettingsTitle,
            l10n.menuAppSettingsHint,
          ),
        ],
        if (debug)
          _item(
            _AccountItem.changelog,
            Icons.history,
            CoreLocalizations.of(context).changelogMenu,
            null,
          ),
        if (!temporary)
          _item(
            _AccountItem.legal,
            Icons.description_outlined,
            l10n.settingsLegalRow,
            null,
          ),
        _item(_AccountItem.report, Icons.outlined_flag, l10n.reportTitle, null),
        const PopupMenuDivider(),
        PopupMenuItem(
          value: _AccountItem.signOut,
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            iconColor: error,
            textColor: error,
            leading: const Icon(Icons.logout),
            title: Text(l10n.logout),
          ),
        ),
        // Which version this device runs, at a glance.
        const PopupMenuItem(enabled: false, child: AppVersionText()),
      ],
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s,
          vertical: AppSpacing.s,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const AccountInitials(),
            const SizedBox(width: AppSpacing.s),
            Flexible(
              child: Text(
                l10n.accountMenu,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
            const Icon(Icons.arrow_drop_down),
          ],
        ),
      ),
    );
  }
}

PopupMenuItem<_AccountItem> _item(
  _AccountItem value,
  IconData icon,
  String title,
  String? hint,
) => PopupMenuItem(
  value: value,
  child: ListTile(
    contentPadding: EdgeInsets.zero,
    leading: Icon(icon),
    title: Text(title),
    subtitle: hint == null ? null : Text(hint),
  ),
);

/// «Mi cuenta» under the legal texts, so their «‹ Mi cuenta» goes where it says.
void _openLegal(BuildContext context) {
  context.push('/settings');
  context.push('/settings/legal');
}
