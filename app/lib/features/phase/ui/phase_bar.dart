import 'package:brackety_core/brackety_core.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error_codes.dart';
import '../../../core/reason_dialog.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../auth/data/api_error.dart';
import '../../events/data/my_event.dart';
import '../../events/state/events_providers.dart';
import '../data/phase_repository.dart';

/// The phase's state on top of the club panel, the helper's categories and the referee's mat (F1-7).
/// The club and whoever it allows start and finish it here; only the club reopens it.
class PhaseBar extends ConsumerWidget {
  const PhaseBar({super.key, required this.eventId});

  final String eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final phase = ref.watch(phaseProvider(eventId)).value;
    if (phase == null) return const SizedBox.shrink();
    final me = ref.watch(myEventProvider(eventId)).value;
    final canChange = me?.can(EventPermission.phase) ?? false;
    final canReopen = me?.roles.contains(EventRole.club) ?? false;
    final texts = _Texts(
      l10n,
      competition: ref.watch(isCompetitionProvider(eventId)),
    );
    final scheme = Theme.of(context).colorScheme;
    final (icon, text, background) = switch (phase.state) {
      PhaseState.notStarted => (
        Icons.hourglass_empty,
        canChange ? texts.notStartedClub : texts.notStarted,
        scheme.secondaryContainer,
      ),
      PhaseState.inProgress => (
        Icons.play_circle_outline,
        texts.inProgress,
        scheme.surfaceContainerHigh,
      ),
      PhaseState.finished => (
        Icons.lock_outline,
        texts.finished,
        scheme.tertiaryContainer,
      ),
    };
    return Material(
      color: background,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.m,
          vertical: AppSpacing.xs,
        ),
        child: Row(
          children: [
            Icon(icon, size: 20),
            const SizedBox(width: AppSpacing.s),
            Expanded(child: Text(text)),
            if (phase.state == PhaseState.finished ? canReopen : canChange)
              switch (phase.state) {
                PhaseState.notStarted => FilledButton(
                  onPressed: () => _run(context, ref, (r) => r.start(eventId)),
                  child: Text(texts.start),
                ),
                PhaseState.inProgress => OutlinedButton(
                  onPressed: () => _finish(context, ref, phase, texts),
                  child: Text(texts.finish),
                ),
                PhaseState.finished => TextButton(
                  onPressed: () => _reopen(context, ref, texts),
                  child: Text(texts.reopen),
                ),
              },
          ],
        ),
      ),
    );
  }

  Future<void> _finish(
    BuildContext context,
    WidgetRef ref,
    Phase phase,
    _Texts texts,
  ) async {
    final confirmed = await confirmAction(
      context,
      title: texts.finishTitle,
      body: phase.pendingMatches > 0
          ? texts.finishPending(phase.pendingMatches)
          : texts.finishBody,
      confirmLabel: texts.finish,
      destructive: phase.pendingMatches > 0,
    );
    if (!confirmed || !context.mounted) return;
    await _run(context, ref, (r) => r.finish(eventId));
  }

  Future<void> _reopen(
    BuildContext context,
    WidgetRef ref,
    _Texts texts,
  ) async {
    final reason = await askReason(
      context,
      title: texts.reopenTitle,
      confirmLabel: texts.reopen,
    );
    if (reason == null || reason.trim().isEmpty || !context.mounted) return;
    await _run(context, ref, (r) => r.reopen(eventId, reason.trim()));
  }

  Future<void> _run(
    BuildContext context,
    WidgetRef ref,
    Future<Phase> Function(PhaseRepository) action,
  ) async {
    final l10n = AppLocalizations.of(context);
    final toasts = Toasts.of(context);
    try {
      await action(ref.read(phaseRepositoryProvider));
    } on DioException catch (e) {
      toasts.show(
        phaseErrorMessage(l10n, e) ?? errorMessage(l10n, e, l10n.saveError),
        kind: ToastKind.error,
      );
    }
    ref.invalidate(phaseProvider(eventId));
    // «Mis eventos» sorts by the phase's state: on the way back it shows where it moved.
    ref.invalidate(myEventsProvider);
  }
}

/// A league's phase or a competition (TN-1): the same states, its own words.
class _Texts {
  _Texts(AppLocalizations l10n, {required bool competition})
    : notStarted = competition
          ? l10n.competitionNotStarted
          : l10n.phaseNotStarted,
      notStartedClub = competition
          ? l10n.competitionNotStartedClub
          : l10n.phaseNotStartedClub,
      inProgress = competition
          ? l10n.competitionInProgress
          : l10n.phaseInProgress,
      finished = competition ? l10n.competitionFinished : l10n.phaseFinished,
      start = competition ? l10n.competitionStart : l10n.phaseStart,
      finish = competition ? l10n.competitionFinish : l10n.phaseFinish,
      reopen = competition ? l10n.competitionReopen : l10n.phaseReopen,
      finishTitle = competition
          ? l10n.competitionFinishTitle
          : l10n.phaseFinishTitle,
      finishBody = competition
          ? l10n.competitionFinishBody
          : l10n.phaseFinishBody,
      finishPending = competition
          ? l10n.competitionFinishPending
          : l10n.phaseFinishPending,
      reopenTitle = competition
          ? l10n.competitionReopenTitle
          : l10n.phaseReopenTitle;

  final String notStarted;
  final String notStartedClub;
  final String inProgress;
  final String finished;
  final String start;
  final String finish;
  final String reopen;
  final String finishTitle;
  final String finishBody;
  final String Function(int count) finishPending;
  final String reopenTitle;
}

/// The answer of any change refused by the phase's state, or null when it was something else.
String? phaseErrorMessage(AppLocalizations l10n, DioException error) =>
    switch (ApiError.from(error).code) {
      'PHASE_NOT_STARTED' => l10n.phaseNotStartedError,
      'PHASE_FINISHED' => l10n.phaseFinishedError,
      'MATCH_IN_PROGRESS' => l10n.phaseMatchInProgressError,
      'LEGAL_GATE' => l10n.legalGateError,
      _ => null,
    };
