import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/settings_tile.dart';
import '../../../core/up_button.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/my_event.dart';
import '../data/league_models.dart';
import '../state/league_providers.dart';
import 'league_attendance_page.dart';
import 'league_plan.dart';
import 'league_podiums_page.dart';
import 'league_settings_pages.dart';

/// The pages of «Ajustes de la liga», in the index's order.
enum LeaguePage { name, phases, attendance, podiums, delivery, close }

IconData _icon(LeaguePage p) => switch (p) {
  LeaguePage.name => Icons.badge_outlined,
  LeaguePage.phases => Icons.view_week_outlined,
  LeaguePage.attendance => Icons.how_to_reg_outlined,
  LeaguePage.podiums => Icons.military_tech_outlined,
  LeaguePage.delivery => Icons.redeem_outlined,
  LeaguePage.close => Icons.flag_outlined,
};

String _title(AppLocalizations l10n, LeaguePage p) => switch (p) {
  LeaguePage.name => l10n.leagueSectionName,
  LeaguePage.phases => l10n.leagueSectionPhases,
  LeaguePage.attendance => l10n.leagueSectionAttendance,
  LeaguePage.podiums => l10n.leagueSectionPodiums,
  LeaguePage.delivery => l10n.leagueSectionDelivery,
  LeaguePage.close => l10n.leagueSectionClose,
};

String _about(AppLocalizations l10n, LeaguePage p) => switch (p) {
  LeaguePage.name => l10n.leagueAboutName,
  LeaguePage.phases => l10n.leagueAboutPhases,
  LeaguePage.attendance => l10n.leagueAboutAttendance,
  LeaguePage.podiums => l10n.leagueAboutPodiums,
  LeaguePage.delivery => l10n.leagueAboutDelivery,
  LeaguePage.close => l10n.leagueAboutClose,
};

/// «Ajustes de la liga» (docs/producto/premios.md, A): an index of pages and the open one; side by
/// side on wide windows, one after the other on a phone. Each page saves on its own.
class LeagueSettingsScreen extends ConsumerWidget {
  const LeagueSettingsScreen({super.key, required this.eventId, this.page});

  final String eventId;

  /// The open page's name; null: the index (a phone) or the first page.
  final String? page;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final provider = leagueProvider(eventId);
    final open = LeaguePage.values.asNameMap()[page];
    return Scaffold(
      appBar: AppBar(
        leading: UpButton(
          label: l10n.leagueBackToLeague,
          fallback: '/leagues/$eventId',
        ),
        leadingWidth: UpButton.leadingWidth(context),
        title: Text(l10n.leagueSettingsTitle),
      ),
      body: AsyncView(
        value: ref.watch(provider),
        onRetry: () => ref.invalidate(provider),
        data: (league) => LayoutBuilder(
          builder: (context, box) {
            final wide = box.maxWidth >= 900;
            final index = _Index(
              eventId: eventId,
              league: league,
              selected: wide ? open ?? LeaguePage.name : null,
            );
            if (wide) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(width: 320, child: index),
                  const VerticalDivider(width: 1),
                  Expanded(child: _page(league, open ?? LeaguePage.name)),
                ],
              );
            }
            if (open == null) return index;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _BackToIndex(eventId: eventId),
                Expanded(child: _page(league, open)),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _page(League league, LeaguePage p) =>
      _Page(key: ValueKey(p), eventId: eventId, league: league, page: p);
}

class _BackToIndex extends StatelessWidget {
  const _BackToIndex({required this.eventId});

  final String eventId;

  @override
  Widget build(BuildContext context) => SettingsBackToIndex(
    onPressed: () => context.replace('/leagues/$eventId/settings'),
  );
}

class _Index extends ConsumerWidget {
  const _Index({
    required this.eventId,
    required this.league,
    required this.selected,
  });

