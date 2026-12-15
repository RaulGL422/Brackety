part of 'mat_board_screen.dart';

/// What the club watches on a mat (Raul, 2026-12-10): the match in progress live, or «Esperando
/// combate»; never one put forward, the club starts none. Then how far the mat is, what is still
/// to play and what is played, both folded, and the groups on it.
class _BoardList extends StatelessWidget {
  const _BoardList({
    required this.board,
    required this.onRefresh,
    this.onControl,
  });

  final MatBoard board;

  /// Loads the board again.
  final VoidCallback onRefresh;

  /// With the control panel, pending matches and groups get its menu.
  final VoidCallback? onControl;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    List<BoardMatch> of(MatchStatus status) =>
        board.matches.where((m) => m.status == status).toList();
    final running = of(MatchStatus.inProgress);
    final toPlay = of(MatchStatus.pending);
    final played = of(MatchStatus.finished)
      ..sort(
        (a, b) => (b.finishedAt ?? DateTime(0)).compareTo(
          a.finishedAt ?? DateTime(0),
        ),
      );
    final lastAt = played.firstOrNull?.finishedAt;
    final endsAt = toPlay
        .map((m) => m.plannedAt)
        .nonNulls
        .fold<DateTime?>(
          null,
          (latest, at) => latest == null || at.isAfter(latest) ? at : latest,
        );
    return LayoutBuilder(
      builder: (context, constraints) => ListView(
        padding: EdgeInsets.fromLTRB(
          _gutter(constraints.maxWidth),
          AppSpacing.l,
          _gutter(constraints.maxWidth),
          AppSpacing.xxl,
        ),
        children: [
          for (final m in running)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.l),
              child: _FeaturedMatch(
                board: board,
                match: m,
                readOnly: true,
                inProgress: true,
              ),
            ),
          if (running.isEmpty)
            // A mat on the team pool keeps taking matches: never finished.
            toPlay.isEmpty && played.isNotEmpty && !board.teamPool
                ? _MatState(
                    title: l10n.clubMatDone(board.matNumber),
                    body: lastAt == null
                        ? null
                        : l10n.clubMatDoneBody(_hourOf(context, lastAt)),
                  )
                : _MatState(
                    title: l10n.clubMatWaiting,
                    body: l10n.clubMatWaitingBody,
                    note: lastAt == null
                        ? null
                        : l10n.clubMatLastFinished(_hourOf(context, lastAt)),
                  ),
          if (board.syncingMats.isNotEmpty)
            _SyncingNotice(mats: board.syncingMats, onRecheck: onRefresh),
          _RestEndRefresh(board: board, onRefresh: onRefresh),
          if (board.teamPool)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.m),
              child: Text(l10n.matTeamPoolNotice, style: text.bodySmall),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.l),
            child: Text(
              [
                l10n.matGroupsProgress(played.length, board.matches.length),
                if (endsAt != null)
                  l10n.matAroundTime(_hourOf(context, endsAt)),
              ].join('. '),
              style: text.titleSmall,
            ),
          ),
          if (toPlay.isNotEmpty)
            _Folded(
              title: l10n.matToPlayTitle,
              count: toPlay.length,
              child: _MatchList(
                board: board,
                matches: toPlay,
                readOnly: true,
                onControl: onControl,
              ),
            ),
          if (played.isNotEmpty)
            _Folded(
              title: l10n.matFinished,
              count: played.length,
              child: _MatchList(board: board, matches: played, readOnly: true),
            ),
          Padding(
            padding: const EdgeInsets.only(
              top: AppSpacing.xl,
              bottom: AppSpacing.s,
            ),
            child: Text(l10n.matGroups, style: text.titleMedium),
          ),
          Wrap(
            spacing: AppSpacing.s,
            runSpacing: AppSpacing.s,
            children: [
              for (final g in board.groups)
                _GroupCard(
                  group: g,
                  eventId: board.eventId,
                  control: onControl == null || board.eventId == null
                      ? null
                      : _groupMenu(board, g, onControl!),
                ),
            ],
          ),
        ],
      ),
    );
  }

  /// On wide windows the board keeps a reading width instead of stretching.
  static double _gutter(double width) =>
      max(AppSpacing.l, (width - AppSizes.readingMaxWidth) / 2);
}

/// No match on the mat: waiting for the next one, or all played.
class _MatState extends StatelessWidget {
  const _MatState({required this.title, this.body, this.note});

  final String title;
  final String? body;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.m),
        side: BorderSide(color: scheme.outline, width: 2),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.l,
          vertical: AppSpacing.xl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.s,
          children: [
            Semantics(
              header: true,
              liveRegion: true,
              child: Text(title, style: text.headlineSmall),
            ),
            if (body != null) Text(body!, style: text.bodyLarge),
            if (note != null)
              Text(
                note!,
                style: text.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// A list the club looks at rarely, folded under its title and count.
class _Folded extends StatelessWidget {
  const _Folded({
    required this.title,
    required this.count,
    required this.child,
  });

  final String title;
  final int count;
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.m),
    child: Card(
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        shape: const Border(),
        collapsedShape: const Border(),
        minTileHeight: AppSizes.touchTarget + AppSpacing.s,
        title: _SectionTitle(title: title, count: count),
        childrenPadding: const EdgeInsets.all(AppSpacing.s),
        children: [child],
      ),
    ),
  );
}
