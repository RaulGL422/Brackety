import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/up_button.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/my_event.dart';
import '../data/league_models.dart';
import '../state/league_providers.dart';
import 'league_actions.dart';
import 'league_attendance_page.dart';
import 'league_plan.dart';
import 'league_podiums_page.dart';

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
            Widget pageOf(LeaguePage p) => _Page(
              key: ValueKey(p),
              eventId: eventId,
              league: league,
              page: p,
            );
            if (wide) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(width: 320, child: index),
                  const VerticalDivider(width: 1),
                  Expanded(child: pageOf(open ?? LeaguePage.name)),
                ],
              );
            }
            if (open == null) return index;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.only(
                    left: AppSpacing.s,
                    top: AppSpacing.xs,
                  ),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TextButton.icon(
                      style: TextButton.styleFrom(
                        minimumSize: const Size(0, AppSizes.touchTarget),
                      ),
                      icon: const Icon(Icons.arrow_back),
                      label: Text(l10n.settingsBackToIndex),
                      onPressed: () =>
                          context.replace('/leagues/$eventId/settings'),
                    ),
                  ),
                ),
                Expanded(child: pageOf(open)),
              ],
            );
          },
        ),
      ),
    );
  }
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
    final played = league.phases
        .where((p) => p.state == PhaseState.finished)
        .length;
    final own = league.phases
        .where((p) => p.attendancePoints != league.attendancePoints)
        .length;
    final podium = league.podium;
    String hint(LeaguePage p) => switch (p) {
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
    final groups = [
      (l10n.leagueGroupLeague, [LeaguePage.name, LeaguePage.phases]),
      (l10n.leagueGroupStandings, [LeaguePage.attendance, LeaguePage.podiums]),
      (l10n.leagueGroupPrizes, [LeaguePage.delivery]),
      (l10n.leagueGroupEnd, [LeaguePage.close]),
    ];
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.s),
      children: [
        for (final (heading, pages) in groups) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.m,
              AppSpacing.m,
              AppSpacing.m,
              AppSpacing.xs,
            ),
            child: Semantics(
              header: true,
              child: Text(
                heading,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          for (final p in pages)
            _Tile(
              icon: _icon(p),
              title: _title(l10n, p),
              hint: hint(p),
              selected: p == selected,
              onTap: () =>
                  context.replace('/leagues/$eventId/settings/${p.name}'),
            ),
        ],
      ],
    );
  }
}

/// A page of the index: its icon in a square, its name and what it holds now; selected, the
/// action colour and a bar on its edge (as the phase's settings).
class _Tile extends StatelessWidget {
  const _Tile({
    required this.icon,
    required this.title,
    required this.hint,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String hint;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = BracketyColors.of(context);
    return Material(
      color: selected ? colors.actionContainer : Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Semantics(
          selected: selected,
          button: true,
          child: Container(
            constraints: const BoxConstraints(minHeight: 64),
            decoration: BoxDecoration(
              border: BorderDirectional(
                start: BorderSide(
                  color: selected ? colors.action : Colors.transparent,
                  width: 4,
                ),
              ),
            ),
            padding: const EdgeInsets.all(AppSpacing.m),
            child: Row(
              spacing: AppSpacing.m,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: selected
                        ? colors.action
                        : theme.colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(AppRadius.l),
                  ),
                  child: Icon(
                    icon,
                    size: 22,
                    color: selected
                        ? colors.onAction
                        : theme.colorScheme.onSurface,
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: selected ? colors.onActionContainer : null,
                        ),
                      ),
                      Text(
                        hint,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: selected
                              ? colors.onActionContainer
                              : theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right),
              ],
            ),
          ),
        ),
      ),
    );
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
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = BracketyColors.of(context);
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.l),
      children: [
        Align(
          alignment: AlignmentDirectional.topStart,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppSizes.readingMaxWidth,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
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
                ),
                const SizedBox(height: AppSpacing.l),
                switch (page) {
                  LeaguePage.name => _NamePage(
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
                  LeaguePage.delivery => _DeliveryPage(
                    eventId: eventId,
                    league: league,
                  ),
                  LeaguePage.close => _ClosePage(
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
}

class _NamePage extends ConsumerStatefulWidget {
  const _NamePage({required this.eventId, required this.league});

  final String eventId;
  final League league;

  @override
  ConsumerState<_NamePage> createState() => _NamePageState();
}

class _NamePageState extends ConsumerState<_NamePage> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.league.name);
  var _saving = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: _name,
            decoration: InputDecoration(labelText: l10n.leagueName),
            maxLength: 120,
            validator: (v) =>
                v == null || v.trim().isEmpty ? l10n.fieldRequired : null,
          ),
          LeagueSaveButton(saving: _saving, onPressed: _save),
        ],
      ),
    );
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final league = widget.league;
    setState(() => _saving = true);
    await changeLeague(
      context,
      ref,
      widget.eventId,
      (r) => r.save(
        widget.eventId,
        name: _name.text.trim(),
        podium: league.podium,
        categoryPodiums: league.categoryPodiums,
        globalStandings: league.globalStandings,
      ),
    );
    if (mounted) setState(() => _saving = false);
  }
}

