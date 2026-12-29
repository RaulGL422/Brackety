import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../events/state/events_providers.dart';
import '../state/offline_sync.dart';

/// On a blocked event, what was scored without network and waits on the device until it is unblocked.
class BlockedPending extends ConsumerWidget {
  const BlockedPending({super.key, required this.eventId});

  final String? eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = eventId;
    final count = ref.watch(
      offlineSyncProvider.select(
        (s) => s.ops
            .where((o) => !o.rejected && s.views[o.matchId]?.eventId == id)
            .length,
      ),
    );
    if (id == null || count == 0 || !ref.watch(eventBlockedProvider(id))) {
      return const SizedBox.shrink();
    }
    final l10n = AppLocalizations.of(context);
    final warning = BracketyColors.of(context).warning;
    return Container(
      margin: const EdgeInsets.all(AppSpacing.l),
      padding: const EdgeInsets.all(AppSpacing.l),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLowest,
        border: Border.all(color: warning, width: 2),
        borderRadius: BorderRadius.circular(AppRadius.m),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.m,
        children: [
          Icon(Icons.schedule, color: warning),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '${l10n.eventBlockedPending(count)} ',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  TextSpan(text: l10n.eventBlockedPendingHint),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
