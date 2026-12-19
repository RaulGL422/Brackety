import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/medal.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/participant_record.dart';
import '../../group_standings/data/group_standings.dart';
import '../../group_standings/state/group_standings_providers.dart';
import '../../match/data/mat_board.dart';
import '../../match/ui/mat_label.dart';

/// Where they are now: playing, in the queue, waiting for a group or done (docs/producto/ajustes-rediseno.md).
class SheetNow extends StatelessWidget {
  const SheetNow({
    super.key,
    required this.started,
    required this.record,
    required this.row,
  });

  final bool started;
  final ParticipantRecord? record;

  /// Their row of the group's table, once in one.
  final StandingsRow? row;

  /// What to say, and its tone: null neutral, true going on, false done.
  (String, String, bool?) _state(AppLocalizations l10n) {
    final matches = record?.matches ?? const <RecordMatch>[];
    final live = matches
        .where((m) => m.status == MatchStatus.inProgress)
        .firstOrNull;
    final next = matches
        .where((m) => m.status == MatchStatus.pending)
        .firstOrNull;
    return switch (record) {
      _ when !started => (
        l10n.sheetNowNotStarted,
        l10n.sheetNowNotStartedHint,
        null,
      ),
      ParticipantRecord(groupId: null) => (
        l10n.sheetNowWaitingGroup,
        l10n.sheetNowWaitingGroupHint,
        null,
      ),
      _ when live != null => (
        l10n.sheetNowLive,
        l10n.sheetNowLiveHint(live.rival, matLabel(l10n, live.matNumber)),
        true,
      ),
      _ when next != null => (
        l10n.sheetNowQueued,
        l10n.sheetNowQueuedHint(next.rival, matLabel(l10n, next.matNumber)),
        null,
      ),
      _ => (
        row == null
            ? l10n.sheetNowFinishedHint
            : l10n.sheetNowFinished(row!.position),
        l10n.sheetNowFinishedHint,
        false,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final colors = BracketyColors.of(context);
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final (title, hint, tone) = _state(AppLocalizations.of(context));
    final (bg, fg) = switch (tone) {
      null => (scheme.surfaceContainerHighest, scheme.onSurface),
      true => (colors.actionContainer, colors.onActionContainer),
      false => (colors.successContainer, colors.onSuccessContainer),
    };
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.m,
        vertical: AppSpacing.s,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.m),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: text.titleMedium?.copyWith(color: fg)),
          Text(hint, style: text.bodyMedium?.copyWith(color: fg)),
        ],
      ),
    );
  }
}

/// A titled card of the sheet.
class SheetCard extends StatelessWidget {
  const SheetCard({super.key, this.title, required this.children});

  final String? title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Card.outlined(
    margin: EdgeInsets.zero,
    // It holds several controls: each is read on its own.
    semanticContainer: false,
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.l),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s,
        children: [
          if (title case final title?)
            Semantics(
              header: true,
              child: Text(title, style: Theme.of(context).textTheme.titleLarge),
            ),
          ...children,
        ],
      ),
    ),
  );
}

/// Their group's table, wins and losses only, their own row marked; opens the group's sheet.
class SheetGroup extends StatelessWidget {
  const SheetGroup({
    super.key,
    required this.eventId,
    required this.groupId,
    required this.participantId,
    required this.standings,
  });

  final String eventId;
  final String groupId;
  final String participantId;
  final GroupStandings standings;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = BracketyColors.of(context);
    final s = standings;
    final mine = s.rows.where((r) => r.competitorId == participantId);
    final place = mine.firstOrNull?.position ?? 0;
    return SheetCard(
      title: s.complete
          ? l10n.sheetGroupTitleDone(s.groupNumber, place, s.rows.length)
          : l10n.sheetGroupTitle(s.groupNumber, place, s.rows.length),
      children: [
        for (final r in s.rows)
          Container(
            constraints: const BoxConstraints(minHeight: 40),
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s),
            decoration: BoxDecoration(
              color: r.competitorId == participantId
                  ? colors.actionContainer
                  : null,
              borderRadius: BorderRadius.circular(AppRadius.s),
            ),
            child: Row(
              spacing: AppSpacing.s,
              children: [
                SizedBox(width: 36, child: Text('${r.position}.º')),
                Expanded(
                  child: Text(
                    r.teamNumber == null
                        ? r.name
                        : l10n.teamName(r.teamNumber!),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Flexible(
                  child: Text(
                    l10n.sheetWinsLosses(r.wins, r.losses),
                    textAlign: TextAlign.end,
                  ),
                ),
              ],
            ),
          ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            icon: const Icon(Icons.table_rows_outlined),
            label: Text(l10n.sheetOpenGroup),
            onPressed: () =>
                context.push('/events/$eventId/groups/$groupId/standings'),
          ),
        ),
      ],
    );
  }
}

