import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/my_event.dart';
import '../../events/state/events_providers.dart';
import '../data/league_models.dart';
import 'league_actions.dart';
import 'phase_fields.dart';

/// «Fases» in the league's settings: the phases played (each opens its panel), how many there
/// will be and what is known of each one still to come; the only place to change those.
class LeaguePhasesPage extends ConsumerStatefulWidget {
  const LeaguePhasesPage({
    super.key,
    required this.eventId,
    required this.league,
  });

  final String eventId;
  final League league;

  @override
  ConsumerState<LeaguePhasesPage> createState() => _LeaguePhasesPageState();
}

class _LeaguePhasesPageState extends ConsumerState<LeaguePhasesPage> {
  var _saving = false;

  League get league => widget.league;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final played = league.phases.length;
    final count = league.plannedPhases;
    final plan = _plan(l10n);
    // Only the phases this account runs as club can be opened.
    final clubPhases = {
      for (final p
          in ref.watch(clubPhasesProvider(widget.eventId)).value ??
              const <MyEvent>[])
        p.id,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final phase in league.phases)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: CircleAvatar(child: Text('${phase.number}')),
            title: Text(
              phase.state == PhaseState.finished
                  ? l10n.leaguePlayedPhase(phase.number)
                  : phase.name,
            ),
            subtitle: Text(
              [
                DateFormat.yMMMMd(locale).format(phase.date),
                sportName(league.sports, phase.sport, locale),
                l10n.leaguePhaseEntries(phase.participants),
              ].join(' · '),
            ),
            trailing: clubPhases.contains(phase.eventId)
                ? TextButton(
                    onPressed: () =>
                        context.push('/events/${phase.eventId}/club'),
                    child: Text(l10n.leagueOpenItsPanel),
                  )
                : null,
          ),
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
      ],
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

  Future<void> _save(int count, List<PlannedPhase> plan) async {
    setState(() => _saving = true);
    await changeLeague(
      context,
      ref,
      widget.eventId,
      (r) => r.save(
        widget.eventId,
        name: league.name,
        podium: league.podium,
        categoryPodiums: league.categoryPodiums,
        globalStandings: league.globalStandings,
        plannedPhases: count,
        plan: plan,
      ),
    );
    if (mounted) setState(() => _saving = false);
  }
}
