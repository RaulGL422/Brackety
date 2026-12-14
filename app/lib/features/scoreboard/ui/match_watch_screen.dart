import 'dart:async';

import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/up_button.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/my_event.dart';
import '../../events/state/events_providers.dart';
import '../../match/data/mat_board.dart';
import '../../match/data/match_view.dart';
import '../../match/ui/corner.dart';
import '../../match/ui/fighter_text.dart';
import '../../match/ui/mat_label.dart';
import '../../match/ui/timeline_list.dart';
import '../../offline/state/offline_sync.dart';
import '../state/match_review.dart';
import 'clock_bar.dart';
import 'new_match_band.dart';
import 'review_panel.dart';

/// A match seen by the club or a helper, full screen (Raul, 2026-12-10): both corners big enough to
/// read from the stands, the clock under them and «Lo último» beside them (below on a phone). When
/// another match starts on the mat, a band offers to go to it; it never jumps on its own. In
/// review, what the phone sent and, for whoever resolves reviews, the buttons to apply or discard it.
class MatchWatchScreen extends ConsumerWidget {
  const MatchWatchScreen({super.key, required this.matchId});

  final String matchId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final provider = watchedMatchProvider(matchId);
    final match = ref.watch(provider);
    return Scaffold(
      appBar: AppBar(
        leading: UpButton(
          label: match.value == null
              ? l10n.eventsTitle
              : matLabel(l10n, match.value!.matNumber),
          fallback: match.value?.matId == null
              ? '/'
              : '/club/mats/${match.value!.matId}?number=${match.value!.matNumber}',
        ),
        leadingWidth: UpButton.leadingWidth(context),
        title: Text(switch (match.value) {
          final view? => l10n.scoreboardTitle(
            matLabel(l10n, view.matNumber),
            view.groupNumber,
          ),
          null => l10n.timeline,
        }),
      ),
      persistentFooterButtons: switch (match.value) {
        MatchView(review: _?, eventId: final eventId?)
            when ref
                .watch(myPermissionsProvider(eventId))
                .contains(EventPermission.reviews) =>
          [ReviewButtons(matchId: matchId)],
        _ => null,
      },
      body: AsyncView(
        value: match,
        onRetry: () => ref.invalidate(provider),
        data: (view) => _Watch(view: view),
      ),
    );
  }
}

/// The time left, counted on this device from what the server last said (as the mat manager's
/// clock does) and set right again with every update: running or stopped, or why it ended.
class _WatchClock extends ConsumerStatefulWidget {
  const _WatchClock({required this.view});

  final MatchView view;

  @override
  ConsumerState<_WatchClock> createState() => _WatchClockState();
}

class _WatchClockState extends ConsumerState<_WatchClock> {
  late final _now = ref.read(deviceClockProvider);
  late var _received = _now();
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(
      const Duration(milliseconds: 250),
      (_) => setState(() {}),
    );
  }

  @override
  void didUpdateWidget(_WatchClock old) {
    super.didUpdateWidget(old);
    if (!identical(old.view, widget.view)) _received = _now();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final view = widget.view;
    final left = view.running
        ? view.remaining - _now().difference(_received)
        : view.remaining;
    final over = view.endReason != null || left <= Duration.zero;
    return Column(
      children: [
        Text(
          over ? endLabel(l10n, view.endReason) : clockLabel(left),
          style: text.displayMedium,
        ),
        if (!over)
          Text(
            view.running ? l10n.watchClockRunning : l10n.watchClockStopped,
            style: text.bodyMedium,
          ),
      ],
    );
  }
}

/// From here «Lo último» goes beside the corners.
const _sideBySideFrom = 840.0;

class _Watch extends StatelessWidget {
  const _Watch({required this.view});

  final MatchView view;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final wide = constraints.maxWidth >= _sideBySideFrom;
      final stage = SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            NewMatchBand(view: view),
            _Stage(view: view, wide: wide),
            if (view.review != null) ReviewPanel(view: view),
          ],
        ),
      );
      final latest = _Latest(view: view);
      return wide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: stage),
                const VerticalDivider(width: 1),
                SizedBox(width: 360, child: latest),
              ],
            )
          // Shares the height with the timeline; scrolls when the phone sent many actions or
          // the text is large.
          : Column(
              children: [
                Flexible(child: stage),
                const Divider(height: 1),
                Expanded(child: latest),
              ],
            );
    },
  );
}

