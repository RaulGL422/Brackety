import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../control/control_ui.dart';
import '../../events/data/mat_overview.dart';
import '../../events/data/my_event.dart';
import '../../events/state/club_providers.dart';
import '../../events/state/events_providers.dart';
import '../../grouping/state/grouping_providers.dart';
import '../../offline/state/offline_sync.dart';
import 'day_timeline.dart';
import 'live_mat_card.dart';
import 'pending_card.dart';

/// «Directo» (TN-2, option B): how far the day is, what waits for the club, the day of every mat on
/// one time axis and a card per mat. Wide windows lay the mats out in columns.
class LiveTab extends ConsumerWidget {
  const LiveTab({super.key, required this.eventId});

  final String eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final provider = matsOverviewProvider(eventId);
    return AsyncView(
      value: ref.watch(provider),
      onRetry: () => ref.invalidate(provider),
      data: (mats) => mats.isEmpty
          ? Center(child: Text(l10n.matsEmpty))
          : _Live(eventId: eventId, mats: mats),
    );
  }
}

class _Live extends ConsumerWidget {
  const _Live({required this.eventId, required this.mats});

  final String eventId;
  final List<MatOverview> mats;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.watch(deviceClockProvider)();
    final inUse = mats.where((m) => !m.isDisabled).toList();
    final pending = _Pending(eventId: eventId, mats: inUse);
    final timeline = DayTimeline(mats: inUse, now: now);
    return LayoutBuilder(
      builder: (context, box) {
        final wide = box.maxWidth >= 900;
        final columns = box.maxWidth >= 1200
            ? 3
            : box.maxWidth >= 700
            ? 2
            : 1;
        return ListView(
          padding: EdgeInsets.all(wide ? AppSpacing.xl : AppSpacing.l),
          children: [
            _DayProgress(mats: mats),
            const SizedBox(height: AppSpacing.l),
            if (wide)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 3, child: timeline),
                  const SizedBox(width: AppSpacing.l),
                  Expanded(flex: 2, child: pending),
                ],
              )
            else ...[
              pending,
              timeline,
            ],
            const SizedBox(height: AppSpacing.l),
            // GR-4: who is in each group, and moving them by dragging.
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: _GroupsButton(eventId: eventId),
            ),
            const SizedBox(height: AppSpacing.l),
            _Grid(
              columns: columns,
              children: [
                for (final mat in mats)
                  mat.isDisabled
                      ? _DisabledMatCard(eventId: eventId, mat: mat)
                      : LiveMatCard(eventId: eventId, mat: mat),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _GroupsButton extends StatelessWidget {
  const _GroupsButton({required this.eventId});

  final String eventId;

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    style: OutlinedButton.styleFrom(
      minimumSize: const Size(0, AppSizes.touchTarget),
    ),
    icon: const Icon(Icons.view_column_outlined),
    label: Text(AppLocalizations.of(context).matGroupsTitle),
    onPressed: () => context.push('/events/$eventId/mat-groups'),
  );
}

class _Grid extends StatelessWidget {
  const _Grid({required this.columns, required this.children});

  final int columns;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final width = (box.maxWidth - AppSpacing.l * (columns - 1)) / columns;
      return Wrap(
        spacing: AppSpacing.l,
        runSpacing: AppSpacing.l,
        children: [
          for (final child in children) SizedBox(width: width, child: child),
        ],
      );
    },
  );
}

/// Played of all, the expected end and the mats in use: the three numbers the club asks for first.
class _DayProgress extends StatelessWidget {
  const _DayProgress({required this.mats});