  final String eventId;
  final League league;
  final LeaguePage? selected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final prizes = league.over
        ? ref.watch(leaguePrizesProvider(eventId)).value
        : null;
    final groups = [
      (l10n.leagueGroupLeague, [LeaguePage.name, LeaguePage.phases]),
      (l10n.leagueGroupStandings, [LeaguePage.attendance, LeaguePage.podiums]),
      (l10n.leagueGroupPrizes, [LeaguePage.delivery]),
      (l10n.leagueGroupEnd, [LeaguePage.close]),
    ];
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.l),
      children: [
        for (final (heading, pages) in groups) ...[
          SettingsGroupHeading(heading),
          Card(
            margin: const EdgeInsets.only(bottom: AppSpacing.l),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (final (i, p) in pages.indexed) ...[
                  if (i > 0) const Divider(height: 1, indent: 72),
                  SettingsTile(
                    icon: _icon(p),
                    title: _title(l10n, p),
                    hint: _hint(l10n, p, prizes),
                    selected: p == selected,
                    onTap: () =>
                        context.replace('/leagues/$eventId/settings/${p.name}'),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }

  /// What each page holds now.
  String _hint(AppLocalizations l10n, LeaguePage p, List<LeaguePrize>? prizes) {
    final played = league.phases
        .where((p) => p.state == PhaseState.finished)
        .length;
    final own = league.phases
        .where((p) => p.attendancePoints != league.attendancePoints)
        .length;
    final podium = league.podium;
    return switch (p) {
      LeaguePage.name => league.name,
      LeaguePage.phases => l10n.leagueHintPhases(league.phaseCount, played),
      LeaguePage.attendance =>
        own == 0
            ? l10n.leagueHintAttendance(league.attendancePoints)
            : l10n.leagueHintAttendanceOwn(league.attendancePoints, own),
      LeaguePage.podiums => l10n.podiumPreset(
        podium.firsts,
        podium.seconds,
        podium.thirds,
      ),
      LeaguePage.delivery =>
        league.over
            ? l10n.leagueHintDelivery(
                prizes?.where((p) => p.delivered).length ?? 0,
                prizes?.length ?? 0,
              )
            : l10n.leagueHintDeliveryWaits,
      LeaguePage.close =>
        league.closed ? l10n.leagueHintClosed : l10n.leagueHintClose,
    };
  }
}

/// A page: its title and what it is for, then its own fields, at a readable width.
class _Page extends StatelessWidget {
  const _Page({
    super.key,
    required this.eventId,
    required this.league,
    required this.page,
  });

  final String eventId;
  final League league;
  final LeaguePage page;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(AppSpacing.l),
    children: [
      Align(
        alignment: AlignmentDirectional.topStart,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.readingMaxWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.l,
            children: [
              _PageTitle(page: page),
              switch (page) {
                LeaguePage.name => LeagueNamePage(
                  eventId: eventId,
                  league: league,
                ),
                LeaguePage.phases => LeaguePhasesPage(
                  eventId: eventId,
                  league: league,
                ),
                LeaguePage.attendance => LeagueAttendancePage(
                  eventId: eventId,
                  league: league,
                ),
                LeaguePage.podiums => LeaguePodiumsPage(
                  eventId: eventId,
                  league: league,
                ),
                LeaguePage.delivery => LeagueDeliveryPage(
                  eventId: eventId,
                  league: league,
                ),
                LeaguePage.close => LeagueClosePage(
                  eventId: eventId,
                  league: league,
                ),
              },
            ],
          ),
        ),
      ),
    ],
  );
}

class _PageTitle extends StatelessWidget {
  const _PageTitle({required this.page});

  final LeaguePage page;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = BracketyColors.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.m,
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: colors.actionContainer,
            borderRadius: BorderRadius.circular(AppRadius.l),
          ),
          child: Icon(_icon(page), color: colors.onActionContainer),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text(
                  _title(l10n, page),
                  style: theme.textTheme.headlineSmall,
                ),
              ),
              Text(
                _about(l10n, page),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
