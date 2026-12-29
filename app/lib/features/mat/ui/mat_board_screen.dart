import 'dart:async';
import 'dart:math';

import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/keep_screen_on.dart';
import '../../../core/status_tag.dart';
import '../../../core/up_button.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../control/control_ui.dart';
import '../../events/data/my_event.dart';
import '../../events/state/events_providers.dart';
import '../../events/ui/blocked_event.dart';
import '../../group_standings/state/group_remarks.dart';
import '../../match/data/mat_board.dart';
import '../../match/data/match_view.dart';
import '../../match/ui/fighter_text.dart';
import '../../match/ui/winner_tag.dart';
import '../../offline/state/board_providers.dart';
import '../../offline/ui/blocked_pending.dart';
import '../../offline/ui/sync_status_icon.dart';
import '../../rulebook/documents_ui.dart';
import '../../scoreboard/ui/match_corrections.dart';

import '../state/mat_tests.dart';
import 'mat_tie_alerts.dart';

part 'club_mat_board.dart';
part 'mat_queue.dart';
part 'mat_queue_row.dart';
part 'mat_tests_card.dart';

/// A mat's board with its own header: the club watching it (with [readOnly] every match opens
/// its timeline instead of the scoreboard) and a mat manager who opens it without the event's tabs.
/// [matNumber] titles the screen before the board loads (or if it fails).
class MatBoardScreen extends ConsumerWidget {
  const MatBoardScreen({
    super.key,
    required this.matId,
    this.readOnly = false,
    this.matNumber,
  });

  final String matId;
  final bool readOnly;
  final int? matNumber;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = BracketyColors.of(context);
    final text = Theme.of(context).textTheme;
    final board = _watch(ref, matId, readOnly);
    final number = board.value?.matNumber ?? matNumber;
    final eventId = board.value?.eventId;
    final permissions = eventId == null
        ? const <EventPermission>{}
        : ref.watch(myPermissionsProvider(eventId));
    final toPlay = board.value?.matches
        .where((m) => m.status != MatchStatus.finished)
        .length;
    return KeepScreenOn(
      child: BlockedEventFrame(
        eventId: eventId,
        child: Scaffold(
          appBar: AppBar(
            leading: UpButton(label: l10n.eventsTitle, fallback: '/'),
            leadingWidth: UpButton.leadingWidth(context),
            backgroundColor: colors.band,
            foregroundColor: colors.onBand,
            shape: const Border(),
            toolbarHeight: 80,
            // On a narrow phone the number must shrink, never be cut: it is what the mat manager checks.
            title: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                number == null ? '' : l10n.matTitle(number),
                style: text.displaySmall?.copyWith(color: colors.onBand),
              ),
            ),
            actions: [
              if (eventId != null)
                DocumentsButton(eventId: eventId, color: colors.onBand),
              if (!readOnly) const SyncStatusIcon(),
              // GR-4: a mat manager the club lets move groups sees every mat's.
              if (eventId != null &&
                  (permissions.contains(EventPermission.moveGroups) ||
                      permissions.contains(EventPermission.control)))
                IconButton(
                  tooltip: l10n.matGroupsTitle,
                  color: colors.onBand,
                  icon: const Icon(Icons.view_column_outlined),
                  onPressed: () => context.push('/events/$eventId/mat-groups'),
                ),
              if (readOnly && permissions.contains(EventPermission.control))
                if (board.value case final b?
                    when b.eventId != null &&
                        b.mats.any((m) => m.id == matId && !m.disabled))
                  DisableMatButton(
                    eventId: b.eventId!,
                    matId: matId,
                    board: b,
                    color: colors.onBand,
                    onChanged: () => ref.invalidate(matBoardProvider(matId)),
                  ),
              if (readOnly && toPlay != null && toPlay > 0)
                Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.l),
                  child: Text(
                    l10n.matToPlay(toPlay),
                    style: text.bodyMedium?.copyWith(color: colors.onBand),
                  ),
                ),
            ],
          ),
          body: MatBoardBody(matId: matId, readOnly: readOnly),
        ),
      ),
    );
  }
}

/// The mat manager's board comes through the device's queue and cache ([localBoardProvider]).
AsyncValue<MatBoard> _watch(WidgetRef ref, String matId, bool readOnly) =>
    readOnly
    ? ref.watch(matBoardProvider(matId))
    : ref.watch(localBoardProvider(matId));

