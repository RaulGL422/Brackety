import 'package:brackety_core/brackety_core.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error_codes.dart';
import '../../../core/reason_dialog.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../auth/data/api_error.dart';
import '../../events/data/my_event.dart';
import '../../events/state/club_providers.dart';
import '../../events/state/events_providers.dart';
import '../../offline/state/offline_sync.dart';
import '../data/phase_repository.dart';
import 'start_checklist.dart';

/// The phase's state on top of the club panel, the helper's categories and the mat manager's mat (F1-7).
/// The club and whoever it allows start and finish it here; only the club reopens it. Before the
/// start only they see it, from the event's day on, as the list of what the day still needs
/// (docs/producto/montar-evento.md).
class PhaseBar extends ConsumerWidget {
  const PhaseBar({
    super.key,
    required this.eventId,
    this.quietInProgress = false,
  });

  final String eventId;

  /// The event under way goes without saying where only those working in it arrive (the helper's
  /// categories, Raul 2026-12-08): the band shows only for whoever may finish it.
  final bool quietInProgress;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final phase = ref.watch(phaseProvider(eventId)).value;
    if (phase == null) return const SizedBox.shrink();
    final me = ref.watch(myEventProvider(eventId)).value;
    final canChange = me?.can(EventPermission.phase) ?? false;
    final canReopen = me?.roles.contains(EventRole.club) ?? false;
    final texts = PhaseTexts(l10n, competition: me?.isCompetition ?? false);
    if (phase.state == PhaseState.notStarted) {
      if (me == null || !canChange || !_isEventDay(ref, me.date)) {
        return const SizedBox.shrink();
      }
      return _beforeStart(context, ref, phase, texts, canOpen: canReopen);
    }
    final scheme = Theme.of(context).colorScheme;
    final finished = phase.state == PhaseState.finished;
    if (!finished && quietInProgress && !canChange) {
      return const SizedBox.shrink();
    }
    final (icon, text, background) = finished
        ? (Icons.lock_outline, texts.finished, scheme.tertiaryContainer)
        : (
            Icons.play_circle_outline,
            texts.inProgress,
            scheme.surfaceContainerHigh,
          );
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
            if (finished && canReopen)
              TextButton(
                onPressed: () => reopenPhase(context, ref, eventId),
                child: Text(texts.reopen),
              )
            else if (!finished && canChange)
              OutlinedButton(
                onPressed: () => finishPhase(context, ref, eventId, phase),
                child: Text(texts.finish),
              ),
          ],
        ),
      ),
    );
  }

  Widget _beforeStart(
    BuildContext context,
    WidgetRef ref,
    Phase phase,
    PhaseTexts texts, {
    required bool canOpen,
  }) => StartChecklist(
    checks: startChecks(
      AppLocalizations.of(context),
      eventId: eventId,
      privacyContact: phase.privacyContact,
      settings: ref.watch(eventSettingsProvider(eventId)).value,
      participants: ref.watch(participantsProvider(eventId)).value,
    ),
    startLabel: texts.start,
    canOpen: canOpen,
    onStart: () => _runPhase(context, ref, eventId, (r) => r.start(eventId)),
  );

  // The device's day: on the day or after it, if nobody started it.
  static bool _isEventDay(WidgetRef ref, DateTime date) {
    final today = DateUtils.dateOnly(ref.watch(deviceClockProvider)());
    return !DateUtils.dateOnly(date).isAfter(today);
  }
}

/// Asks before finishing: with matches still to play, as a warning.
Future<void> finishPhase(
  BuildContext context,
  WidgetRef ref,
  String eventId,
  Phase phase,
) async {
  final texts = PhaseTexts.of(context, ref, eventId);
  final unsent = phase.waitingGroups;
  final confirmed = await confirmAction(
    context,
    title: texts.finishTitle,
    body: [
      if (unsent > 0)
        AppLocalizations.of(context).phaseFinishWaitingGroups(unsent),
      phase.pendingMatches > 0
          ? texts.finishPending(phase.pendingMatches)
          : texts.finishBody,
    ].join(' '),
    confirmLabel: texts.finish,
    destructive: phase.pendingMatches > 0 || unsent > 0,
  );
  if (!confirmed || !context.mounted) return;
  await _runPhase(context, ref, eventId, (r) => r.finish(eventId));
}

/// Only the club, with a reason that stays in the record.
Future<void> reopenPhase(
  BuildContext context,
  WidgetRef ref,
  String eventId,
) async {
  final texts = PhaseTexts.of(context, ref, eventId);
  final reason = await askReason(
    context,
    title: texts.reopenTitle,
    confirmLabel: texts.reopen,
  );
  if (reason == null || reason.trim().isEmpty || !context.mounted) return;
  await _runPhase(
    context,
    ref,
    eventId,
    (r) => r.reopen(eventId, reason.trim()),
  );
}

Future<void> _runPhase(
  BuildContext context,
  WidgetRef ref,
  String eventId,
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

/// A league's phase or a competition (TN-1): the same states, its own words.
class PhaseTexts {
  factory PhaseTexts.of(BuildContext context, WidgetRef ref, String eventId) =>
      PhaseTexts(
        AppLocalizations.of(context),
        competition:
            ref.read(myEventProvider(eventId)).value?.isCompetition ?? false,
      );

  PhaseTexts(AppLocalizations l10n, {required bool competition})
    : inProgress = competition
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
