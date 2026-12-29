import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/gen/app_localizations.dart';
import '../events/data/my_event.dart';
import '../events/state/events_providers.dart';
import '../phase/data/phase_repository.dart';

/// How many groups wait to be sent to a mat and the way to them; nothing when none does, or for
/// whoever may not send them.
class WaitingGroupsLink extends ConsumerWidget {
  const WaitingGroupsLink({super.key, required this.eventId});

  final String eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final can = ref.watch(myPermissionsProvider(eventId));
    final waiting = ref.watch(phaseProvider(eventId)).value?.waitingGroups ?? 0;
    if (waiting == 0 ||
        !(can.contains(EventPermission.groups) ||
            can.contains(EventPermission.control))) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: AppSpacing.s),
      child: TextButton(
        onPressed: () => context.push('/events/$eventId/waiting-groups'),
        child: Text(AppLocalizations.of(context).waitingGroupsCount(waiting)),
      ),
    );
  }
}