/// The board without a header: the mat manager's matches (what to play now and the queue) or,
/// with [readOnly], everything the club watches.
class MatBoardBody extends ConsumerWidget {
  const MatBoardBody({super.key, required this.matId, this.readOnly = false});

  final String matId;
  final bool readOnly;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final board = _watch(ref, matId, readOnly);
    final refresh = readOnly
        ? () => ref.refresh(matBoardProvider(matId).future)
        : () => ref.refresh(cachedBoardProvider(matId).future);
    void reload() => readOnly
        ? ref.invalidate(matBoardProvider(matId))
        : ref.invalidate(cachedBoardProvider(matId));
    // The mat manager moves matches on their own mat; watching, only the control panel changes anything.
    final controls =
        !readOnly ||
        switch (board.value?.eventId) {
          final eventId? =>
            ref
                .watch(myPermissionsProvider(eventId))
                .contains(EventPermission.control),
          null => false,
        };
    return AsyncView(
      value: board,
      onRetry: reload,
      data: (board) => board.groups.isEmpty
          ? Center(child: Text(l10n.matEmpty))
          : readOnly
          ? RefreshIndicator(
              onRefresh: refresh,
              child: _BoardList(
                board: board,
                onRefresh: reload,
                onControl: controls ? reload : null,
              ),
            )
          : Column(
              children: [
                BlockedPending(eventId: board.eventId),
                Expanded(
                  child: _MatManagerBoard(
                    matId: matId,
                    board: board,
                    onRefresh: reload,
                    refresh: refresh,
                  ),
                ),
              ],
            ),
    );
  }
}

/// The menu of a pending match: the club's control panel, or the mat manager's move to another
/// mat (it needs network: the server checks the match is theirs). Null without the event.
Widget? _matchMenu(
  MatBoard board,
  BoardMatch match,
  bool readOnly,
  VoidCallback onChanged,
) {
  if (board.eventId == null) return null;
  return readOnly
      ? MatchControlMenu(
          eventId: board.eventId!,
          match: match,
          matNumber: board.matNumber,
          onChanged: onChanged,
        )
      : board.offline
      ? null
      : UnlessBlocked(
          eventId: board.eventId,
          child: MatManagerMoveMenu(
            board: board,
            match: match,
            onChanged: onChanged,
          ),
        );
}

/// The club's menu of an individual group: groups of teams have no mat to change.
Widget? _groupMenu(MatBoard board, BoardGroup group, VoidCallback onChanged) {
  if (group.members.any((m) => m.teamNumber != null)) return null;
  final pending = [
    for (final m in board.matches)
      if (m.groupId == group.id && m.status == MatchStatus.pending) m,
  ];
  return GroupControlMenu(
    eventId: board.eventId!,
    group: group,
    pending: pending,
    matNumber: board.matNumber,
    onChanged: onChanged,
  );
}

/// The event's mats changed a moment ago (one more or less, a mat manager, a mat out of use) and
/// [mats] have not got it yet: say so, so nobody waits without knowing for whom. Nothing is
/// blocked. It asks again every few seconds until they all have it.
class _SyncingNotice extends StatefulWidget {
  const _SyncingNotice({required this.mats, this.onRecheck});

  final List<int> mats;
  final VoidCallback? onRecheck;

  @override
  State<_SyncingNotice> createState() => _SyncingNoticeState();
}

