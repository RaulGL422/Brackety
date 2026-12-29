import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/my_event.dart';
import '../../events/state/events_providers.dart';
import '../data/league_models.dart';
import '../state/league_providers.dart';

/// The league's name over its row of phases, those still to prepare included.
class LeagueBand extends StatelessWidget {
  const LeagueBand({super.key, required this.eventId, required this.league});

  final String eventId;
  final League league;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 600;
    final tiles = [
      for (var n = 1; n <= league.phaseCount; n++)
        _PhaseTile(eventId: eventId, league: league, number: n),
    ];
    return Container(
      decoration: BoxDecoration(
        color: BracketyColors.of(context).band,
        borderRadius: BorderRadius.circular(AppRadius.l),
      ),
      padding: EdgeInsets.all(wide ? AppSpacing.xl : AppSpacing.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: wide ? AppSpacing.l : AppSpacing.m,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.end,
            spacing: AppSpacing.l,
            runSpacing: AppSpacing.s,
            children: [
              _Heading(eventId: eventId, league: league, wide: wide),
              if (league.closed) const _ClosedChip(),
            ],
          ),
          if (wide && tiles.length <= 4)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.m,
                children: [for (final t in tiles) Expanded(child: t)],
              ),
            )
          else
            // As tall as the longest tile: a state may wrap with a large font.
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppSpacing.s,
                  children: [
                    for (final t in tiles) SizedBox(width: 160, child: t),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Its sport, its name and how far it has gone.
class _Heading extends ConsumerWidget {
  const _Heading({
    required this.eventId,
    required this.league,
    required this.wide,
  });

  final String eventId;
  final League league;
  final bool wide;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = BracketyColors.of(context);
    final text = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final people = ref.watch(leagueStandingsProvider(eventId)).value?.rows;
    final played = league.phases
        .where((p) => p.state == PhaseState.finished)
        .length;
    final sport = league.phases.lastOrNull?.sport;
    final sub = text.bodyMedium?.copyWith(
      color: colors.onBand.withValues(alpha: .78),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (sport != null)
          Text(
            l10n.leagueKindSport(sportName(league.sports, sport, locale)),
            style: sub,
          ),
        Semantics(
          header: true,
          child: Text(
            league.name,
            style: (wide ? text.displayMedium : text.headlineLarge)?.copyWith(
              color: colors.onBand,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        Text(
          l10n.leagueMeta(
            league.phaseCount,
            played,
            league.categoryNames.length,
            people?.length ?? 0,
          ),
          style: sub,
        ),
      ],
    );
  }
}

class _ClosedChip extends StatelessWidget {
  const _ClosedChip();

  @override
  Widget build(BuildContext context) {
    final colors = BracketyColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.m,
        vertical: AppSpacing.s,
      ),
      decoration: BoxDecoration(
        color: colors.onBand,
        borderRadius: BorderRadius.circular(AppRadius.m),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.s,
        children: [
          Icon(Icons.lock_outline, size: 18, color: colors.band),
          Text(
            AppLocalizations.of(context).leagueClosedChip,
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(color: colors.band, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

enum _TileKind { done, now, planned }

/// One phase: played (filled), the one of the moment (thick frame) or still to come (thin).
class _PhaseTile extends ConsumerWidget {
  const _PhaseTile({
    required this.eventId,
    required this.league,
    required this.number,
  });

  final String eventId;
  final League league;
  final int number;

  LeaguePhase? get _phase =>
      league.phases.where((p) => p.number == number).firstOrNull;

  _TileKind get _kind {
    final last = league.phases.lastOrNull;
    return switch (_phase?.state) {
      PhaseState.finished => _TileKind.done,
      PhaseState.inProgress || PhaseState.notStarted => _TileKind.now,
      // The next one to prepare is the phase of the moment once the last one is over.
      null
          when !league.closed &&
              number == league.nextNumber &&
              (last == null || last.state == PhaseState.finished) =>
        _TileKind.now,
      null => _TileKind.planned,
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final phase = _phase;
    final date =
        phase?.date ??
        league.plan.where((p) => p.number == number).firstOrNull?.date;
    final state = switch (phase?.state) {
      PhaseState.finished => l10n.leaguePhaseTileDone(phase!.participants),
      PhaseState.inProgress => l10n.leaguePhaseTileLive(phase!.participants),
      PhaseState.notStarted => l10n.leaguePhaseTileNext(phase!.participants),
      null => l10n.leaguePhaseTilePlanned,
    };
    final when = date == null
        ? l10n.leaguePhaseNoDate
        : DateFormat.yMMMd(locale).format(date);
    final runs = {
      for (final p
          in ref.watch(clubPhasesProvider(eventId)).value ?? const <MyEvent>[])
        p.id,
    }.contains(phase?.eventId);
    // A phase opens its panel (only those this account runs); one to come, its settings.
    final VoidCallback? open = phase == null
        ? ref.watch(eventBlockedProvider(eventId))
              ? null
              : () => context.push('/leagues/$eventId/settings/phases')
        : runs
        ? () => context.push('/events/${phase.eventId}/club')
        : null;
    return Semantics(
      button: open != null,
      label: '${l10n.setupPhaseN(number)}, $when, $state',
      excludeSemantics: true,
      child: _TileBody(
        number: number,
        kind: _kind,
        when: when,
        state: state,
        onTap: open,
      ),
    );
  }
}

class _TileBody extends StatelessWidget {
  const _TileBody({
    required this.number,
    required this.kind,
    required this.when,
    required this.state,
    required this.onTap,
  });

  final int number;
  final _TileKind kind;
  final String when;
  final String state;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = BracketyColors.of(context);
    final text = Theme.of(context).textTheme;
    final ink = colors.onBand;
    final filled = kind != _TileKind.planned;
    return Material(
      color: filled
          ? Color.alphaBlend(ink.withValues(alpha: .1), colors.band)
          : Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.l),
        side: switch (kind) {
          _TileKind.now => BorderSide(color: ink, width: 3),
          _TileKind.done => BorderSide(color: ink.withValues(alpha: .25)),
          _TileKind.planned => BorderSide(color: ink.withValues(alpha: .45)),
        },
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.m),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.xs,
            children: [
              _number(context, filled),
              Text(when, style: text.bodyMedium?.copyWith(color: ink)),
              Text(
                state,
                style: text.bodySmall?.copyWith(
                  color: filled ? ink : ink.withValues(alpha: .78),
                  fontWeight: kind == _TileKind.now ? FontWeight.w700 : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _number(BuildContext context, bool filled) {
    final colors = BracketyColors.of(context);
    final text = Theme.of(context).textTheme;
    final ink = colors.onBand;
    return Row(
      spacing: AppSpacing.s,
      children: [
        Container(
          width: 30,
          height: 30,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: filled ? ink : null,
            border: filled ? null : Border.all(color: ink),
            borderRadius: BorderRadius.circular(AppRadius.s),
          ),
          child: Text(
            '$number',
            style: text.titleMedium?.copyWith(
              color: filled ? colors.band : ink,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        Flexible(
          child: Text(
            AppLocalizations.of(context).setupPhaseN(number),
            overflow: TextOverflow.ellipsis,
            style: text.titleSmall?.copyWith(
              color: ink,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}
