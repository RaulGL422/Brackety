part of 'mat_board_screen.dart';

/// A match of the mat manager's queue: its place, red over blue with their full names, its group
/// when the mat has more than one, and a tag when something holds it (tapped, it says what); or
/// the score once played. Everything else (where a fighter is, the planned time) is in the tag.
class _QueueRow extends StatelessWidget {
  const _QueueRow({
    required this.board,
    required this.match,
    required this.number,
    this.onControl,
    this.showTest = false,
    this.testLine,
    this.opensTest = false,
  });

  final MatBoard board;
  final BoardMatch match;
  final int? number;
  final VoidCallback? onControl;

  /// The played ones have no heading per test: each says its own.
  final bool showTest;

  /// In a queue of several categories: its category and test, in place of the heading.
  final String? testLine;

  /// The first match of a new test for its group: tagged so it is not taken for a repeat.
  final bool opensTest;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final finished = match.status == MatchStatus.finished;
    final pending = match.status == MatchStatus.pending;
    final locked = pending && !match.available;
    final tag = pending ? _NoticeTag.of(context, match, board.matNumber) : null;
    final menu = pending && onControl != null
        ? _matchMenu(board, match, false, onControl!)
        : null;
    final group = board.groups.length > 1
        ? l10n.bandGroup(match.groupNumber)
        : null;
    // With a tag, the planned time is in it: two tooltips one inside the other cancel out.
    final planned = match.plannedAt == null || finished || tag != null
        ? null
        : l10n.matPlannedAt(_hourOf(context, match.plannedAt!));
    final side = [
      if (group != null) Text(group, style: muted),
      if (opensTest) _newTestTag(context, match),
      ?tag,
    ];
    final names = _Pair(match: match, winner: _winner(match));
    final row = InkWell(
      onTap: locked || finished ? null : () => _open(context, match, false),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSizes.scoreTouchTarget),
        child: Padding(
          padding: EdgeInsetsDirectional.only(
            start: AppSpacing.m,
            end: menu == null ? AppSpacing.m : 0,
            top: AppSpacing.s,
            bottom: AppSpacing.s,
          ),
          child: _RowContent(
            number: number,
            names: names,
            test: testLine ?? (showTest ? match.test : null),
            side: side,
            score: finished ? '${match.redScore} – ${match.blueScore}' : null,
            menu: menu,
          ),
        ),
      ),
    );
    // The planned time is rarely wanted: a long press or the mouse over the row shows it, and a
    // screen reader hears it last.
    if (planned == null) return row;
    return Tooltip(
      message: planned,
      excludeFromSemantics: true,
      child: Semantics(hint: planned, child: row),
    );
  }

  static Side? _winner(BoardMatch m) =>
      m.status != MatchStatus.finished || m.redScore == m.blueScore
      ? null
      : m.redScore > m.blueScore
      ? Side.red
      : Side.blue;
}

/// The parts of a queue row in place: on a phone the names keep the whole width and the group
/// and the tag go underneath; wider, they go to the right.
class _RowContent extends StatelessWidget {
  const _RowContent({
    required this.number,
    required this.names,
    required this.test,
    required this.side,
    required this.score,
    required this.menu,
  });

  final int? number;
  final Widget names;
  final String? test;
  final List<Widget> side;
  final String? score;
  final Widget? menu;

  /// Under this width the group and the tag go under the names.
  static const _sideBySideFrom = 480.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final narrow = constraints.maxWidth < _sideBySideFrom;
        return Row(
          spacing: AppSpacing.m,
          children: [
            if (number != null)
              SizedBox(
                width: 24,
                child: Text(
                  '$number',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  names,
                  if (test != null) Text(test!, style: muted),
                  if (narrow && side.isNotEmpty)
                    Wrap(
                      spacing: AppSpacing.m,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: side,
                    ),
                ],
              ),
            ),
            if (!narrow && side.isNotEmpty)
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: side,
              ),
            if (score != null)
              Text(score!, style: theme.textTheme.headlineSmall),
            ?menu,
          ],
        );
      },
    );
  }
}