class _SyncingNoticeState extends State<_SyncingNotice> {
  static const _recheck = Duration(seconds: 3);
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(_recheck, (_) => widget.onRecheck?.call());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = BracketyColors.of(context);
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.m),
      child: Card(
        color: colors.warningContainer,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.m),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.m,
            children: [
              Icon(Icons.sync, color: colors.onWarningContainer),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.matSyncingTitle,
                      style: text.titleSmall?.copyWith(
                        color: colors.onWarningContainer,
                      ),
                    ),
                    Text(
                      l10n.matSyncingBody(
                        widget.mats.length,
                        widget.mats.join(', '),
                      ),
                      style: TextStyle(color: colors.onWarningContainer),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// No server message comes when a rest ends: the board asks again when the first one does.
/// The device clock may run ahead of the server's, so a rest still ongoing by the server's
/// clock asks again a few seconds later.
class _RestEndRefresh extends StatefulWidget {
  const _RestEndRefresh({required this.board, required this.onRefresh});

  final MatBoard board;
  final VoidCallback onRefresh;

  @override
  State<_RestEndRefresh> createState() => _RestEndRefreshState();
}

class _RestEndRefreshState extends State<_RestEndRefresh> {
  static const _margin = Duration(seconds: 1);
  static const _retry = Duration(seconds: 5);
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _schedule();
  }

  @override
  void didUpdateWidget(_RestEndRefresh old) {
    super.didUpdateWidget(old);
    if (!identical(old.board, widget.board)) _schedule();
  }

  void _schedule() {
    _timer?.cancel();
    _timer = null;
    final ends = [
      for (final m in widget.board.matches)
        if (m.status == MatchStatus.pending &&
            m.waitReason == WaitReason.resting)
          ?m.readyAt,
    ];
    if (ends.isEmpty) return;
    final left = ends
        .reduce((a, b) => a.isBefore(b) ? a : b)
        .difference(DateTime.now());
    _timer = Timer(left.isNegative ? _retry : left + _margin, widget.onRefresh);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

/// Without network: the board saved here, and no recommendation.
class _OfflineNotice extends StatelessWidget {
  const _OfflineNotice();

  @override
  Widget build(BuildContext context) {
    final colors = BracketyColors.of(context);
    return Card(
      color: colors.warningContainer,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.m),
        child: Text(
          AppLocalizations.of(context).matOfflineBoard,
          style: TextStyle(color: colors.onWarningContainer),
        ),
      ),
    );
  }
}

/// The match to act on: the one in progress (ink band) or the recommended one (thick frame),
/// both fighters large, its test, group and category as labelled columns, and one clear button.
class _FeaturedMatch extends ConsumerWidget {
  const _FeaturedMatch({
    required this.board,
    required this.match,
    required this.readOnly,
    this.inProgress = false,
    this.onControl,
  });

  final MatBoard board;
  final BoardMatch match;
  final bool readOnly;
  final bool inProgress;
  final VoidCallback? onControl;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    // In progress: an ink band. Next: a thick frame. Neither borrows a colour a competitor may wear.
    final (band, onBand) = inProgress
        ? (scheme.inverseSurface, scheme.onInverseSurface)
        : (scheme.surfaceContainerLow, scheme.onSurface);
    final group = board.groups.where((g) => g.id == match.groupId).firstOrNull;
    final looking =
        readOnly ||
        (board.eventId != null &&
            ref.watch(eventBlockedProvider(board.eventId!)));
    final menu = !inProgress && onControl != null
        ? _matchMenu(board, match, readOnly, onControl!)
        : null;
    return Card(
      clipBehavior: Clip.antiAlias,
      shape: inProgress
          ? null
          : RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.m),
              side: BorderSide(color: scheme.onSurface, width: 3),
            ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ColoredBox(
            color: band,
            child: Padding(
              padding: EdgeInsetsDirectional.only(
                start: AppSpacing.l,
                end: menu == null ? AppSpacing.l : 0,
                top: AppSpacing.s,
                bottom: AppSpacing.s,
              ),
              child: Row(
                spacing: AppSpacing.s,
                children: [
                  Icon(
                    inProgress ? Icons.play_arrow : Icons.star_outline,
                    color: onBand,
                    size: 20,
                  ),
                  Expanded(
                    child: Text(
                      inProgress
                          ? (readOnly ? l10n.clubMatLive : l10n.matInProgress)
                          : l10n.matRecommended,
                      style: text.titleSmall?.copyWith(color: onBand),
                    ),
                  ),
                  ?menu,
                ],
              ),
            ),
          ),
          if (!inProgress) const Divider(),
          // No tap on the names: only the button opens it; tapping them opened it by surprise.
          Padding(
            padding: const EdgeInsets.all(AppSpacing.l),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.l,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppSpacing.m,
                  children: [
                    for (final side in Side.values)
                      _CornerLine(
                        side: side,
                        here: board.matNumber,
                        fighter: side == Side.red ? match.red : match.blue,
                        corner: inProgress
                            ? null
                            : side == Side.red
                            ? match.redCorner
                            : match.blueCorner,
                        withPending: readOnly,
                        large: true,
                        score: readOnly && match.status != MatchStatus.pending
                            ? (side == Side.red
                                  ? match.redScore
                                  : match.blueScore)
                            : null,
                        winner:
                            match.status == MatchStatus.finished &&
                            match.winner == side,
                      ),
                  ],
                ),
                _Facts(match: match, group: group),
                if (!inProgress && !looking)
                  Text(
                    l10n.matRecommendedWhy,
                    style: text.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                // Blocked, a match not started has nothing to see.
                if (inProgress || !looking || readOnly)
                  FilledButton(
                    onPressed: () => _open(context, match, readOnly),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(56),
                    ),
                    child: Text(
                      looking
                          ? l10n.clubMatWatchFull
                          : inProgress
                          ? l10n.matBackToScoreboard
                          : l10n.matStartRecommended,
                    ),
                  ),
                // Apart from the main button: it is rarely what the mat manager wants.
                if (inProgress && !looking)
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: TextButton.icon(
                      style: TextButton.styleFrom(
                        foregroundColor: scheme.onSurface,
                        minimumSize: const Size(0, AppSizes.touchTarget),
                      ),
                      icon: const Icon(Icons.block),
                      label: Text(l10n.cancelMatch),
                      onPressed: () => cancelMatch(context, ref, match.id),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The match's test, group and category, each under its label; in review, that instead.
class _Facts extends StatelessWidget {
  const _Facts({required this.match, required this.group});

  final BoardMatch match;
  final BoardGroup? group;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    Widget fact(String label, String value, {String? note}) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
        ),
        Text(value, style: text.titleMedium),
        if (note != null)
          Text(
            note,
            style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.s,
      children: [
        if (match.inReview) Text(l10n.matInReview, style: text.titleSmall),
        Wrap(
          spacing: AppSpacing.xl,
          runSpacing: AppSpacing.m,
          children: [
            if (match.test case final test?)
              fact(
                l10n.liveTest,
                test,
                note: match.testNumber == null || match.tests == null
                    ? null
                    : l10n.matTestNumber(match.testNumber!, match.tests!),
              ),
            if (group != null) ...[
              fact(l10n.liveGroup, '${group!.number}'),
              fact(l10n.categoryLabel, group!.categoryName),
            ],
          ],
        ),
      ],
    );
  }
}

