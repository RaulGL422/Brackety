part of 'live_mat_card.dart';

enum _State { live, review, tie, noMatManager, done, idle }

class _Head extends StatelessWidget {
  const _Head({required this.mat, required this.tie});

  final MatOverview mat;

  /// A finished group's tie waits: it goes before the match under way.
  final bool tie;

  _State get _state {
    if (mat.matchesInReview > 0) return _State.review;
    if (tie) return _State.tie;
    if (mat.matchInProgress) return _State.live;
    if (mat.matManager == null) return _State.noMatManager;
    if (mat.total > 0 && mat.played == mat.total) return _State.done;
    return _State.idle;
  }

  String _label(AppLocalizations l10n, _State state) => switch (state) {
    _State.live => l10n.liveStateLive,
    _State.review => l10n.liveStateReview,
    _State.tie => l10n.resultsStateTie,
    _State.noMatManager => l10n.liveStateNoMatManager,
    _State.done => l10n.liveStateDone,
    _State.idle => l10n.liveStateIdle,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = BracketyColors.of(context);
    final state = _state;
    final (background, foreground) = switch (state) {
      _State.live => (scheme.onSurface, scheme.surface),
      _State.review => (colors.warningContainer, colors.onWarningContainer),
      _State.tie => (colors.warning, colors.warningContainer),
      _ => (scheme.surfaceContainerHighest, scheme.onSurface),
    };
    final label = _label(l10n, state);
    return Semantics(
      button: true,
      label: l10n.liveOpenBoard(mat.number),
      child: ColoredBox(
        color: background,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.l,
            vertical: AppSpacing.s,
          ),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.s,
            children: [
              Text(
                l10n.matTitle(mat.number),
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: foreground,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                spacing: AppSpacing.s,
                children: [
                  _StateMark(state: state, color: foreground),
                  Flexible(
                    child: Text(
                      label,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: foreground,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The state also as a shape, not only as a colour: full dot under way, diamond in review, warning
/// sign for a tie, ring else.
class _StateMark extends StatelessWidget {
  const _StateMark({required this.state, required this.color});

  final _State state;
  final Color color;

  @override
  Widget build(BuildContext context) => switch (state) {
    _State.tie => Icon(Icons.warning_amber, size: 18, color: color),
    _State.review => Transform.rotate(
      angle: 0.785398,
      child: SizedBox.square(dimension: 9, child: ColoredBox(color: color)),
    ),
    _ => Container(
      width: 10,
      height: 10,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: state == _State.live ? color : null,
        border: Border.all(color: color, width: 2),
      ),
    ),
  };
}

/// Red and blue with their names and points, big enough to read from the table.
class _Score extends StatelessWidget {
  const _Score({required this.match});

  final MatMatch match;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    Widget line(CompetitorColor color, String name, int score, String corner) =>
        Semantics(
          label: '$corner: $name, $score',
          excludeSemantics: true,
          child: Row(
            spacing: AppSpacing.s,
            children: [
              _Swatch(color: color, height: 24),
              Expanded(
                child: Text(
                  name,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text('$score', style: theme.textTheme.headlineSmall),
            ],
          ),
        );
    return Column(
      spacing: AppSpacing.xs,
      children: [
        line(CompetitorColor.red, match.red, match.redScore, l10n.cornerRed),
        line(
          CompetitorColor.blue,
          match.blue,
          match.blueScore,
          l10n.cornerBlue,
        ),
      ],
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({required this.color, required this.height});

  final CompetitorColor color;
  final double height;

  @override
  Widget build(BuildContext context) => Container(
    width: 6,
    height: height,
    decoration: BoxDecoration(
      color: color.color,
      borderRadius: BorderRadius.circular(2),
    ),
  );
}

class _Note extends StatelessWidget {
  const _Note(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: Theme.of(context).textTheme.bodyLarge
        ?.copyWith(fontWeight: FontWeight.w700),
  );
}

class _Filled extends StatelessWidget {
  const _Filled({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => FilledButton(
    style: FilledButton.styleFrom(
      minimumSize: const Size(0, AppSizes.touchTarget),
    ),
    onPressed: onPressed,
    child: Text(label),
  );
}