/// A plain box for a page's state: what holds now and, below, why.
class _Box extends StatelessWidget {
  const _Box({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.m),
      decoration: BoxDecoration(
        border: Border.all(color: theme.colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(AppRadius.l),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.xs,
        children: [
          Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(body),
        ],
      ),
    );
  }
}

class _DeliveryPage extends ConsumerWidget {
  const _DeliveryPage({required this.eventId, required this.league});

  final String eventId;
  final League league;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final prizes = ref.watch(leaguePrizesProvider(eventId)).value;
    final total = prizes?.length ?? 0;
    final done = prizes?.where((p) => p.delivered).length ?? 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.m,
      children: [
        if (league.over)
          _Box(
            title: l10n.leaguePrizesProgress(done, total),
            body: l10n.leaguePrizesSub,
          )
        else
          _Box(
            title: l10n.leagueDeliveryOpens,
            body: l10n.leagueDeliveryOpensHint,
          ),
        _Box(
          title: l10n.leagueDeliveryWhoTitle,
          body: l10n.leagueDeliveryWhoClub,
        ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: FilledButton.icon(
            icon: const Icon(Icons.redeem_outlined),
            label: Text(l10n.leagueOpenDelivery),
            onPressed: () => context.push('/leagues/$eventId/prizes'),
          ),
        ),
      ],
    );
  }
}

class _ClosePage extends ConsumerStatefulWidget {
  const _ClosePage({required this.eventId, required this.league});

  final String eventId;
  final League league;

  @override
  ConsumerState<_ClosePage> createState() => _ClosePageState();
}

class _ClosePageState extends ConsumerState<_ClosePage> {
  var _saving = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final league = widget.league;
    final prizes = ref.watch(leaguePrizesProvider(widget.eventId)).value;
    final total = prizes?.length ?? 0;
    final done = prizes?.where((p) => p.delivered).length ?? 0;
    final played = league.phases
        .where((p) => p.state == PhaseState.finished)
        .length;
    Widget line(String label, String value, bool ok) => ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        ok ? Icons.check_circle : Icons.radio_button_unchecked,
        color: ok ? BracketyColors.of(context).success : null,
      ),
      title: Text(label),
      trailing: Text(value, style: Theme.of(context).textTheme.titleMedium),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        line(
          l10n.leagueClosePlayed,
          l10n.leagueOf(played, league.phaseCount),
          played >= league.phaseCount,
        ),
        line(
          l10n.leagueCloseDelivered,
          l10n.leagueOf(done, total),
          total > 0 && done == total,
        ),
        const SizedBox(height: AppSpacing.m),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: league.closed
              ? OutlinedButton.icon(
                  icon: const Icon(Icons.lock_open_outlined),
                  label: Text(l10n.leagueReopen),
                  onPressed: _saving ? null : () => _close(false, 0),
                )
              : FilledButton.icon(
                  icon: const Icon(Icons.flag_outlined),
                  label: Text(l10n.leagueCloseNow),
                  onPressed: _saving ? null : () => _close(true, total - done),
                ),
        ),
      ],
    );
  }

  Future<void> _close(bool closed, int undelivered) async {
    setState(() => _saving = true);
    await closeLeague(
      context,
      ref,
      widget.eventId,
      closed: closed,
      undelivered: undelivered,
    );
    if (mounted) setState(() => _saving = false);
  }
}