void _open(BuildContext context, BoardMatch match, bool readOnly) => context
    .push(readOnly ? '/club/matches/${match.id}' : '/matches/${match.id}');

/// Matches as rows on one sheet: group, red and blue, and why one waits.
class _MatchList extends StatelessWidget {
  const _MatchList({
    required this.board,
    required this.matches,
    required this.readOnly,
    this.onControl,
  });

  final MatBoard board;
  final List<BoardMatch> matches;
  final bool readOnly;
  final VoidCallback? onControl;

  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    child: Column(
      children: [
        for (final (i, m) in matches.indexed) ...[
          if (i > 0) const Divider(),
          _MatchRow(
            board: board,
            match: m,
            readOnly: readOnly,
            onControl: onControl,
          ),
        ],
      ],
    ),
  );
}

/// One that cannot start keeps readable colours with a lock and its reason, and does not open.
class _MatchRow extends StatelessWidget {
  const _MatchRow({
    required this.board,
    required this.match,
    required this.readOnly,
    this.onControl,
  });

  final MatBoard board;
  final BoardMatch match;
  final bool readOnly;
  final VoidCallback? onControl;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final finished = match.status == MatchStatus.finished;
    final pending = match.status == MatchStatus.pending;
    final waiting = pending && !match.available;
    final locked = waiting && !readOnly;
    return ListTile(
      minTileHeight: AppSizes.scoreTouchTarget,
      horizontalTitleGap: AppSpacing.s,
      leading: _GroupBadge(number: match.groupNumber),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _CornerLine(
            side: Side.red,
            here: board.matNumber,
            fighter: match.red,
            corner: pending ? match.redCorner : null,
            score: finished ? match.redScore : null,
            winner: finished && match.winner == Side.red,
          ),
          _CornerLine(
            side: Side.blue,
            here: board.matNumber,
            fighter: match.blue,
            corner: pending ? match.blueCorner : null,
            score: finished ? match.blueScore : null,
            winner: finished && match.winner == Side.blue,
          ),
        ],
      ),
      subtitle: match.inReview
          ? Text(l10n.matInReview)
          : waiting ||
                match.waitReason == WaitReason.otherMat ||
                match.waitReason == WaitReason.reserved ||
                match.waitReason == WaitReason.laterTest
          ? Text(waitText(context, match))
          : pending && match.plannedAt != null
          ? Text(
              l10n.matPlannedAt(
                DateFormat.Hm(Localizations.localeOf(context).toLanguageTag())
                    .format(match.plannedAt!.toLocal()),
              ),
            )
          : null,
      trailing: _trailing(finished: finished, locked: locked),
      onTap: locked ? null : () => _open(context, match, readOnly),
    );
  }

  // On a phone the names and «Le quedan…» need the width: the menu already says the row
  // does something, so no chevron beside it (the rehearsal of the Trofeo cut them off).
  Widget? _trailing({required bool finished, required bool locked}) {
    if (finished) return null;
    final menu = match.status == MatchStatus.pending && onControl != null
        ? _matchMenu(board, match, readOnly, onControl!)
        : null;
    if (!locked) return menu ?? const Icon(Icons.chevron_right);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [?menu, const Icon(Icons.lock_outline)],
    );
  }
}

