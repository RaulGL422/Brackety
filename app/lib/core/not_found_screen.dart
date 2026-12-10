import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/state/session_controller.dart';
import '../l10n/gen/app_localizations.dart';

/// An address that leads nowhere: what happened, the address itself (to report the broken link)
/// and one way out, to the events or, signed out, to the start.
class NotFoundScreen extends ConsumerWidget {
  const NotFoundScreen({super.key, required this.path});

  final String path;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final signedIn =
        ref.watch(sessionProvider.select((s) => s.status)) ==
        SessionStatus.signedIn;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                spacing: AppSpacing.l,
                children: [
                  ExcludeSemantics(
                    child: Text(
                      '404',
                      style: theme.textTheme.displayLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: theme.colorScheme.outlineVariant,
                      ),
                    ),
                  ),
                  Semantics(
                    header: true,
                    child: Text(
                      l10n.notFoundTitle,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineMedium,
                    ),
                  ),
                  Text(
                    l10n.notFoundBody(path),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  FilledButton(
                    onPressed: () => context.go('/'),
                    child: Text(
                      signedIn ? l10n.notFoundToEvents : l10n.notFoundToStart,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
