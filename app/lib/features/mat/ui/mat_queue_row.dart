part of 'mat_board_screen.dart';

/// A match of «Combates»: its place in the queue, red – blue, its test and group (and «Listos»
/// after it, so the names keep the width), why it waits; or the score once played.
class _QueueRow extends StatelessWidget {
  const _QueueRow({
    required this.board,
    required this.match,
    required this.number,
    required this.readOnly,
    this.onControl,
  });

  final MatBoard board;
  final BoardMatch match;
  final int? number;
  final bool readOnly;
  final VoidCallback? onControl;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final finished = match.status == MatchStatus.finished;
    final pending = match.status == MatchStatus.pending;
    final locked = pending && !match.available && !readOnly;
    final why = _whyText(context, l10n, pending);
    final menu = pending && onControl != null
        ? _matchMenu(board, match, readOnly, onControl!)
        : null;
    return InkWell(
      onTap: locked || finished ? null : () => _open(context, match, readOnly),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSizes.scoreTouchTarget),
        child: Padding(
          padding: EdgeInsetsDirectional.only(
            start: AppSpacing.m,
            end: menu == null ? AppSpacing.m : 0,
            top: AppSpacing.s,
            bottom: AppSpacing.s,
          ),
          child: Row(
            spacing: AppSpacing.s,
            children: [
              if (number != null)
                SizedBox(
                  width: 22,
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
                  spacing: 3,
                  children: [
                    _Pair(match: match, winner: _winner(match)),
                    _Details(match: match),
                    if (why != null) _Why(text: why, locked: locked),
                  ],
                ),
              ),
              if (finished)
                Text(
                  '${match.redScore} – ${match.blueScore}',
                  style: theme.textTheme.headlineSmall,
                ),
              ?menu,
            ],
          ),
        ),
      ),
    );
  }

  // A later test needs no line of its own: the line where the test changes says it.
  String? _whyText(BuildContext context, AppLocalizations l10n, bool pending) =>
      match.inReview
      ? l10n.matInReview
      : pending &&
            (!match.available ||
                match.waitReason == WaitReason.otherMat ||
                match.waitReason == WaitReason.reserved)
      ? waitText(context, match)
      : null;

  static Side? _winner(BoardMatch m) =>
      m.status != MatchStatus.finished || m.redScore == m.blueScore
      ? null
      : m.redScore > m.blueScore
      ? Side.red
      : Side.blue;
}

/// "Suelo (pañuelo) · 1/3  Grupo 1 · Listos".
class _Details extends StatelessWidget {
  const _Details({required this.match});

  final BoardMatch match;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final test = match.test;
    final ready =
        match.status == MatchStatus.pending &&
        match.available &&
        match.waitReason == null;
    return Text.rich(
      TextSpan(
        children: [
          if (test != null) ...[
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: _TestTag(
                text: match.testNumber == null || match.tests == null
                    ? test
                    : l10n.matTestShort(test, match.testNumber!, match.tests!),
              ),
            ),
            const TextSpan(text: '  '),
          ],
          TextSpan(text: l10n.bandGroup(match.groupNumber)),
          if (ready) ...[
            const TextSpan(text: ' · '),
            TextSpan(
              text: l10n.matReady,
              style: TextStyle(
                color: theme.colorScheme.onSurface,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ],
      ),
      style: theme.textTheme.bodySmall?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}

/// Why it waits, with a padlock when the referee cannot start it.
class _Why extends StatelessWidget {
  const _Why({required this.text, required this.locked});

  final String text;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onSurfaceVariant;
    return Text.rich(
      TextSpan(
        children: [
          if (locked)
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: Padding(
                padding: const EdgeInsetsDirectional.only(end: AppSpacing.xs),
                child: Icon(Icons.lock_outline, size: 14, color: color),
              ),
            ),
          TextSpan(text: text),
        ],
      ),
      style: theme.textTheme.bodySmall?.copyWith(color: color),
    );
  }
}

/// "Daniel M. – Julia P." with their corners' marks, on one line; a team's people under it; the
/// winner of a played match in bold.
class _Pair extends StatelessWidget {
  const _Pair({required this.match, required this.winner});

  final BoardMatch match;
  final Side? winner;

  // "Alba Martín Díaz" → "Alba M."; a team keeps its title.
  static String _short(AppLocalizations l10n, Fighter f) {
    if (f.teamNumber != null) return f.label(l10n);
    final words = f.name.trim().split(RegExp(r'\s+'));
    return words.length < 2 ? f.name : '${words[0]} ${words[1][0]}.';
  }

  InlineSpan _name(AppLocalizations l10n, Side side, Fighter f) => TextSpan(
    children: [
      WidgetSpan(
        alignment: PlaceholderAlignment.middle,
        child: Padding(
          padding: const EdgeInsetsDirectional.only(end: AppSpacing.xs),
          child: _Mark(
            color:
                (side == Side.red ? CompetitorColor.red : CompetitorColor.blue)
                    .color,
            width: 10,
            height: 10,
          ),
        ),
      ),
      TextSpan(
        text: _short(l10n, f),
        style: TextStyle(
          fontWeight: winner == side ? FontWeight.w800 : FontWeight.w600,
        ),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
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
        children: [
          Text.rich(
            TextSpan(
              children: [
                _name(l10n, Side.red, match.red),
                TextSpan(
                  text: ' – ',
                  style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
                ),
                _name(l10n, Side.blue, match.blue),
              ],
            ),
            style: theme.textTheme.bodyLarge?.copyWith(fontSize: 15),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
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

/// "Suelo (pañuelo) · 1/3", tinted so it reads apart from the group.
class _TestTag extends StatelessWidget {
  const _TestTag({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.secondaryContainer,
        borderRadius: BorderRadius.circular(AppRadius.s),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
        child: Text(
          text,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: scheme.onSecondaryContainer,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