/// Why [match] cannot start yet, for its row.
String waitText(BuildContext context, BoardMatch match) {
  final l10n = AppLocalizations.of(context);
  return switch (match.waitReason) {
    WaitReason.review => l10n.matInReview,
    WaitReason.afterIndividual => l10n.matAfterIndividual,
    WaitReason.resting when match.readyAt != null => l10n.matResting(
      DateFormat.Hms(Localizations.localeOf(context).toLanguageTag())
          .format(match.readyAt!.toLocal()),
    ),
    WaitReason.otherMat when match.otherMatNumber != null =>
      l10n.matProposedElsewhere(match.otherMatNumber!),
    WaitReason.reserved when match.otherMatNumber != null =>
      l10n.matReservedElsewhere(match.otherMatNumber!),
    WaitReason.laterTest => l10n.matLaterTest,
    _ when match.pool && match.waitReason == null => l10n.matPoolOffline,
    _ => l10n.matWaiting,
  };
}

/// Where a pending fighter is now, in one short line; null when they are free with nothing else.
/// Matches left only on [here], the mat on screen, do not name it again: two lines less per
/// fighter on a phone.
/// [withPending]: also how many matches they have left (the club; the mat manager does not need it).
String? cornerText(
  BuildContext context,
  CornerState? state,
  int here, {
  bool withPending = true,
}) {
  if (state == null) return null;
  final l10n = AppLocalizations.of(context);
  final locale = Localizations.localeOf(context).toLanguageTag();
  final freeAt = state.freeAt?.toLocal();
  final parts = [
    if (state.fightingOnMat != null)
      // Past the estimate (a long match): only where.
      freeAt == null
          ? l10n.cornerFightingNow(state.fightingOnMat!)
          : l10n.cornerFighting(
              state.fightingOnMat!,
              DateFormat.Hm(locale).format(freeAt),
            )
    else if (freeAt != null)
      l10n.cornerResting(DateFormat.Hms(locale).format(freeAt)),
    if (withPending && state.pendingMats.isNotEmpty)
      state.pendingMats.every((m) => m == here)
          ? l10n.cornerPendingHere(state.pendingMats.length)
          : l10n.cornerPending(
              state.pendingMats.length,
              state.pendingMats.toSet().join(', '),
            ),
  ];
  return parts.isEmpty ? null : parts.join(' · ');
}

/// The corner's colour mark (with its name for screen readers) and the fighter: a team by its
/// title with its people below, to call them, and for a pending match where they are now.
/// [large]: the featured match, with the corner named in words too.
class _CornerLine extends StatelessWidget {
  const _CornerLine({
    required this.side,
    required this.here,
    required this.fighter,
    this.corner,
    this.withPending = true,
    this.large = false,
    this.score,
    this.winner = false,
  });

  final Side side;

  /// The mat on screen.
  final int here;
  final Fighter fighter;
  final CornerState? corner;
  final bool withPending;
  final bool large;

  /// A started match: this side's points, beside the name so nobody reads them as the rival's.
  final int? score;

