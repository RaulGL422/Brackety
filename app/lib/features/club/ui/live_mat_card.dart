import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/mat_overview.dart';
import '../../events/data/my_event.dart';
import '../../events/state/events_providers.dart';
import 'day_timeline.dart';
import 'live_mat_ties.dart';
import 'mat_card.dart';

part 'live_mat_head.dart';

/// One mat in «Directo»: its state on top, then «Ahora» (the match on it, or why there is none),
/// «Después» (the next match with its group) and «Todo el tapiz» (its matches and end), each value
/// said once. A tap opens its board.
class LiveMatCard extends ConsumerWidget {
  const LiveMatCard({
    super.key,
    required this.eventId,
    required this.mat,
    this.withForecast = false,
  });

  final String eventId;
  final MatOverview mat;

  /// On a phone the card carries how far each group goes, instead of a separate forecast.
  final bool withForecast;

  void _openBoard(BuildContext context) =>
      context.push('/club/mats/${mat.id}?number=${mat.number}');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final next = mat.next;
    final ties = ref.watch(
      liveTiesProvider((eventId: eventId, mat: mat.number)),
    );
    return Card(
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: () => _openBoard(context),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Head(mat: mat, tie: ties.isNotEmpty),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.l),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.l,
                children: [
                  for (final g in ties)
                    LiveTieAlert(eventId: eventId, group: g),
                  _Section(
                    label: l10n.liveNow,
                    child: _Now(
                      eventId: eventId,
                      mat: mat,
                      onReview: () => _openBoard(context),
                    ),
                  ),
                  if (next != null)
                    _Section(label: l10n.liveSectionNext, child: _Next(next)),
                  if (mat.total > 0)
                    _Section(
                      label: l10n.liveSectionMat,
                      child: _Whole(mat: mat, byGroup: withForecast),
                    ),
                ],
              ),
            ),
            if (mat.matManager case final name?) ...[
              const Divider(height: 1),
              _matManager(context, name),
            ],
            if (ref
                .watch(myPermissionsProvider(eventId))
                .contains(EventPermission.control))
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.l),
                child: MatAvailability(eventId: eventId, mat: mat),
              ),
          ],
        ),
      ),
    );
  }
}

Widget _matManager(BuildContext context, String name) {
  final theme = Theme.of(context);
  return Padding(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.l,
      vertical: AppSpacing.m,
    ),
    child: Text(
      AppLocalizations.of(context).liveMatManagerIs(name),
      style: theme.textTheme.bodyMedium?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    ),
  );
}

/// A part of the card under its small title, so each value says what it is about.
class _Section extends StatelessWidget {
  const _Section({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.xs,
      children: [
        Semantics(
          header: true,
          child: Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        child,
      ],
    );
  }
}

/// The match under way with its group, test, score and start; without one, why and what to do.
class _Now extends ConsumerWidget {
  const _Now({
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
    final time = DateFormat.Hm(Localizations.localeOf(context).toLanguageTag());
    if (mat.matchesInReview > 0) return _Review(mat: mat, onReview: onReview);
    if (mat.current case final current?) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Lines(
            bold: matchGroupName(l10n, current),
            muted: matchTestName(l10n, current),
          ),
          const SizedBox(height: AppSpacing.s),
          _Score(match: current),
          if (current.startedAt case final started?) ...[
            const SizedBox(height: AppSpacing.xs),
            _Lines(muted: l10n.liveStartedAtTime(time.format(started))),
          ],
        ],
      );
    }
    if (mat.matManager == null) {
      final club =
          ref.watch(myEventProvider(eventId)).value?.clubChanges ?? false;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.m,
        children: [
          _Note(l10n.liveNoMatManagerHint),
          if (club)
            _Filled(
              label: l10n.liveAssignMatManager,
              onPressed: () => context.replace('/events/$eventId/club/control'),
            ),
        ],
      );
    }
    if (mat.total == 0) return _Note(l10n.liveNoGroupsHint);
    if (mat.played == mat.total) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Note(l10n.liveDoneNote(mat.total)),
          if (mat.recent.isNotEmpty)
            _Lines(
              muted: l10n.liveLastAt(time.format(mat.recent.first.finishedAt)),
            ),
        ],
      );
    }
    return _Note(l10n.liveIdleNote);
  }
}

