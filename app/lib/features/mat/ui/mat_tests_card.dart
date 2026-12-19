part of 'mat_board_screen.dart';

/// On top of the mat manager's board, the test each category plays now, in ink: with one category
/// its tests in a row (done, now, later); with several, a line each (simulacro del 2026-12-18:
/// the mat changed test and nobody saw it).
class _TestsCard extends StatelessWidget {
  const _TestsCard({required this.tests});

  final List<CategoryTests> tests;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = BracketyColors.of(context);
    final text = Theme.of(context).textTheme;
    final muted = text.bodyMedium?.copyWith(
      color: colors.onBand.withValues(alpha: 0.75),
    );
    final single = tests.length == 1;
    return Semantics(
      container: true,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.l),
        decoration: BoxDecoration(
          color: colors.band,
          borderRadius: BorderRadius.circular(AppRadius.l),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.m,
          children: [
            Text(l10n.matTestsNow, style: muted),
            for (final t in tests)
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.xs,
                children: [
                  Text(
                    t.current == null
                        ? l10n.matTestsAllDone
                        : t.names[t.current] ?? '',
                    style: (single ? text.headlineMedium : text.titleLarge)
                        ?.copyWith(color: colors.onBand),
                  ),
                  Text(
                    [
                      if (!single) t.category,
                      if (t.current case final n?)
                        l10n.matTestNumber(n, t.tests),
                    ].join(' · '),
                    style: muted,
                  ),
                  _TestSteps(tests: t, labelled: single),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

/// One bar per test: played, now (bright) and later; with [labelled], each with its name.
class _TestSteps extends StatelessWidget {
  const _TestSteps({required this.tests, required this.labelled});

  final CategoryTests tests;
  final bool labelled;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = BracketyColors.of(context);
    final text = Theme.of(context).textTheme;
    final current = tests.current ?? tests.tests + 1;
    return Row(
      spacing: AppSpacing.xs,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var n = 1; n <= tests.tests; n++)
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.xs,
              children: [
                Container(
                  height: AppSpacing.xs,
                  decoration: BoxDecoration(
                    color: colors.onBand.withValues(
                      alpha: n == current ? 1 : (n < current ? 0.5 : 0.2),
                    ),
                    borderRadius: BorderRadius.circular(AppRadius.s),
                  ),
                ),
                if (tests.names[n] case final name? when labelled)
                  Text(
                    n < current
                        ? l10n.matTestStepDone(name)
                        : n == current
                        ? l10n.matTestStepNow(name)
                        : l10n.matTestStepLater(name),
                    style: text.bodySmall?.copyWith(
                      color: colors.onBand.withValues(
                        alpha: n == current ? 1 : 0.75,
                      ),
                      fontWeight: n == current ? FontWeight.w700 : null,
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

/// «Ha cambiado la prueba», amber, for each category whose test moved on since this device last
/// looked, until «Entendido». The first look only notes where each one is.
class _TestChanged extends ConsumerWidget {
  const _TestChanged({required this.matId, required this.tests});

  final String matId;
  final List<CategoryTests> tests;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final seen = ref.watch(seenMatTestsProvider);
    final notifier = ref.read(seenMatTestsProvider.notifier);
    final now = {for (final t in tests) '$matId/${t.category}': ?t.current};
    // New here, or back to an earlier test after a correction: noted without a notice.
    final quiet = {
      for (final e in now.entries)
        if ((seen[e.key] ?? e.value + 1) > e.value) e.key: e.value,
    };
    if (quiet.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) => notifier.see(quiet));
    }
    final changed = [
      for (final t in tests)
        if (t.current case final n?)
          if (seen['$matId/${t.category}'] case final was? when n > was) t,
    ];
    if (changed.isEmpty) return const SizedBox.shrink();
    return _ChangedBanner(
      changed: changed,
      onSeen: () => notifier.see({
        for (final t in changed) '$matId/${t.category}': t.current!,
      }),
    );
  }
}

class _ChangedBanner extends StatelessWidget {
  const _ChangedBanner({required this.changed, required this.onSeen});

  final List<CategoryTests> changed;
  final VoidCallback onSeen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = BracketyColors.of(context);
    final text = Theme.of(context).textTheme;
    const bold = TextStyle(fontWeight: FontWeight.w700);
    final detail = [
      for (final t in changed)
        l10n.matTestChangedText(t.category, t.names[t.current] ?? ''),
    ].join(' ');
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.m),
        decoration: BoxDecoration(
          color: colors.warningContainer,
          borderRadius: BorderRadius.circular(AppRadius.l),
        ),
        child: Wrap(
          spacing: AppSpacing.m,
          runSpacing: AppSpacing.s,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.s,
              children: [
                Icon(Icons.swap_horiz, color: colors.onWarningContainer),
                Flexible(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(text: '${l10n.matTestChanged} ', style: bold),
                        TextSpan(text: detail),
                      ],
                    ),
                    style: text.bodyLarge?.copyWith(
                      color: colors.onWarningContainer,
                    ),
                  ),
                ),
              ],
            ),
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: colors.onWarningContainer,
                side: BorderSide(color: colors.onWarningContainer),
              ),
              onPressed: onSeen,
              child: Text(l10n.matTestChangedOk),
            ),
          ],
        ),
      ),
    );
  }
}

/// The tests card and, when one moved on, its notice; nothing on a mat without several tests.
class _TestsNow extends StatelessWidget {
  const _TestsNow({required this.matId, required this.board});

  final String matId;
  final MatBoard board;

  static bool shows(MatBoard board) => matTests(board).any((t) => t.tests > 1);

  @override
  Widget build(BuildContext context) {
    final tests = [
      for (final t in matTests(board))
        if (t.tests > 1) t,
    ];
    if (tests.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.m,
      children: [
        _TestsCard(tests: tests),
        _TestChanged(matId: matId, tests: tests),
      ],
    );
  }
}

/// «Prueba nueva para el grupo N», amber, on the queue row that opens a group's new test.
Widget _newTestTag(BuildContext context, BoardMatch match) {
  final colors = BracketyColors.of(context);
  return StatusTag(
    icon: Icons.swap_horiz,
    label: AppLocalizations.of(context).matNewTestTag(match.groupNumber),
    fill: colors.warningContainer,
    ink: colors.onWarningContainer,
  );
}
