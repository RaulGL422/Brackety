import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/mat_overview.dart';
import '../../events/state/events_providers.dart';
import 'live_mat_ties.dart';
import 'mat_forecast.dart';

/// One mat in «Directo» (TN-2): its state on top, the match on it now with the score, then its test,
/// group, next match, since when it runs, end, mat manager and progress as labelled values. A tap opens
/// its board.
class LiveMatCard extends ConsumerWidget {
  const LiveMatCard({
    super.key,
    required this.eventId,
    required this.mat,
    this.withForecast = false,
  });

  final String eventId;
  final MatOverview mat;

  /// On a phone the card carries its mat's day too, instead of a separate forecast.
  final bool withForecast;

  void _openBoard(BuildContext context) =>
      context.push('/club/mats/${mat.id}?number=${mat.number}');

  /// Test (only with tests), group, next match, end, mat manager and progress.
  List<(String, String)> _values(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final time = DateFormat.Hm(Localizations.localeOf(context).toLanguageTag());
    final shown = mat.current ?? mat.next;
    final next = mat.next;
    return [
      if (shown?.test case final test?)
        (
          l10n.liveTest,
          l10n.liveTestValue(test, shown!.testNumber ?? 1, shown.tests ?? 1),
        ),
      if (shown != null)
        (
          l10n.liveGroup,
          shown.category == null
              ? l10n.liveGroupNumber(shown.group)
              : l10n.liveGroupValue(shown.group, shown.category!),
        ),
      if (shown != null)
        (
          l10n.liveNext,
          next == null
              ? l10n.liveNothingQueued
              : l10n.liveVs(next.red, next.blue),
        ),
      if (mat.current?.startedAt case final started?)
        (l10n.liveSince, time.format(started)),
      if (mat.matchInProgress || mat.pendingMatches > 0)
        (l10n.liveEnds, time.format(mat.estimatedEnd)),
      (l10n.liveMatManager, mat.matManager ?? l10n.matNoMatManager),
      if (mat.total > 0)
        (l10n.liveProgress, l10n.liveOf(mat.played, mat.total)),
    ];
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: () => _openBoard(context),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Head(mat: mat),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.l),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  LiveMatTies(eventId: eventId, mat: mat.number),
                  if (mat.current case final current?)
                    _Score(match: current)
                  else
                    Text(_note(l10n), style: theme.textTheme.bodyLarge),
                  const SizedBox(height: AppSpacing.m),
                  const Divider(height: 1),
                  const SizedBox(height: AppSpacing.m),
                  _Values(values: _values(context)),
                  if (mat.total > 0) ...[
                    const SizedBox(height: AppSpacing.s),
                    ExcludeSemantics(
                      child: LinearProgressIndicator(
                        value: mat.played / mat.total,
                        minHeight: 6,
                        borderRadius: BorderRadius.circular(AppRadius.s),
                      ),
                    ),
                  ],
                  _Actions(
                    eventId: eventId,
                    mat: mat,
                    onReview: () => _openBoard(context),
                  ),
                  if (withForecast && mat.timeline.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.m),
                    const Divider(height: 1),
                    const SizedBox(height: AppSpacing.m),
                    MatForecast(mat: mat, inCard: true),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _note(AppLocalizations l10n) {
    if (mat.matchesInReview > 0) return l10n.liveInReviewHint;
    if (mat.matManager == null) return l10n.liveNoMatManagerHint;
    if (mat.total == 0) return l10n.liveNoGroupsHint;
    if (mat.next == null) return l10n.liveNothingQueued;
    return l10n.liveVs(mat.next!.red, mat.next!.blue);
  }
}

/// «Revisar» while a match is in review and, for the club, «Asignar encargado» on a mat without one
/// (in «Tapices»). Disabling a mat is there too: «Directo» is only to watch.
class _Actions extends ConsumerWidget {
  const _Actions({
    required this.eventId,
    required this.mat,
    required this.onReview,
  });

  final String eventId;
  final MatOverview mat;
  final VoidCallback onReview;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final assigns =
        mat.matManager == null &&
        (ref.watch(myEventProvider(eventId)).value?.isClub ?? false);
    if (!assigns && mat.matchesInReview == 0) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.m),
      child: Wrap(
        spacing: AppSpacing.s,
        runSpacing: AppSpacing.s,
        alignment: WrapAlignment.end,
        children: [
          if (assigns)
            _Filled(
              label: l10n.liveAssignMatManager,
              onPressed: () => context.replace('/events/$eventId/club/control'),
            ),
          if (mat.matchesInReview > 0)
            _Filled(label: l10n.liveReview, onPressed: onReview),
        ],
      ),
    );
  }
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

enum _State { live, review, noMatManager, done, idle }

class _Head extends StatelessWidget {
  const _Head({required this.mat});

  final MatOverview mat;

  _State get _state {
    if (mat.matchesInReview > 0) return _State.review;
    if (mat.matchInProgress) return _State.live;
    if (mat.matManager == null) return _State.noMatManager;
    if (mat.total > 0 && mat.played == mat.total) return _State.done;
    return _State.idle;
  }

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
      _ => (scheme.surfaceContainerHighest, scheme.onSurface),
    };
    final label = switch (state) {
      _State.live => l10n.liveStateLive,
      _State.review => l10n.liveStateReview,
      _State.noMatManager => l10n.liveStateNoMatManager,
      _State.done => l10n.liveStateDone,
      _State.idle => l10n.liveStateIdle,
    };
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
              Text(
                label,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: foreground,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Red and blue with their marks and points, big enough to read from the table.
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
            children: [
              Container(
                width: 6,
                height: 24,
                decoration: BoxDecoration(
                  color: color.color,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: AppSpacing.s),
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
      children: [
        line(CompetitorColor.red, match.red, match.redScore, l10n.cornerRed),
        const SizedBox(height: AppSpacing.xs),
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

/// Labelled values in two columns, each value under its label (no middle dots).
class _Values extends StatelessWidget {
  const _Values({required this.values});

  final List<(String, String)> values;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return LayoutBuilder(
      builder: (context, box) {
        final width = (box.maxWidth - AppSpacing.l) / 2;
        return Wrap(
          spacing: AppSpacing.l,
          runSpacing: AppSpacing.s,
          children: [
            for (final (label, value) in values)
              SizedBox(
                width: width,
                child: MergeSemantics(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        value,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
