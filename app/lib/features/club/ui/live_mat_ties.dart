import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../group_standings/data/group_result.dart';
import '../../group_standings/data/group_standings.dart';
import '../../group_standings/state/group_standings_providers.dart';
import '../../group_standings/ui/tie_alert.dart';

/// On a mat's card in «Directo», each finished group whose tie waits: the club settles it there too.
class LiveMatTies extends ConsumerWidget {
  const LiveMatTies({super.key, required this.eventId, required this.mat});

  final String eventId;
  final int mat;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final groups = [
      for (final g
          in ref.watch(groupResultsProvider(eventId)).value ??
              const <GroupResult>[])
        if (g.matNumber == mat &&
            (g.pendingTie == PendingTie.decide ||
                g.pendingTie == PendingTie.match))
          g,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final g in groups)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.m),
            child: TieAlert(
              group: (eventId: eventId, groupId: g.groupId),
              number: g.groupNumber,
              category: g.categoryName,
              pending: g.pendingTie!,
              tied: [
                for (final r in g.tied)
                  tiedPlace(
                    l10n,
                    r.competitorId,
                    r.name,
                    r.teamNumber,
                    r.position,
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