  final List<MatOverview> mats;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final time = DateFormat.Hm(Localizations.localeOf(context).toLanguageTag());
    final played = mats.fold(0, (sum, m) => sum + m.played);
    final total = mats.fold(0, (sum, m) => sum + m.total);
    final busy = mats.where(
      (m) => !m.isDisabled && (m.matchInProgress || m.pendingMatches > 0),
    );
    final end = busy.isEmpty
        ? null
        : busy
              .map((m) => m.estimatedEnd)
              .reduce((a, b) => a.isAfter(b) ? a : b);
    final enabled = mats.where((m) => !m.isDisabled).length;
    // In use: with a match on or waiting. A mat with a referee and no groups is free, not in use.
    final inUse = busy.length;
    final stats = [
      (l10n.livePlayed, l10n.liveOf(played, total)),
      (l10n.liveEnd, end == null ? '–' : time.format(end)),
      (l10n.liveMatsInUse, l10n.liveOf(inUse, enabled)),
    ];
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.l),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: AppSpacing.xl,
              runSpacing: AppSpacing.s,
              children: [
                for (final (label, value) in stats)
                  _Stat(label: label, value: value),
              ],
            ),
            if (total > 0) ...[
              const SizedBox(height: AppSpacing.m),
              ExcludeSemantics(
                child: LinearProgressIndicator(
                  value: played / total,
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(AppRadius.s),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          Text(value, style: theme.textTheme.headlineMedium),
        ],
      ),
    );
  }
}

/// What only the club can unblock: matches in review, mats without a referee and students
/// without a group. Each with the button that goes there. Nothing waiting: nothing shown.
class _Pending extends ConsumerWidget {
  const _Pending({required this.eventId, required this.mats});

  final String eventId;
  final List<MatOverview> mats;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final me = ref.watch(myEventProvider(eventId)).value;
    final ungrouped = (me?.can(EventPermission.groups) ?? false)
        ? (ref.watch(categoriesProvider(eventId)).value ?? const [])
              .where((c) => !c.isTeam)
              .fold(0, (sum, c) => sum + c.participants - c.grouped)
        : 0;
    final items = [
      for (final mat in mats)
        if (mat.matchesInReview > 0)
          (
            title: l10n.livePendingReview(mat.matchesInReview),
            hint: l10n.livePendingReviewWhere(mat.number),
            action: l10n.liveReview,
            go: () => context.push('/club/mats/${mat.id}?number=${mat.number}'),
          ),
      if (me?.isClub ?? false)
        for (final mat in mats)
          if (mat.referee == null)
            (
              title: l10n.livePendingNoReferee(mat.number),
              hint: l10n.livePendingNoRefereeHint,
              action: l10n.liveAssign,
              go: () => context.replace('/events/$eventId/club/settings/mats'),
            ),
      if (ungrouped > 0)
        (
          title: l10n.livePendingUngrouped(ungrouped),
          hint: l10n.livePendingUngroupedHint,
          action: l10n.liveMakeGroups,
          go: () => context.push('/events/$eventId/categories'),
        ),
    ];
    if (items.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.l),
      child: PendingCard(title: l10n.livePendingTitle, items: items),
    );
  }
}

class _DisabledMatCard extends ConsumerWidget {
  const _DisabledMatCard({required this.eventId, required this.mat});

  final String eventId;
  final MatOverview mat;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final time = DateFormat.Hm(Localizations.localeOf(context).toLanguageTag());
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: EdgeInsets.zero,
      color: scheme.surfaceContainerHighest,
      child: Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.s),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ListTile(
              textColor: scheme.onSurfaceVariant,
              iconColor: scheme.onSurfaceVariant,
              leading: const Icon(Icons.block),
              title: Text('${l10n.matTitle(mat.number)} · ${l10n.matDisabled}'),
              subtitle: Text(
                [
                  l10n.matDisabledSince(time.format(mat.disabledAt!)),
                  if (mat.disabledReferee case final referee?)
                    l10n.matDisabledReferee(referee),
                ].join('\n'),
              ),
            ),
            if (ref
                .watch(myPermissionsProvider(eventId))
                .contains(EventPermission.control))
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.l),
                child: Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: FilledButton.tonalIcon(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, AppSizes.touchTarget),
                    ),
                    icon: const Icon(Icons.play_arrow),
                    label: Text(l10n.controlEnableMat),
                    onPressed: () =>
                        enableMat(context, ref, eventId: eventId, mat: mat),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