String matchGroupName(AppLocalizations l10n, MatMatch m) => m.category == null
    ? l10n.liveGroupNumber(m.group)
    : l10n.liveGroupValue(m.group, m.category!);

String? matchTestName(AppLocalizations l10n, MatMatch m) => m.test == null
    ? null
    : l10n.liveTestValue(m.test!, m.testNumber ?? 1, m.tests ?? 1);

/// A result held for the club: what happened, which match, and the button to decide.
class _Review extends StatelessWidget {
  const _Review({required this.mat, required this.onReview});

  final MatOverview mat;
  final VoidCallback onReview;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = BracketyColors.of(context);
    final ink = colors.onWarningContainer;
    final match = mat.current;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.warningContainer,
        borderRadius: BorderRadius.circular(AppRadius.m),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.s,
          children: [
            Text(
              l10n.liveInReviewHint,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: ink,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (match != null)
              Text(
                '${l10n.liveVs(match.red, match.blue)}, ${matchGroupName(l10n, match)}',
                style: theme.textTheme.bodySmall?.copyWith(color: ink),
              ),
            _Filled(label: l10n.liveReview, onPressed: onReview),
          ],
        ),
      ),
    );
  }
}

/// The next match: its group (a mat can alternate two) and who fights.
class _Next extends StatelessWidget {
  const _Next(this.match);

  final MatMatch match;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    Widget side(CompetitorColor color, String name, String corner) => Semantics(
      label: '$corner: $name',
      excludeSemantics: true,
      child: Row(
        spacing: AppSpacing.s,
        children: [
          _Swatch(color: color, height: 18),
          Expanded(
            child: Text(
              name,
              style: theme.textTheme.bodyMedium,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.xs,
      children: [
        _Lines(
          bold: matchGroupName(l10n, match),
          muted: matchTestName(l10n, match),
        ),
        side(CompetitorColor.red, match.red, l10n.cornerRed),
        side(CompetitorColor.blue, match.blue, l10n.cornerBlue),
      ],
    );
  }
}

/// The whole mat: matches played of all, its end while it has work, and on a phone each group.
class _Whole extends StatelessWidget {
  const _Whole({required this.mat, required this.byGroup});

  final MatOverview mat;
  final bool byGroup;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final time = DateFormat.Hm(Localizations.localeOf(context).toLanguageTag());
    final busy = mat.matchInProgress || mat.pendingMatches > 0;
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.end,
          spacing: AppSpacing.s,
          children: [
            Text(
              l10n.liveMatchesOf(mat.played, mat.total),
              style: theme.textTheme.titleLarge?.copyWith(
                fontFamily: theme.textTheme.headlineSmall?.fontFamily,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (busy)
              Text(
                l10n.liveMatEnds(time.format(mat.estimatedEnd)),
                style: muted,
              ),
          ],
        ),
        ExcludeSemantics(
          child: LinearProgressIndicator(
            value: mat.played / mat.total,
            minHeight: 8,
            borderRadius: BorderRadius.circular(AppRadius.s),
          ),
        ),
        if (byGroup)
          for (final s in mat.timeline)
            MergeSemantics(
              child: Row(
                children: [
                  Expanded(child: Text(stretchName(l10n, s))),
                  Text(l10n.liveOf(s.played, s.matches)),
                ],
              ),
            ),
      ],
    );
  }
}

/// A bold line over a muted one; either can be missing.
class _Lines extends StatelessWidget {
  const _Lines({this.bold, this.muted});

  final String? bold;
  final String? muted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (bold case final text?)
          Text(
            text,
            style: theme.textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        if (muted case final text?)
          Text(
            text,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
      ],
    );
  }
}