/// Every warning, disqualification and note on them, in a match or away from one: why, when and who.
class SheetRemarks extends StatelessWidget {
  const SheetRemarks({super.key, required this.record});

  final ParticipantRecord record;

  List<({String title, String hint, bool warn})> _items(AppLocalizations l10n) {
    final time = DateFormat.Hm();
    String where(int group, DateTime? at, String? by) => [
      l10n.bandGroup(group),
      if (at != null) time.format(at.toLocal()),
      ?by,
    ].join(' · ');
    return [
      for (final m in record.matches)
        for (final i in m.incidents)
          (
            title: [
              i.isWarning ? l10n.incidentWarning : l10n.recordDisqualified,
              if (i.reason.isNotEmpty) i.reason,
            ].join(' · '),
            hint: [
              l10n.recordVs(m.rival),
              l10n.recordWhere(matLabel(l10n, m.matNumber), m.groupNumber),
              ?i.by,
            ].join(' · '),
            warn: true,
          ),
      for (final w in record.offMatch)
        (
          title: l10n.sheetRemarkWarning(w.reason),
          hint: where(w.groupNumber, w.at, w.by),
          warn: true,
        ),
      for (final n in record.notes)
        (
          title: l10n.sheetRemarkNote(n.reason),
          hint: where(n.groupNumber, n.at, n.by),
          warn: false,
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = BracketyColors.of(context);
    final scheme = Theme.of(context).colorScheme;
    final items = _items(l10n);
    return SheetCard(
      title: l10n.sheetRemarksTitle,
      children: [
        if (items.isEmpty) Text(l10n.sheetRemarksNone),
        for (final i in items)
          Container(
            padding: const EdgeInsets.all(AppSpacing.s),
            decoration: BoxDecoration(
              color: i.warn
                  ? colors.warningContainer
                  : scheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(AppRadius.s),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  i.title,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: i.warn ? colors.onWarningContainer : null,
                  ),
                ),
                Text(
                  i.hint,
                  style: TextStyle(
                    color: i.warn ? colors.onWarningContainer : null,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Their medal of the group once it is over, and whether it was handed out.
class SheetPrize extends ConsumerWidget {
  const SheetPrize({
    super.key,
    required this.eventId,
    required this.groupId,
    required this.row,
    required this.groupNumber,
  });

  final String eventId;
  final String groupId;
  final StandingsRow row;
  final int groupNumber;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final podium = ref
        .watch(podiumsProvider(eventId))
        .value
        ?.where((p) => p.groupId == groupId)
        .firstOrNull;
    final at = podium?.deliveredAt;
    final medal = switch (row.place) {
      1 => l10n.medalGold,
      2 => l10n.medalSilver,
      _ => l10n.medalBronze,
    };
    final time = at == null ? null : DateFormat.Hm().format(at);
    return Card.filled(
      margin: EdgeInsets.zero,
      child: ListTile(
        leading: PlaceBadge(place: row.place),
        title: Text(l10n.sheetPrize(medal, groupNumber)),
        subtitle: Text(switch ((time, podium?.deliveredBy)) {
          (null, _) => l10n.sheetPrizeWaiting,
          (final t?, final by?) => l10n.sheetPrizeDelivered(t, by),
          (final t?, null) => l10n.sheetPrizeDeliveredAt(t),
        }),
      ),
    );
  }
}