/// What holds a match, as a small tag with its icon and word; a tap (or hover) opens the detail:
/// why, where each fighter is and when it was planned. Waiting for the test before needs no tag:
/// the test's heading says it.
class _NoticeTag extends StatelessWidget {
  const _NoticeTag({
    required this.label,
    required this.icon,
    required this.details,
    required this.warning,
  });

  final String label;
  final IconData icon;
  final List<String> details;

  /// Amber when the match cannot start; plain when it only informs.
  final bool warning;

  static _NoticeTag? of(BuildContext context, BoardMatch match, int here) {
    final l10n = AppLocalizations.of(context);
    final waits = !match.available && match.waitReason != WaitReason.laterTest;
    final elsewhere =
        match.waitReason == WaitReason.otherMat ||
        match.waitReason == WaitReason.reserved;
    if (!match.inReview && !waits && !elsewhere) return null;
    String? corner(Fighter f, CornerState? state) =>
        switch (cornerText(context, state, here, withPending: false)) {
          final where? => '${f.label(l10n)}: $where',
          null => null,
        };
    final details = {
      waitText(context, match),
      ?corner(match.red, match.redCorner),
      ?corner(match.blue, match.blueCorner),
      if (match.plannedAt case final at?)
        l10n.matPlannedAt(_hourOf(context, at)),
    }.toList();
    return _NoticeTag(
      label: match.inReview
          ? l10n.matInReviewShort
          : waits
          ? l10n.matWaitingTitle
          : l10n.matNoticeShort,
      icon: match.inReview
          ? Icons.rate_review_outlined
          : waits
          ? Icons.hourglass_bottom
          : Icons.info_outline,
      details: details,
      warning: match.inReview || waits,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = BracketyColors.of(context);
    final (fill, ink) = warning
        ? (colors.warningContainer, colors.onWarningContainer)
        : (theme.colorScheme.surfaceContainerHigh, theme.colorScheme.onSurface);
    return Tooltip(
      message: details.join('\n'),
      triggerMode: TooltipTriggerMode.tap,
      showDuration: const Duration(seconds: 8),
      excludeFromSemantics: true,
      child: Semantics(
        button: true,
        label: [label, ...details].join('. '),
        excludeSemantics: true,
        // The tag is small; the place to tap is not.
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppSizes.touchTarget,
            minWidth: AppSizes.touchTarget,
          ),
          child: Center(
            widthFactor: 1,
            child: StatusTag(icon: icon, label: label, fill: fill, ink: ink),
          ),
        ),
      ),
    );
  }
}

/// Red over blue, each with their corner's mark and full name (a team: its title and its
/// people); the winner of a played match in bold.
class _Pair extends StatelessWidget {
  const _Pair({required this.match, required this.winner});

  final BoardMatch match;
  final Side? winner;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    Widget line(Side side, Fighter f) => Row(
      spacing: AppSpacing.s,
      children: [
        _Mark(
          color: (side == Side.red ? CompetitorColor.red : CompetitorColor.blue)
              .color,
          width: 10,
          height: 10,
        ),
        Flexible(
          child: Text(
            f.label(l10n),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodyLarge?.copyWith(
              fontWeight: winner == side ? FontWeight.w800 : FontWeight.w500,
            ),
          ),
        ),
      ],
    );
    final members = [
      ?match.red.membersLine,
      ?match.blue.membersLine,
    ].join(' – ');
    return Semantics(
      label: [
        '${l10n.cornerRed}: ${match.red.label(l10n)}',
        '${l10n.cornerBlue}: ${match.blue.label(l10n)}',
      ].join('. '),
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 2,
        children: [
          line(Side.red, match.red),
          line(Side.blue, match.blue),
          if (members.isNotEmpty)
            Text(
              members,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
        ],
      ),
    );
  }
}

/// A time of the day as the mat manager's language writes it.
String _hourOf(BuildContext context, DateTime at) =>
    DateFormat.Hm(Localizations.localeOf(context).toLanguageTag())
        .format(at.toLocal());
