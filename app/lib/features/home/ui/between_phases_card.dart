import 'package:brackety_core/brackety_core.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/error_codes.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/my_event.dart';
import '../../events/state/events_providers.dart';
import '../../league/data/league_repository.dart';
import '../data/league_overview.dart';

/// A league whose phases so far are over and has more to come (docs/producto/asistente-eventos.md):
/// its phases, played and planned, and the next one to prepare. A league that never said how many
/// phases it has asks «¿Sigue la liga?».
class BetweenPhasesCard extends ConsumerWidget {
  const BetweenPhasesCard({super.key, required this.league});

  final LeagueOverview league;

  Future<void> _close(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final toasts = Toasts.of(context);
    final confirmed = await confirmAction(
      context,
      body: l10n.leagueCloseConfirm,
      confirmLabel: l10n.leagueClose,
    );
    if (!confirmed) return;
    try {
      await ref
          .read(leagueRepositoryProvider)
          .close(league.featured.id, closed: true);
      ref.invalidate(myEventsProvider);
      toasts.show(l10n.leagueClosed, kind: ToastKind.success);
    } on DioException catch (e) {
      toasts.show(errorMessage(l10n, e, l10n.saveError), kind: ToastKind.error);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final last = league.featured;
    final next = last.phaseNumber + 1;
    final asks = league.asksWhetherItGoesOn && !last.blocked;
    void prepare() => context.push('/leagues/${last.id}/prepare');
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.l),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.homeBetweenPhases,
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(league.name, style: theme.textTheme.headlineSmall),
            const SizedBox(height: AppSpacing.m),
            _PhaseStrip(league: league),
            const SizedBox(height: AppSpacing.m),
            if (last.blocked)
              ..._note(context, l10n.eventBlockedTitle, l10n.eventBlockedBand)
            else if (asks)
              ..._note(context, l10n.homeGoesOnQuestion, l10n.homeGoesOnHint),
            Wrap(
              spacing: AppSpacing.s,
              runSpacing: AppSpacing.s,
              children: [
                if (!last.blocked)
                  FilledButton(
                    onPressed: prepare,
                    child: Text(
                      asks
                          ? l10n.homeGoesOnYes(next)
                          : l10n.setupPreparePhase(next),
                    ),
                  ),
                OutlinedButton(
                  onPressed: () => context.push('/leagues/${last.id}'),
                  child: Text(l10n.homeSeeLeague),
                ),
                if (asks)
                  TextButton(
                    onPressed: () => _close(context, ref),
                    child: Text(l10n.homeGoesOnNo),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

List<Widget> _note(BuildContext context, String title, String body) => [
  Text(title, style: Theme.of(context).textTheme.titleMedium),
  Text(body),
  const SizedBox(height: AppSpacing.s),
];

/// Played phases, then those planned, then those with nothing known yet.
class _PhaseStrip extends StatelessWidget {
  const _PhaseStrip({required this.league});

  final LeagueOverview league;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final day = DateFormat.MMMd(locale);
    final last = league.featured;
    final planned = {for (final p in last.phasesAhead) p.number: p};
    final total = last.plannedPhases ?? last.phaseNumber;
    final tiles = <(String, String, bool)>[
      for (final p in league.phases)
        (
          l10n.setupPhaseN(p.phaseNumber),
          l10n.homePhaseOverOn(day.format(p.date)),
          true,
        ),
      for (var n = last.phaseNumber + 1; n <= total; n++)
        switch (planned[n]) {
          PlannedPhase(:final name, :final date?) => (
            name,
            l10n.homePhaseToPrepare(day.format(date)),
            false,
          ),
          PlannedPhase(:final name) => (name, l10n.setupNoDate, false),
          null => (l10n.setupPhaseN(n), l10n.setupNoDate, false),
        },
    ];
    final scheme = Theme.of(context).colorScheme;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        spacing: AppSpacing.s,
        children: [
          for (final (title, note, done) in tiles)
            Container(
              width: 128,
              padding: const EdgeInsets.all(AppSpacing.s),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppRadius.m),
                color: done ? scheme.surfaceContainerHighest : null,
                border: Border.all(color: scheme.outlineVariant),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  Text(note, style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