  /// A finished match this side won: «Gana» and the name in bold.
  final bool winner;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final corner = side == Side.red ? l10n.cornerRed : l10n.cornerBlue;
    final color = side == Side.red ? CompetitorColor.red : CompetitorColor.blue;
    final members = fighter.membersLine;
    final where = cornerText(
      context,
      this.corner,
      here,
      withPending: withPending,
    );
    final details = [
      if (members != null)
        Text(
          members,
          style: (large ? text.bodyLarge : text.bodySmall)?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
      if (where != null)
        Text(
          where,
          style: (large ? text.bodyMedium : text.bodySmall)?.copyWith(
            color: scheme.onSurface,
            fontWeight: FontWeight.w600,
          ),
        ),
    ];
    return Semantics(
      label: [
        '$corner: ${fighter.label(l10n)}',
        if (score != null) '$score',
        if (winner) l10n.winnerBadge,
        ?members,
        ?where,
      ].join('. '),
      excludeSemantics: true,
      child: large
          ? IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.m,
                children: [
                  _Mark(color: color.color, width: AppSpacing.s),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          corner,
                          style: text.bodySmall?.copyWith(
                            color: Theme.of(context)
                                .colorScheme
                                .onSurfaceVariant,
                          ),
                        ),
                        Wrap(
                          spacing: AppSpacing.s,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              fighter.label(l10n),
                              style: text.titleLarge?.copyWith(
                                fontWeight: winner ? FontWeight.w800 : null,
                              ),
                            ),
                            if (winner) const WinnerTag(),
                          ],
                        ),
                        ...details,
                      ],
                    ),
                  ),
                  if (score != null)
                    Center(
                      child: Text(
                        '$score',
                        style: text.displaySmall?.copyWith(
                          fontWeight: winner ? FontWeight.w800 : null,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                ],
              ),
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.s,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: _Mark(
                    color: color.color,
                    width: AppSpacing.m,
                    height: 12,
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: AppSpacing.s,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            fighter.label(l10n),
                            style: winner
                                ? const TextStyle(fontWeight: FontWeight.w800)
                                : fighter.teamNumber == null
                                ? null
                                : const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          if (winner) const WinnerTag(),
                        ],
                      ),
                      ...details,
                    ],
                  ),
                ),
                if (score != null)
                  Text(
                    '$score',
                    style: text.titleLarge?.copyWith(
                      fontWeight: winner ? FontWeight.w800 : null,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
              ],
            ),
    );
  }
}

class _Mark extends StatelessWidget {
  const _Mark({required this.color, required this.width, this.height});

  final Color color;
  final double width;
  final double? height;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: height,
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(2),
    ),
  );
}

class _GroupCard extends ConsumerWidget {
  const _GroupCard({required this.group, this.eventId, this.control});

  final BoardGroup group;

  /// Null offline: the standings come from the server.
  final String? eventId;

  /// The club's menu for the group, or null.
  final Widget? control;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _GroupBadge(number: group.number),
                const SizedBox(width: AppSpacing.s),
                Flexible(
                  child: Text(
                    l10n.matGroupHeader(group.number, group.categoryName),
                    style: text.titleSmall,
                  ),
                ),
                ?control,
              ],
            ),
            if (group.createdBy != null)
              Text(
                l10n.groupCreatedBy(group.createdBy!),
                style: text.bodySmall,
              ),
            const SizedBox(height: AppSpacing.s),
            // The medal table sees only who gets each medal (Raul, 2026-12-18).
            if (eventId case final eventId?
                when !ref.watch(seesOnlyPodiumsProvider(eventId)))
              TextButton.icon(
                icon: const Icon(Icons.leaderboard_outlined),
                label: Text(l10n.groupStandingsAction),
                onPressed: () => context.push(
                  '/events/$eventId/groups/${group.id}/standings',
                ),
              ),
            for (final m in group.members) ...[
              Text(m.label(l10n)),
              if (m.membersLine != null)
                Padding(
                  padding: const EdgeInsets.only(
                    left: AppSpacing.m,
                    bottom: AppSpacing.xs,
                  ),
                  child: Text(m.membersLine!, style: text.bodySmall),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

/// The group's colour and number, as a small square tile.
/// The group's number in ink: a colour here could be taken for a competitor's.
class _GroupBadge extends StatelessWidget {
  const _GroupBadge({required this.number});

  final int number;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: 36,
      height: 36,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: scheme.inverseSurface,
        borderRadius: BorderRadius.circular(AppRadius.s),
      ),
      child: Text(
        '$number',
        style: Theme.of(context).textTheme.titleMedium
            ?.copyWith(color: scheme.onInverseSurface),
      ),
    );
  }
}
