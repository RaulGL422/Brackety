import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../data/league_models.dart';
import 'league_actions.dart';
import 'phase_fields.dart';

/// «Puntos por asistir» (docs/producto/premios.md, A): the league's, the same in every phase, and
/// the phases that count otherwise. Saving recalculates the standings.
class LeagueAttendancePage extends ConsumerStatefulWidget {
  const LeagueAttendancePage({
    super.key,
    required this.eventId,
    required this.league,
  });

  final String eventId;
  final League league;

  @override
  ConsumerState<LeagueAttendancePage> createState() =>
      _LeagueAttendancePageState();
}

class _LeagueAttendancePageState extends ConsumerState<LeagueAttendancePage> {
  late var _points = widget.league.attendancePoints;

  /// Phase number → its own points; the others count the league's.
  late final _own = {
    for (final p in widget.league.phases)
      if (p.attendancePoints != widget.league.attendancePoints)
        p.number: p.attendancePoints,
  };
  var _saving = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final phases = widget.league.phases;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        numberStepper(
          context,
          label: l10n.leagueAttendanceAll,
          value: _points,
          max: 100,
          hint: l10n.leagueAttendanceRange,
          onChanged: (v) => setState(() => _points = v),
        ),
        if (phases.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.l),
          Text(l10n.leagueAttendanceOwnTitle, style: text.titleSmall),
          Text(l10n.leagueAttendanceOwnHint(_points), style: text.bodySmall),
          for (final phase in phases) ...[
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.setupPhaseN(phase.number)),
              subtitle: Text(switch (_own[phase.number]) {
                final own? => l10n.leagueAttendanceOwn(own),
                null => l10n.leagueAttendanceAsLeague,
              }),
              value: _own.containsKey(phase.number),
              onChanged: (on) => setState(
                () => on
                    ? _own[phase.number] = _points
                    : _own.remove(phase.number),
              ),
            ),
            if (_own[phase.number] case final own?)
              Padding(
                padding: const EdgeInsets.only(left: AppSpacing.l),
                child: numberStepper(
                  context,
                  label: l10n.setupPhaseN(phase.number),
                  value: own,
                  max: 100,
                  onChanged: (v) => setState(() => _own[phase.number] = v),
                ),
              ),
          ],
        ],
        LeagueSaveButton(saving: _saving, onPressed: _save),
      ],
    );
  }

  Future<void> _save() async {
    final league = widget.league;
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
        attendancePoints: _points,
        phaseAttendance: _own,
      ),
    );
    if (mounted) setState(() => _saving = false);
  }
}