/// Where the match stands, then both corners and the clock.
class _Stage extends StatelessWidget {
  const _Stage({required this.view, required this.wide});

  final MatchView view;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final winner = view.finished ? view.winner : null;
    final corners = [
      for (final side in Side.values)
        _CornerPanel(
          side: side,
          corner: view.corner(side),
          winner: winner == side,
          wide: wide,
        ),
    ];
    return Padding(
      padding: EdgeInsets.all(wide ? AppSpacing.xl : AppSpacing.l),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.m,
        children: [
          Text(_headline(l10n, view), style: text.titleMedium),
          if (wide)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.m,
                children: [for (final c in corners) Expanded(child: c)],
              ),
            )
          else
            ...corners,
          if (view.finished && winner == null)
            Text(
              l10n.draw,
              style: text.titleLarge,
              textAlign: TextAlign.center,
            ),
          if (view.status == MatchStatus.inProgress) ...[
            _WatchClock(view: view),
            if (view.pointsLimit > 0)
              Text(
                l10n.noteLimit(view.pointsLimit),
                style: text.bodyLarge,
                textAlign: TextAlign.center,
              ),
          ],
        ],
      ),
    );
  }
}

/// Live, finished or not started, with the test and which match of the group it is.
String _headline(AppLocalizations l10n, MatchView view) {
  final progress = view.progress;
  return [
    switch (view.status) {
      MatchStatus.pending => l10n.matchNotStarted,
      MatchStatus.inProgress => l10n.matchLive,
      MatchStatus.finished => l10n.matchFinished,
    },
    ?view.test,
    if (progress?.test case final test?)
      l10n.matTestNumber(test, progress!.tests ?? test),
    if (progress != null) l10n.bandMatchOf(progress.match, progress.matches),
  ].join(' · ');
}

/// One corner in its colour: who, their club, the score as big as it fits and their warnings.
class _CornerPanel extends StatelessWidget {
  const _CornerPanel({
    required this.side,
    required this.corner,
    required this.winner,
    required this.wide,
  });

  final Side side;
  final Corner corner;
  final bool winner;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final color = cornerColor(side);
    final ink = TextStyle(color: color.onColor);
    return Material(
      color: color.color,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.l),
        // The winner stands out without relying on the colour.
        side: winner
            ? BorderSide(
                color: Theme.of(context).colorScheme.onSurface,
                width: AppSpacing.xs,
              )
            : BorderSide.none,
      ),
      child: Padding(
        padding: EdgeInsets.all(wide ? AppSpacing.xl : AppSpacing.l),
        child: Row(
          spacing: AppSpacing.m,
          children: [
            Expanded(
              child: _Who(
                side: side,
                corner: corner,
                winner: winner,
                wide: wide,
                ink: ink,
              ),
            ),
            if (winner)
              Icon(Icons.emoji_events, color: color.onColor, size: 32),
            Text(
              '${corner.points}',
              style: text.displayLarge
                  ?.merge(ink)
                  .copyWith(
                    fontSize: wide ? 128 : 80,
                    height: 1,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The corner, club and winner on top, the name and the warnings under it.
class _Who extends StatelessWidget {
  const _Who({
    required this.side,
    required this.corner,
    required this.winner,
    required this.wide,
    required this.ink,
  });

  final Side side;
  final Corner corner;
  final bool winner;
  final bool wide;
  final TextStyle ink;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.xs,
      children: [
        Text(
          [
            cornerName(l10n, side),
            ?corner.club,
            if (winner) l10n.winner,
          ].join(' · '),
          style: text.labelLarge?.merge(ink),
        ),
        Text(
          corner.title(l10n),
          style: (wide ? text.headlineMedium : text.titleLarge)?.merge(ink),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        if (corner.warnings > 0)
          Text(
            l10n.recordWarnings(corner.warnings),
            style: text.bodyLarge?.merge(ink),
          ),
      ],
    );
  }
}

/// What happened, the latest first.
class _Latest extends StatelessWidget {
  const _Latest({required this.view});

  final MatchView view;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.l,
          AppSpacing.l,
          AppSpacing.l,
          AppSpacing.s,
        ),
        child: Semantics(
          header: true,
          child: Text(
            AppLocalizations.of(context).watchLatest,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
      ),
      Expanded(child: TimelineList(view: view)),
    ],
  );
}
