part of 'mat_board_screen.dart';

/// «Combates» inside the referee's event (TN-4, option B of Raul's mock, 2026-12-01): the
/// match to play (or the one in progress) on top, then the mat's queue in the order it will be
/// played, each match with its test and a line where the test changes; or the played ones, the
/// latest first.
class _Queue extends StatefulWidget {
  const _Queue({
    required this.board,
    required this.readOnly,
    required this.onRefresh,
    this.onControl,
  });

  final MatBoard board;
  final bool readOnly;
  final VoidCallback onRefresh;
  final VoidCallback? onControl;

  @override
  State<_Queue> createState() => _QueueState();
}

class _QueueState extends State<_Queue> {
  var _played = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final matches = widget.board.matches;
    final toPlay = matches
        .where((m) => m.status != MatchStatus.finished)
        .toList();
    final played =
        matches.where((m) => m.status == MatchStatus.finished).toList()..sort(
          (a, b) => (b.finishedAt ?? DateTime(0)).compareTo(
            a.finishedAt ?? DateTime(0),
          ),
        );
    return LayoutBuilder(
      builder: (context, constraints) => ListView(
        padding: EdgeInsets.fromLTRB(
          _BoardList._gutter(constraints.maxWidth),
          AppSpacing.m,
          _BoardList._gutter(constraints.maxWidth),
          AppSpacing.xxl,
        ),
        children: [
          Wrap(
            spacing: AppSpacing.s,
            children: [
              ChoiceChip(
                label: Text(l10n.matToPlayChip(toPlay.length)),
                selected: !_played,
                onSelected: (_) => setState(() => _played = false),
              ),
              ChoiceChip(
                label: Text(l10n.matPlayedChip(played.length)),
                selected: _played,
                onSelected: (_) => setState(() => _played = true),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.m),
          if (_played) ...[
            if (played.isNotEmpty) _title(l10n.matPlayedTitle),
            _rows(played),
          ] else
            ..._toPlay(toPlay, played.length),
        ],
      ),
    );
  }

  Widget _title(String s) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.l, bottom: AppSpacing.s),
    child: Text(s, style: Theme.of(context).textTheme.titleMedium),
  );

  // The notices, the match to act on, and the rest of the queue under it.
  List<Widget> _toPlay(List<BoardMatch> toPlay, int played) {
    final l10n = AppLocalizations.of(context);
    final board = widget.board;
    final running = toPlay
        .where((m) => m.status == MatchStatus.inProgress)
        .firstOrNull;
    final recommended = running != null || board.offline
        ? null
        : toPlay.where((m) => m.id == board.recommendedMatchId).firstOrNull;
    final featured = running ?? recommended;
    final queue = toPlay.where((m) => m != featured).toList();
    return [
      if (board.syncingMats.isNotEmpty && !board.offline)
        _SyncingNotice(mats: board.syncingMats, onRecheck: widget.onRefresh),
      if (!board.offline)
        _RestEndRefresh(board: board, onRefresh: widget.onRefresh),
      if (board.teamPool)
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.m),
          child: Text(
            l10n.matTeamPoolNotice,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      if (board.offline) const _OfflineNotice(),
      if (toPlay.isEmpty)
        _NothingToPlay(
          played: played,
          onShow: () => setState(() => _played = true),
        )
      else ...[
        if (featured != null)
          _FeaturedMatch(
            board: board,
            match: featured,
            readOnly: widget.readOnly,
            inProgress: featured == running,
            onControl: widget.onControl,
            brief: true,
          )
        else if (!board.offline)
          Text(l10n.matNoneAvailable),
        if (running != null)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.m),
            child: Text(l10n.matOneAtATime),
          ),
        if (queue.isNotEmpty) ...[
          _title(featured == null ? l10n.matWaitingTitle : l10n.matQueueTitle),
          _rows(queue, after: featured),
        ],
      ],
    ];
  }

  // One sheet; a line where the test changes, from the one before (the featured match first).
  Widget _rows(List<BoardMatch> matches, {BoardMatch? after}) {
    final l10n = AppLocalizations.of(context);
    var previous = after?.test;
    final children = <Widget>[];
    for (final (i, m) in matches.indexed) {
      final changes =
          !_played && previous != null && m.test != null && m.test != previous;
      if (changes) {
        children.add(_TestChange(text: l10n.matAfterTest(previous)));
      } else if (children.isNotEmpty) {
        children.add(const Divider());
      }
      previous = m.test ?? previous;
      children.add(
        _QueueRow(
          board: widget.board,
          match: m,
          number: _played ? null : i + (after == null ? 1 : 2),
          readOnly: widget.readOnly,
          onControl: widget.onControl,
        ),
      );
    }
    if (children.isEmpty) return const SizedBox.shrink();
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(children: children),
    );
  }
}

class _TestChange extends StatelessWidget {
  const _TestChange({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    color: Theme.of(context).colorScheme.surfaceContainerHigh,
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.m,
      vertical: AppSpacing.s,
    ),
    child: Text(text, style: Theme.of(context).textTheme.labelLarge),
  );
}

/// All played: say so instead of an empty list, with the way to the played ones.
class _NothingToPlay extends StatelessWidget {
  const _NothingToPlay({required this.played, required this.onShow});

  final int played;
  final VoidCallback onShow;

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
            if (played > 0)
              TextButton(
                onPressed: onShow,
                child: Text(l10n.matSeePlayed(played)),
              ),
          ],
        ),
      ),
    );
  }
}
