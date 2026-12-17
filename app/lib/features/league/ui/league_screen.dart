import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/up_button.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/my_event.dart';
import '../../events/state/events_providers.dart';
import '../data/league_models.dart';
import '../state/league_providers.dart';
import 'league_actions.dart';
import 'league_standings_card.dart';

/// The league as the club enters it (docs/producto/premios.md, A): the league and its phases on
/// an ink band, what to do now, and the standings. [eventId]: any phase of it.
class LeagueScreen extends ConsumerWidget {
  const LeagueScreen({super.key, required this.eventId});

  final String eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final provider = leagueProvider(eventId);
    final name = ref.watch(provider).value?.name;
    final wide = MediaQuery.sizeOf(context).width >= 600;
    void settings() => context.push('/leagues/$eventId/settings');
    return Scaffold(
      appBar: AppBar(
        leading: UpButton(label: l10n.eventsTitle, fallback: '/'),
        leadingWidth: UpButton.leadingWidth(context),
        title: Text(name ?? l10n.clubLeague),
        actions: [
          if (wide)
            Padding(
              padding: const EdgeInsets.only(right: AppSpacing.m),
              child: OutlinedButton.icon(
                icon: const Icon(Icons.settings_outlined),
                label: Text(l10n.leagueSettingsTitle),
                onPressed: settings,
              ),
            )
          else
            IconButton(
              tooltip: l10n.leagueSettingsTitle,
              icon: const Icon(Icons.settings_outlined),
              onPressed: settings,
            ),
        ],
      ),
      body: AsyncView(
        value: ref.watch(provider),
        onRetry: () => ref.invalidate(provider),
        data: (league) => ListView(
          padding: EdgeInsets.symmetric(
            horizontal: wide ? AppSpacing.xl : AppSpacing.m,
            vertical: wide ? AppSpacing.l : AppSpacing.m,
          ),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1120),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: wide ? AppSpacing.l : AppSpacing.m,
                  children: [
                    LeagueBand(eventId: eventId, league: league),
                    _NextStep(eventId: eventId, league: league),
                    LeagueStandingsCard(eventId: eventId, league: league),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The league's name over its row of phases, those still to prepare included.
class LeagueBand extends ConsumerWidget {
  const LeagueBand({super.key, required this.eventId, required this.league});

  final String eventId;
  final League league;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = BracketyColors.of(context);
    final text = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final wide = MediaQuery.sizeOf(context).width >= 600;
    final people = ref.watch(leagueStandingsProvider(eventId)).value?.rows;
    final played = league.phases
        .where((p) => p.state == PhaseState.finished)
        .length;
    final sport = league.phases.lastOrNull?.sport;
    final sub = text.bodyMedium?.copyWith(
      color: colors.onBand.withValues(alpha: .78),
    );
    final tiles = [
      for (var n = 1; n <= league.phaseCount; n++)
        _PhaseTile(eventId: eventId, league: league, number: n),
    ];
    return Container(
      decoration: BoxDecoration(
        color: colors.band,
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
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (sport != null)
                    Text(
                      l10n.leagueKindSport(
                        sportName(league.sports, sport, locale),
                      ),
                      style: sub,
                    ),
                  Semantics(
                    header: true,
                    child: Text(
                      league.name,
                      style: (wide ? text.displayMedium : text.headlineLarge)
                          ?.copyWith(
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
              ),
              if (league.closed)
                Container(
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
                        l10n.leagueClosedChip,
                        style: text.labelLarge?.copyWith(
                          color: colors.band,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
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
            SizedBox(
              height: 124,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: tiles.length,
                separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.s),
                itemBuilder: (_, i) => SizedBox(width: 160, child: tiles[i]),
              ),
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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = BracketyColors.of(context);
    final text = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final phase = league.phases.where((p) => p.number == number).firstOrNull;
    final planned = league.plan.where((p) => p.number == number).firstOrNull;
    final date = phase?.date ?? planned?.date;
    final last = league.phases.lastOrNull;
    final kind = switch (phase?.state) {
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
    final state = switch (phase?.state) {
      PhaseState.finished => l10n.leaguePhaseTileDone(phase!.participants),
      PhaseState.inProgress => l10n.leaguePhaseTileLive(phase!.participants),
      PhaseState.notStarted => l10n.leaguePhaseTileNext(phase!.participants),
      null => l10n.leaguePhaseTilePlanned,
    };
    final when = date == null
        ? l10n.leaguePhaseNoDate
        : DateFormat.yMMMd(locale).format(date);
    final clubPhases = {
      for (final p
          in ref.watch(clubPhasesProvider(eventId)).value ?? const <MyEvent>[])
        p.id,
    };
    // A phase opens its panel (only those this account runs); one to come, its settings.
    final VoidCallback? open = phase == null
        ? () => context.push('/leagues/$eventId/settings/phases')
        : clubPhases.contains(phase.eventId)
        ? () => context.push('/events/${phase.eventId}/club')
        : null;
    final filled = kind != _TileKind.planned;
    final tile = Color.alphaBlend(
      colors.onBand.withValues(alpha: .1),
      colors.band,
    );
    final ink = colors.onBand;
    return Semantics(
      button: open != null,
      label: '${l10n.setupPhaseN(number)}, $when, $state',
      excludeSemantics: true,
      child: Material(
        color: filled ? tile : Colors.transparent,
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
          onTap: open,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.m),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.xs,
              children: [
                Row(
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
                        l10n.setupPhaseN(number),
                        overflow: TextOverflow.ellipsis,
                        style: text.titleSmall?.copyWith(
                          color: ink,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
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
      ),
    );
  }
}

/// «Qué toca ahora»: the one thing the club has to do next with the league, and its button.
class _NextStep extends ConsumerWidget {
  const _NextStep({required this.eventId, required this.league});

  final String eventId;
  final League league;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final current = league.phases.lastOrNull;
    if (current == null) return const SizedBox.shrink();
    final prizes = league.over || league.closed
        ? ref.watch(leaguePrizesProvider(eventId)).value
        : null;
    final total = prizes?.length ?? 0;
    final done = prizes?.where((p) => p.delivered).length ?? 0;
    final date = DateFormat.MMMMd(locale).format(current.date);
    void prizesScreen() => context.push('/leagues/$eventId/prizes');
    void openPhase() => context.push('/events/${current.eventId}/club');
    final (String, String, (String, VoidCallback), (String, VoidCallback)?)
    step = switch (current.state) {
      _ when league.closed => (
        l10n.leagueStepClosedTitle,
        [
          l10n.leagueStepClosedBody,
          if (total > 0) l10n.leaguePrizesProgress(done, total),
        ].join(' '),
        (l10n.leagueSeePrizes, prizesScreen),
        (
          l10n.leagueReopen,
          () => closeLeague(context, ref, eventId, closed: false),
        ),
      ),
      PhaseState.inProgress => (
        l10n.leagueStepLiveTitle(current.number),
        l10n.leagueStepLiveBody,
        (l10n.leagueStepOpenPanel(current.number), openPhase),
        null,
      ),
      PhaseState.notStarted => (
        l10n.leagueStepComingTitle(current.number, date),
        l10n.leagueStepComingBody(current.participants),
        (l10n.leagueStepOpenPhase(current.number), openPhase),
        null,
      ),
      PhaseState.finished when league.over => (
        l10n.leagueStepOverTitle(league.phases.length),
        l10n.leagueStepOverBody(done, total),
        (l10n.leagueDeliverPrizes, prizesScreen),
        (
          l10n.leagueClose,
          () => closeLeague(
            context,
            ref,
            eventId,
            closed: true,
            undelivered: total - done,
          ),
        ),
      ),
      PhaseState.finished => (
        l10n.leagueStepBetweenTitle(current.number, date),
        l10n.leagueStepBetweenBody(league.nextNumber),
        (
          l10n.setupPreparePhase(league.nextNumber),
          () => context.push('/leagues/$eventId/prepare'),
        ),
        (l10n.leagueStepOpenPhase(current.number), openPhase),
      ),
    };
    final (title, body, primary, second) = step;
    final colors = BracketyColors.of(context);
    final theme = Theme.of(context);
    final strong = league.over && !league.closed;
    final wide = MediaQuery.sizeOf(context).width >= 600;
    return Semantics(
      container: true,
      child: Container(
        padding: EdgeInsets.all(wide ? AppSpacing.l : AppSpacing.m),
        decoration: BoxDecoration(
          color: strong ? colors.actionContainer : theme.colorScheme.surface,
          border: strong
              ? null
              : Border.all(color: theme.colorScheme.outlineVariant),
          borderRadius: BorderRadius.circular(AppRadius.l),
        ),
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.l,
          runSpacing: AppSpacing.m,
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 620),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.xs,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      title,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: strong ? colors.onActionContainer : null,
                      ),
                    ),
                  ),
                  Text(
                    body,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: strong ? colors.onActionContainer : null,
                    ),
                  ),
                ],
              ),
            ),
            Wrap(
              spacing: AppSpacing.s,
              runSpacing: AppSpacing.s,
              children: [
                if (second != null)
                  OutlinedButton(onPressed: second.$2, child: Text(second.$1)),
                FilledButton(onPressed: primary.$2, child: Text(primary.$1)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
