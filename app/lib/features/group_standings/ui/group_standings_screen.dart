import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/up_button.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../state/group_standings_providers.dart';
import 'group_sheet.dart';

/// A group's sheet on its own page (`GroupSheet`): from the group's card on the mat board and,
/// on a phone, from «Resultados».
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
    final standings = ref.watch(groupStandingsProvider(group));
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
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: GroupSheet(group: group),
        ),
      ),
    );
  }
}
