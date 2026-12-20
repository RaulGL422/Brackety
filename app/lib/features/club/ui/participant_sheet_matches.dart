import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/sheet_card.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/participant_record.dart';
import '../../league/state/league_providers.dart';
import '../../match/data/mat_board.dart';
import '../../match/ui/mat_label.dart';
import '../../match/ui/winner_tag.dart';

/// Each of their matches: both sides with their colour and points, who won and how it ended.
class SheetMatches extends StatelessWidget {
  const SheetMatches({super.key, required this.record, required this.name});

  final ParticipantRecord record;
  final String name;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SheetCard(
      title: l10n.sheetMatchesTitle(record.matches.length),
      children: [
        if (record.matches.isEmpty) Text(l10n.recordNoMatches),
        for (final m in record.matches) _MatchTile(match: m, name: name),
      ],
    );
  }
}

class _MatchTile extends StatelessWidget {
  const _MatchTile({required this.match, required this.name});

  final RecordMatch match;
  final String name;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final m = match;
    final started = m.status != MatchStatus.pending;
    final mat = matLabel(l10n, m.matNumber);
    final notes = [
      switch (m.status) {
        MatchStatus.pending => l10n.sheetMatchPending(mat),
        MatchStatus.inProgress => l10n.sheetMatchLive(mat),
        MatchStatus.finished => l10n.recordWhere(mat, m.groupNumber),
      },
      if (m.team != null) l10n.teamName(m.team!),
      if (m.asGhost) l10n.recordAsGhost,
      if (m.disqualified) l10n.recordDisqualified,
      if (m.rivalDisqualified) l10n.recordRivalDisqualified,
    ];
    return Card(
      margin: EdgeInsets.zero,
      child: ListTile(
        onTap: () => context.push('/club/matches/${m.matchId}'),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 2,
          children: [
            // Red over blue, as on the mat.
            for (final (redLine, own) in [(true, m.red), (false, !m.red)])
              ResultLine(
                color: (redLine ? CompetitorColor.red : CompetitorColor.blue)
                    .color,
                name: own ? name : m.rival,
                score: started ? (own ? m.points : m.rivalPoints) : null,
                winner: m.status == MatchStatus.finished && m.won == own,
              ),
          ],
        ),
        subtitle: Text(notes.join(' · ')),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}

/// In a league's phase: their place on the overall standings and how many phases they played.
class SheetLeague extends ConsumerWidget {
  const SheetLeague({super.key, required this.eventId, required this.personId});

  final String eventId;
  final String personId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final row = ref
        .watch(leagueStandingsProvider(eventId))
        .value
        ?.rows
        .where((r) => r.personId == personId)
        .firstOrNull;
    if (row == null) return const SizedBox.shrink();
    final played = row.phasePoints.whereType<Object>().length;
    return SheetCard(
      title: l10n.sheetLeagueTitle,
      children: [
        Text(l10n.sheetLeaguePlace(row.position, row.total)),
        Text(l10n.sheetLeaguePhases(played)),
      ],
    );
  }
}
