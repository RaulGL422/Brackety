import 'package:brackety_core/brackety_core.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/error_codes.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/my_event.dart';
import '../../events/state/events_providers.dart';
import '../data/league_models.dart';
import '../data/league_repository.dart';
import '../state/league_providers.dart';
import 'phase_fields.dart';

/// The phases still to come: how many there will be, what is known of each, and closing the
/// league when it is over.
class LeaguePlanSection extends ConsumerStatefulWidget {
  const LeaguePlanSection({
    super.key,
    required this.eventId,
    required this.league,
  });

  final String eventId;
  final League league;

  @override
  ConsumerState<LeaguePlanSection> createState() => _LeaguePlanSectionState();
}

class _LeaguePlanSectionState extends ConsumerState<LeaguePlanSection> {
  var _saving = false;

  League get league => widget.league;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final played = league.phases.length;
    final count = league.plannedPhases;
    final plan = _plan(l10n);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.l),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: AppSpacing.m),
          numberStepper(
            context,
            label: l10n.leaguePlanCount,
            value: count ?? played,
            min: played < 1 ? 1 : played,
            max: 20,
            hint: count == null ? l10n.leaguePlanOpenHint : null,
            onChanged: _saving ? (_) {} : (n) => _save(n, _fit(l10n, n)),
          ),
          for (final p in plan)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(child: Text('${p.number}')),
              title: Text(p.name),
              subtitle: Text(
                [
                  if (p.date case final date?)
                    DateFormat.yMMMMd(locale).format(date),
                  if (p.discipline case final sport?)
                    sportName(league.sports, sport, locale),
                  ?p.place,
                  if (p.date == null) l10n.leaguePlanToPrepare,
                ].join(' · '),
              ),
              trailing: const Icon(Icons.edit_outlined),
              onTap: _saving ? null : () => _edit(p, plan),
            ),
          const SizedBox(height: AppSpacing.s),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: league.closed
                ? OutlinedButton.icon(
                    icon: const Icon(Icons.lock_open_outlined),
                    label: Text(l10n.leagueReopen),
                    onPressed: _saving ? null : () => _close(false),
                  )
                : OutlinedButton.icon(
                    icon: const Icon(Icons.flag_outlined),
                    label: Text(l10n.leagueClose),
                    onPressed: _saving ? null : () => _close(true),
                  ),
          ),
        ],
      ),
    );
  }

  /// One planned entry for each phase after the last one played, keeping what is known.
  List<PlannedPhase> _fit(AppLocalizations l10n, int count) {
    final byNumber = {for (final p in league.plan) p.number: p};
    return [
      for (var n = league.nextNumber; n <= count; n++)
        byNumber[n] ?? PlannedPhase(number: n, name: l10n.setupPhaseN(n)),
    ];
  }

  /// Every phase still to come, also those the club knows nothing of yet.
  List<PlannedPhase> _plan(AppLocalizations l10n) =>
      switch (league.plannedPhases) {
        final count? => _fit(l10n, count),
        null => league.plan,
      };

  Future<void> _edit(PlannedPhase phase, List<PlannedPhase> plan) async {
    var edited = phase;
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: SizedBox(
          width: 480,
          child: SingleChildScrollView(
            child: PlannedPhaseCard(
              phase: phase,
              sports: league.sports,
              onChanged: (p) => edited = p,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(CoreLocalizations.of(context).cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(CoreLocalizations.of(context).save),
          ),
        ],
      ),
    );
    if (saved != true) return;
    await _save(league.plannedPhases ?? phase.number, [
      for (final p in plan) p.number == phase.number ? edited : p,
    ]);
  }

  Future<void> _save(int count, List<PlannedPhase> plan) => _run(
    () => ref
        .read(leagueRepositoryProvider)
        .save(
          widget.eventId,
          name: league.name,
          podium: league.podium,
          categoryPodiums: league.categoryPodiums,
          globalStandings: league.globalStandings,
          plannedPhases: count,
          plan: plan,
        ),
  );

  Future<void> _close(bool closed) async {
    if (closed) {
      final l10n = AppLocalizations.of(context);
      final sure = await confirmAction(
        context,
        title: l10n.leagueClose,
        body: l10n.leagueCloseConfirm,
        confirmLabel: l10n.leagueClose,
      );
      if (!sure) return;
    }
    await _run(
      () => ref
          .read(leagueRepositoryProvider)
          .close(widget.eventId, closed: closed),
    );
  }

  Future<void> _run(Future<void> Function() call) async {
    final l10n = AppLocalizations.of(context);
    final toasts = Toasts.of(context);
    setState(() => _saving = true);
    try {
      await call();
      ref
        ..invalidate(leagueProvider(widget.eventId))
        ..invalidate(leagueStandingsProvider(widget.eventId))
        ..invalidate(myEventsProvider);
    } on DioException catch (e) {
      toasts.show(errorMessage(l10n, e, l10n.saveError), kind: ToastKind.error);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}
