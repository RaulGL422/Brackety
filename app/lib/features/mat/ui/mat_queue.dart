part of 'mat_board_screen.dart';

/// The mat manager's «Combates» (Raul, 2026-12-07; it joins «Mi tapiz» and the queue of TN-4): the
/// match to play (or the one in progress) and its notices; then the queue in the order it will be
/// played, under a heading per test; and the played ones folded at the end. On wide windows the
/// match to play stays on the left and the queue scrolls on the right.
class _MatManagerBoard extends ConsumerWidget {
  const _MatManagerBoard({
    required this.matId,
    required this.board,
    required this.onRefresh,
    required this.refresh,
  });

  final String matId;
  final MatBoard board;
  final VoidCallback onRefresh;
  final Future<void> Function() refresh;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final ties = watchMatTies(context, ref, matId, board);
    final toPlay = board.matches
        .where((m) => m.status != MatchStatus.finished)
        .toList();
    final played = _playedOf(board);
    final running = toPlay
        .where((m) => m.status == MatchStatus.inProgress)
        .firstOrNull;
    final recommended = running != null || board.offline
        ? null
        : toPlay.where((m) => m.id == board.recommendedMatchId).firstOrNull;
    final featured = running ?? recommended;
    final queue = toPlay.where((m) => m != featured).toList();
    final now = <Widget>[
      if (_TestsNow.shows(board)) _TestsNow(matId: matId, board: board),
      for (final t in ties) matTieAlert(l10n, board, t),
      if (board.syncingMats.isNotEmpty && !board.offline)
        _SyncingNotice(mats: board.syncingMats, onRecheck: onRefresh),
      if (!board.offline) _RestEndRefresh(board: board, onRefresh: onRefresh),
      if (board.offline) const _OfflineNotice(),
      if (toPlay.isEmpty)
        const _NothingToPlay()
      else if (featured != null)
        _FeaturedMatch(
          board: board,
          match: featured,
          readOnly: false,
          inProgress: featured == running,
          onControl: onRefresh,
        )
      else if (!board.offline)
        _Note(l10n.matNoneAvailable),
      if (running != null)
        UnlessBlocked(eventId: board.eventId, child: _Note(l10n.matOneAtATime)),
      if (board.teamPool) _Note(l10n.matTeamPoolNotice),
    ];
    final later = <Widget>[
      if (queue.isNotEmpty) ...[
        _SectionTitle(title: l10n.matToPlayTitle, count: queue.length),
        _QueueSheet(
          board: board,
          matches: queue,
          after: featured,
          onControl: onRefresh,
          mixed: matTests(board).length > 1,
        ),
      ],
      if (played.isNotEmpty)
        _PlayedSection(board: board, matches: played, expanded: toPlay.isEmpty),
    ];
    return _BoardColumns(now: now, later: later, refresh: refresh);
  }
}

/// On a phone or tablet what to play now and the queue go one after the other; on a desktop
/// side by side, the match to play staying in view while the queue scrolls.
class _BoardColumns extends StatelessWidget {
  const _BoardColumns({
    required this.now,
    required this.later,
    required this.refresh,
  });

  final List<Widget> now;
  final List<Widget> later;
  final Future<void> Function() refresh;

