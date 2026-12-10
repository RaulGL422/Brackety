import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../group_standings/data/group_result.dart';
import '../../group_standings/data/group_standings.dart';
import '../../group_standings/state/group_standings_providers.dart';
import '../../group_standings/ui/tie_alert.dart';

/// A mat's finished groups whose tie waits for an order or a tiebreak match, for its card in
/// «Directo»: the club sees and settles it there too (Raul, 2026-12-09).
final liveTiesProvider = Provider.autoDispose
    .family<List<GroupResult>, ({String eventId, int mat})>(
      (ref, at) => [
        for (final g
            in ref.watch(groupResultsProvider(at.eventId)).value ??
                const <GroupResult>[])
          if (g.matNumber == at.mat &&
              (g.pendingTie == PendingTie.decide ||
                  g.pendingTie == PendingTie.match))
            g,
      ],
    );

class LiveTieAlert extends StatelessWidget {
  const LiveTieAlert({super.key, required this.eventId, required this.group});

  final String eventId;
  final GroupResult group;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return TieAlert(
      group: (eventId: eventId, groupId: group.groupId),
      number: group.groupNumber,
      category: group.categoryName,
      pending: group.pendingTie!,
      tied: [
        for (final r in group.tied)
          tiedPlace(l10n, r.competitorId, r.name, r.teamNumber, r.position),
      ],
    );
  }
}
