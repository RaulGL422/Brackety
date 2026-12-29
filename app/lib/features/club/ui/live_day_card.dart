import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/mat_overview.dart';
import '../../events/data/my_event.dart';
import '../../events/state/events_providers.dart';
import '../../phase/data/phase_repository.dart';
import '../../phase/ui/phase_bar.dart';

/// How the day goes: its state, the figures and the progress, with «Finalizar» apart.
class LiveDayCard extends ConsumerWidget {
  const LiveDayCard({
    super.key,
    required this.eventId,
    required this.mats,
    required this.ungrouped,
    required this.phase,
  });

  final String eventId;
  final List<MatOverview> mats;
  final int? ungrouped;
  final Phase? phase;

  /// Played, expected end, mats in use and, for who makes groups, those without one.
  List<(String, String)> _stats(AppLocalizations l10n, DateFormat time) {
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
    return [
      (l10n.livePlayed, l10n.liveOf(played, total)),
      (l10n.liveEnd, end == null ? '–' : time.format(end)),
      (l10n.liveMatsInUse, l10n.liveOf(busy.length, enabled)),
      if (ungrouped case final count?) (l10n.liveUngrouped, '$count'),
    ];
  }

  String _status(AppLocalizations l10n, DateFormat time, bool competition) =>
      switch (phase) {
        Phase(state: PhaseState.finished, :final finishedAt?) =>
          l10n.liveFinishedAt(time.format(finishedAt)),
        Phase(state: PhaseState.finished) =>
          competition ? l10n.competitionFinished : l10n.phaseFinished,
        Phase(:final startedAt?) => l10n.liveStartedAt(time.format(startedAt)),
        _ => competition ? l10n.competitionInProgress : l10n.phaseInProgress,
      };

  Widget _heading(BuildContext context, String status, bool finished) {
    final theme = Theme.of(context);
    return Row(
      spacing: AppSpacing.s,
      children: [
        Icon(
          finished ? Icons.lock_outline : Icons.sensors,
          size: 20,
          color: finished
              ? theme.colorScheme.onSurfaceVariant
              : BracketyColors.of(context).action,
        ),
        Expanded(
          child: Text(
            status,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final time = DateFormat.Hm(Localizations.localeOf(context).toLanguageTag());
    final played = mats.fold(0, (sum, m) => sum + m.played);
    final total = mats.fold(0, (sum, m) => sum + m.total);
    final finished = phase?.state == PhaseState.finished;
    final competition =
        ref.watch(myEventProvider(eventId)).value?.isCompetition ?? false;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.l),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _heading(context, _status(l10n, time, competition), finished),
            const SizedBox(height: AppSpacing.m),
            Wrap(
              spacing: AppSpacing.xxl,
              runSpacing: AppSpacing.m,
              children: [
                for (final (label, value) in _stats(l10n, time))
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
            _PhaseAction(eventId: eventId, phase: phase),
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

/// The last matches finished on any mat, the latest first: when, where, who won and how long it ran.

/// «Finalizar» for who may, on its own line; «Reabrir» once finished, only for the club.
class _PhaseAction extends ConsumerWidget {
  const _PhaseAction({required this.eventId, required this.phase});

  final String eventId;
  final Phase? phase;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final me = ref.watch(myEventProvider(eventId)).value;
    final finished = phase?.state == PhaseState.finished;
    final competition = me?.isCompetition ?? false;
    final canFinish =
        !finished &&
        (me?.changes(EventPermission.phase) ?? false) &&
        phase != null;
    final canReopen = finished && (me?.clubChanges ?? false);
    if (!canFinish && !canReopen) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.s),
      child: Align(
        alignment: AlignmentDirectional.centerEnd,
        child: TextButton.icon(
          style: TextButton.styleFrom(
            minimumSize: const Size(0, AppSizes.touchTarget),
          ),
          icon: Icon(canFinish ? Icons.flag_outlined : Icons.lock_open),
          label: Text(switch ((canFinish, competition)) {
            (true, true) => l10n.competitionFinish,
            (true, false) => l10n.phaseFinish,
            (false, true) => l10n.competitionReopen,
            (false, false) => l10n.phaseReopen,
          }),
          onPressed: () => canFinish
              ? finishPhase(context, ref, eventId, phase!)
              : reopenPhase(context, ref, eventId),
        ),
      ),
    );
  }
}