  /// From here the match to play and the queue go side by side.
  static const _twoColumnsFrom = 840.0;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      if (constraints.maxWidth < _twoColumnsFrom) {
        final gutter = _BoardList._gutter(constraints.maxWidth);
        return RefreshIndicator(
          onRefresh: refresh,
          child: ListView(
            padding: EdgeInsets.fromLTRB(
              gutter,
              AppSpacing.l,
              gutter,
              AppSpacing.xxl,
            ),
            children: [
              ..._spaced(now),
              const SizedBox(height: AppSpacing.l),
              ..._spaced(later),
            ],
          ),
        );
      }
      const padding = EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.xl,
        AppSpacing.xl,
        AppSpacing.xxl,
      );
      return Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AdaptiveScaffold.maxContentWidth,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 5,
                child: ListView(
                  padding: padding.copyWith(right: AppSpacing.m),
                  children: _spaced(now),
                ),
              ),
              Expanded(
                flex: 7,
                child: RefreshIndicator(
                  onRefresh: refresh,
                  child: ListView(
                    padding: padding.copyWith(left: AppSpacing.m),
                    children: _spaced(later),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );

  static List<Widget> _spaced(List<Widget> children) => [
    for (final (i, c) in children.indexed) ...[
      if (i > 0) const SizedBox(height: AppSpacing.m),
      c,
    ],
  ];
}

class _Note extends StatelessWidget {
  const _Note(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: Theme.of(context).textTheme.bodyMedium
        ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
  );
}

/// "Por disputar  14": the count only says how long the list is.
class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, required this.count});

  final String title;
  final int count;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Semantics(
      header: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        spacing: AppSpacing.s,
        children: [
          Flexible(child: Text(title, style: text.titleMedium)),
          Text(
            '$count',
            style: text.titleMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// The queue on one sheet, numbered after the match to play, with a heading where a test begins.
/// With [mixed] categories (each at its own test) there is no heading, they would alternate: each
/// row says its category and test, and the first match of a group's new test is tagged. Groups of
/// one category share its test (the server waits for all of them), so headings are enough.
class _QueueSheet extends StatelessWidget {
  const _QueueSheet({
    required this.board,
    required this.matches,
    required this.after,
    required this.onControl,
    this.mixed = false,
  });

  final MatBoard board;
  final List<BoardMatch> matches;
  final BoardMatch? after;
  final VoidCallback onControl;
  final bool mixed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final categoryOf = {for (final g in board.groups) g.id: g.categoryName};
    final opening = mixed ? newTestMatchIds(board) : const <String>{};
    String? testLine(BoardMatch m) {
      if (!mixed) return null;
      final parts = [
        ?categoryOf[m.groupId],
        ?m.test,
        if (m.testNumber != null && m.tests != null)
          l10n.matTestNumber(m.testNumber!, m.tests!),
      ];
      return parts.isEmpty ? null : parts.join(' · ');
    }

    var previous = after?.test;
    String? shown;
    final children = <Widget>[];
    for (final (i, m) in matches.indexed) {
      if (!mixed && m.test != null && m.test != shown) {
        children.add(
          _TestHeader(
            match: m,
            after: previous != null && previous != m.test ? previous : null,
          ),
        );
        shown = m.test;
      } else if (children.isNotEmpty) {
        children.add(const Divider());
      }
      previous = m.test ?? previous;
      children.add(
        _QueueRow(
          board: board,
          match: m,
          number: i + (after == null ? 1 : 2),
          onControl: onControl,
          testLine: testLine(m),
          opensTest: opening.contains(m.id),
        ),
      );
    }
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(children: children),
    );
  }
}

/// Where a test begins in the queue: its name, which of the category's tests it is and, for a
/// later one, that it waits for the one before and when it should start.
class _TestHeader extends StatelessWidget {
  const _TestHeader({required this.match, this.after});

  final BoardMatch match;
  final String? after;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Semantics(
      header: true,
      child: Container(
        width: double.infinity,
        color: theme.colorScheme.surfaceContainerHigh,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.m,
          vertical: AppSpacing.s,
        ),
        child: Row(
          spacing: AppSpacing.m,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(match.test!, style: theme.textTheme.titleSmall),
                  if (after != null)
                    Text(l10n.matAfterTest(after!), style: muted),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (match.testNumber != null && match.tests != null)
                  Text(
                    l10n.matTestNumber(match.testNumber!, match.tests!),
                    style: muted,
                  ),
                if (after != null && match.plannedAt != null)
                  Text(
                    l10n.matAroundTime(_hourOf(context, match.plannedAt!)),
                    style: muted,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// The played ones, the latest first, folded: they are looked at rarely.
class _PlayedSection extends StatelessWidget {
  const _PlayedSection({
    required this.board,
    required this.matches,
    required this.expanded,
  });

  final MatBoard board;
  final List<BoardMatch> matches;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        initiallyExpanded: expanded,
        shape: const Border(),
        collapsedShape: const Border(),
        minTileHeight: AppSizes.touchTarget + AppSpacing.s,
        title: _SectionTitle(title: l10n.matFinished, count: matches.length),
        children: [
          for (final (i, m) in matches.indexed) ...[
            const Divider(),
            _QueueRow(board: board, match: m, number: null, showTest: true),
            if (i == matches.length - 1) const SizedBox(height: AppSpacing.xs),
          ],
        ],
      ),
    );
  }
}

/// All played: say so instead of an empty list.
class _NothingToPlay extends StatelessWidget {
  const _NothingToPlay();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.l),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.s,
          children: [
            Text(l10n.matNothingToPlay, style: text.titleMedium),
            Text(l10n.matNothingToPlayBody),
          ],
        ),
      ),
    );
  }
}

/// The finished matches, the last one first.
List<BoardMatch> _playedOf(MatBoard board) =>
    board.matches.where((m) => m.status == MatchStatus.finished).toList()..sort(
      (a, b) =>
          (b.finishedAt ?? DateTime(0)).compareTo(a.finishedAt ?? DateTime(0)),
    );
