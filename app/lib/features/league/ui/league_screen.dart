import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/up_button.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/my_event.dart';
import '../../events/state/events_providers.dart';
import '../../events/ui/blocked_event.dart';
import '../data/league_models.dart';
import '../state/league_providers.dart';
import 'league_actions.dart';
import 'league_band.dart';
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
    return Scaffold(
      appBar: _appBar(context, l10n, name, wide),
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

  PreferredSizeWidget _appBar(
    BuildContext context,
    AppLocalizations l10n,
    String? name,
    bool wide,
  ) {
    void settings() => context.push('/leagues/$eventId/settings');
    final button = wide
        ? Padding(
            padding: const EdgeInsets.only(right: AppSpacing.m),
            child: OutlinedButton.icon(
              icon: const Icon(Icons.settings_outlined),
              label: Text(l10n.leagueSettingsTitle),
              onPressed: settings,
            ),
          )
        : IconButton(
            tooltip: l10n.leagueSettingsTitle,
            icon: const Icon(Icons.settings_outlined),
            onPressed: settings,
          );
    return AppBar(
      leading: UpButton(label: l10n.eventsTitle, fallback: '/'),
      leadingWidth: UpButton.leadingWidth(context),
      title: Text(name ?? l10n.clubLeague),
      actions: [UnlessBlocked(eventId: eventId, child: button)],
    );
  }
}

typedef _Action = (String, VoidCallback);

/// «Qué toca ahora»: the one thing the club has to do next with the league, and its button.
class _NextStep extends ConsumerWidget {
  const _NextStep({required this.eventId, required this.league});

  final String eventId;
  final League league;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = league.phases.lastOrNull;
    if (current == null) return const SizedBox.shrink();
    final prizes = league.over || league.closed
        ? ref.watch(leaguePrizesProvider(eventId)).value
        : null;
    final total = prizes?.length ?? 0;
    final done = prizes?.where((p) => p.delivered).length ?? 0;
    final (title, body, primary, second) = _step(
      context,
      ref,
      current,
      done,
      total,
    );
    return _StepCard(
      title: title,
      body: body,
      primary: primary,
      second: second,
      strong: league.over && !league.closed,
    );
  }

  (String, String, _Action, _Action?) _step(
    BuildContext context,
    WidgetRef ref,
    LeaguePhase current,
    int done,
    int total,
  ) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final date = DateFormat.MMMMd(locale).format(current.date);
    void prizesScreen() => context.push('/leagues/$eventId/prizes');
    void openPhase() => context.push('/events/${current.eventId}/club');
    final blocked = ref.watch(eventBlockedProvider(eventId));
    void close(bool closed) => closeLeague(
      context,
      ref,
      eventId,
      closed: closed,
      undelivered: total - done,
    );
    return switch (current.state) {
      _ when league.closed => (
        l10n.leagueStepClosedTitle,
        [
          l10n.leagueStepClosedBody,
          if (total > 0) l10n.leaguePrizesProgress(done, total),
        ].join(' '),
        (l10n.leagueSeePrizes, prizesScreen),
        blocked ? null : (l10n.leagueReopen, () => close(false)),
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
        blocked ? null : (l10n.leagueClose, () => close(true)),
      ),
      PhaseState.finished => _between(
        l10n,
        l10n.leagueStepBetweenTitle(current.number, date),
        (l10n.leagueStepOpenPhase(current.number), openPhase),
        blocked ? null : () => context.push('/leagues/$eventId/prepare'),
      ),
    };
  }

  /// Between phases: the next one to prepare; without [prepare] (blocked), only the last one.
  (String, String, _Action, _Action?) _between(
    AppLocalizations l10n,
    String title,
    _Action open,
    VoidCallback? prepare,
  ) => prepare == null
      ? (title, l10n.eventBlockedBand, open, null)
      : (
          title,
          l10n.leagueStepBetweenBody(league.nextNumber),
          (l10n.setupPreparePhase(league.nextNumber), prepare),
          open,
        );
}

/// The step in words and its buttons; [strong] (the league is over) in the action colour.
class _StepCard extends StatelessWidget {
  const _StepCard({
    required this.title,
    required this.body,
    required this.primary,
    required this.second,
    required this.strong,
  });

  final String title;
  final String body;
  final _Action primary;
  final _Action? second;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final colors = BracketyColors.of(context);
    final theme = Theme.of(context);
    final ink = strong ? colors.onActionContainer : null;
    final wide = MediaQuery.sizeOf(context).width >= 600;
    final second = this.second;
    return Container(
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
                    style: theme.textTheme.headlineSmall?.copyWith(color: ink),
                  ),
                ),
                Text(
                  body,
                  style: theme.textTheme.bodyLarge?.copyWith(color: ink),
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
    );
  }
}
