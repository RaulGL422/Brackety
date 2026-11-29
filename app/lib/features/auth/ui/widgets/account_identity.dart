import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/account.dart';
import '../../state/account_controller.dart';

/// Who is signed in, as a square of initials: the organization's, else the email's.
class AccountInitials extends ConsumerWidget {
  const AccountInitials({super.key, this.large = false});

  /// Heading «Mi cuenta» rather than a menu.
  final bool large;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final account = ref.watch(accountProvider).value;
    final size = large ? 56.0 : 36.0;
    final style = large
        ? theme.textTheme.headlineSmall
        : theme.textTheme.titleMedium;
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: theme.colorScheme.onSurface,
          borderRadius: BorderRadius.circular(AppRadius.m),
        ),
        child: Text(
          initialsOf(accountName(account) ?? account?.email ?? ''),
          style: style?.copyWith(
            color: theme.colorScheme.surface,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

/// The initials, then the organization (or the email) and the email under it.
class AccountIdentity extends ConsumerWidget {
  const AccountIdentity({super.key, this.large = false});

  /// Heading «Mi cuenta» rather than a menu.
  final bool large;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final account = ref.watch(accountProvider).value;
    final email = account?.email ?? '';
    final name = accountName(account) ?? email;
    return Row(
      children: [
        AccountInitials(large: large),
        const SizedBox(width: AppSpacing.m),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style:
                    (large
                            ? theme.textTheme.titleLarge
                            : theme.textTheme.titleSmall)
                        ?.copyWith(color: theme.colorScheme.onSurface),
              ),
              if (name != email)
                Text(
                  email,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The organization the account runs, if any.
String? accountName(Account? account) =>
    account?.profiles.map((p) => p.organizationName).nonNulls.firstOrNull;

/// «Club Yoseikan Sevilla» → «CY»; «ana@ejemplo.es» → «A».
String initialsOf(String name) {
  final words = name
      .split('@')
      .first
      .split(RegExp(r'[\s._-]+'))
      .where((w) => w.isNotEmpty)
      .toList();
  return words.take(2).map((w) => w.characters.first.toUpperCase()).join();
}
