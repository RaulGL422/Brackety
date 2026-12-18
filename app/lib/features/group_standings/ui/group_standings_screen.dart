import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/up_button.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/my_event.dart';
import '../../events/state/events_providers.dart';
import '../state/group_standings_providers.dart';
import 'standings_table.dart';
import 'student_remarks_parts.dart';

/// A group's places counting every test (Trofeo de Navidad): wins, then points, then fewer
/// warnings. A tie for first or second, once the group is over, the mat manager orders by hand.
/// Opened from the group's card on the mat board, by the mat manager and by the club. A student
/// tapped opens their warnings and notes.
class GroupStandingsScreen extends ConsumerWidget {
  const GroupStandingsScreen({
    super.key,
    required this.eventId,
    required this.groupId,
  });

  final String eventId;
  final String groupId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final group = (eventId: eventId, groupId: groupId);
    final provider = groupStandingsProvider(group);
    final standings = ref.watch(provider);
    final permissions = ref.watch(myPermissionsProvider(eventId));
    final canEdit =
        permissions.contains(EventPermission.control) ||
        permissions.contains(EventPermission.ownMat);
    return Scaffold(
      appBar: AppBar(
        leading: UpButton(label: l10n.eventsTitle, fallback: '/'),
        leadingWidth: UpButton.leadingWidth(context),
        title: Text(
          standings.value == null
              ? l10n.groupStandingsAction
              : l10n.groupStandingsTitle(standings.value!.groupNumber),
        ),
      ),
      body: AsyncView(
        value: standings,
        onRetry: () => ref.invalidate(provider),
        data: (s) => Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.l),
              children: [
                if (!s.complete)
                  _Note(
                    s.tied.isEmpty
                        ? l10n.standingsProvisional
                        : l10n.standingsTieLater,
                  ),
                Text(l10n.standingsTapHint),
                const SizedBox(height: AppSpacing.s),
                const RemarksLegend(),
                const SizedBox(height: AppSpacing.m),
                StandingsTable(
                  rows: s.rows,
                  onTap: (row) => showStudentRemarks(
                    context,
                    group: group,
                    competitorId: row.competitorId,
                    canEdit: canEdit,
                  ),
                ),
                if (s.pendingTie != null) ...[
                  const SizedBox(height: AppSpacing.l),
                  Card.outlined(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.m),
                      child: PendingTieBlock(group: group, standings: s),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.m),
    child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
  );
}
