import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/up_button.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../events/state/events_providers.dart';
import '../../group_standings/state/podium_deliveries.dart';
import '../data/league_models.dart';
import '../state/league_prize_deliveries.dart';
import '../state/league_providers.dart';
import 'league_actions.dart';
import 'league_prize_card.dart';

enum _Filter { all, todo, done }

/// «Entrega de premios» of the league (docs/producto/premios.md, A): the final podium of each
/// category, marked as handed out (or undone) one by one, also without network. The club and the
/// helpers with Podios in the last phase come here.
class LeaguePrizesScreen extends ConsumerStatefulWidget {
  const LeaguePrizesScreen({super.key, required this.eventId});

  final String eventId;

  @override
  ConsumerState<LeaguePrizesScreen> createState() => _LeaguePrizesScreenState();
}

class _LeaguePrizesScreenState extends ConsumerState<LeaguePrizesScreen> {
  var _filter = _Filter.all;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final provider = leaguePrizesProvider(widget.eventId);
    final marks = marksOf(
      ref.watch(leaguePrizeDeliveriesProvider),
      widget.eventId,
    );
    return Scaffold(
      appBar: AppBar(
        leading: UpButton(
          label: l10n.leagueBackToLeague,
          fallback: '/leagues/${widget.eventId}',
        ),
        leadingWidth: UpButton.leadingWidth(context),
        title: Text(l10n.leaguePrizesTitle),
      ),
      body: AsyncView(
        value: ref.watch(provider),
        onRetry: () => ref.invalidate(provider),
        data: (prizes) => _list(context, prizes, marks),
      ),
    );
  }

  Widget _list(
    BuildContext context,
    List<LeaguePrize> prizes,
    Map<String, bool> marks,
  ) {
    final l10n = AppLocalizations.of(context);
    final width = MediaQuery.sizeOf(context).width;
    bool delivered(LeaguePrize p) => marks[p.categoryName] ?? p.delivered;
    final done = prizes.where(delivered).length;
    final shown = [
      for (final p in prizes)
        if (switch (_filter) {
          _Filter.all => true,
          _Filter.todo => !delivered(p),
          _Filter.done => delivered(p),
        })
          p,
    ];
    return ListView(
      padding: EdgeInsets.all(width >= 600 ? AppSpacing.xl : AppSpacing.m),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1120),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.l,
              children: [
                _Band(
                  eventId: widget.eventId,
                  done: done,
                  total: prizes.length,
                ),
                if (prizes.isEmpty)
                  Text(l10n.leaguePrizeEmpty, textAlign: TextAlign.center)
                else ...[
                  _filters(l10n, prizes.length, done),
                  _Grid(
                    columns: width >= 1100 ? 3 : (width >= 720 ? 2 : 1),
                    children: [
                      for (final p in shown)
                        LeaguePrizeCard(
                          eventId: widget.eventId,
                          prize: p,
                          delivered: delivered(p),
                          unsent: marks.containsKey(p.categoryName),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _filters(AppLocalizations l10n, int total, int done) => Wrap(
    spacing: AppSpacing.s,
    runSpacing: AppSpacing.s,
    children: [
      for (final (f, label) in [
        (_Filter.all, l10n.leaguePrizesAll(total)),
        (_Filter.todo, l10n.leaguePrizesTodo(total - done)),
        (_Filter.done, l10n.leaguePrizesDone(done)),
      ])
        ChoiceChip(
          label: Text(label),
          selected: _filter == f,
          onSelected: (_) => setState(() => _filter = f),
        ),
    ],
  );
}

/// Rows of [columns] cards, each row as tall as its tallest card.
class _Grid extends StatelessWidget {
  const _Grid({required this.columns, required this.children});

  final int columns;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.m,
    children: [
      for (var i = 0; i < children.length; i += columns)
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.m,
            children: [
              for (var j = i; j < i + columns; j++)
                Expanded(
                  child: j < children.length
                      ? children[j]
                      : const SizedBox.shrink(),
                ),
            ],
          ),
        ),
    ],
  );
}

/// How far the delivery has gone; once all is handed out, closing the league (club only).
class _Band extends ConsumerWidget {
  const _Band({required this.eventId, required this.done, required this.total});

  final String eventId;
  final int done;
  final int total;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = BracketyColors.of(context);
    // Helpers cannot read the league: only the club sees the way to close it.
    final league = ref.watch(leagueProvider(eventId)).value;
    final all = total > 0 && done == total;
    final ink = colors.onBand;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.l),
      decoration: BoxDecoration(
        color: colors.band,
        borderRadius: BorderRadius.circular(AppRadius.l),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AppSpacing.l,
        runSpacing: AppSpacing.m,
        children: [
          _progress(context, league?.name, all),
          if (all &&
              league != null &&
              !league.closed &&
              !ref.watch(eventBlockedProvider(eventId)))
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: ink,
                foregroundColor: colors.band,
              ),
              onPressed: () => closeLeague(context, ref, eventId, closed: true),
              child: Text(l10n.leagueClose),
            ),
        ],
      ),
    );
  }

  Widget _progress(BuildContext context, String? name, bool all) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final ink = BracketyColors.of(context).onBand;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.xs,
      children: [
        if (name != null)
          Text(
            name,
            style: text.bodyMedium?.copyWith(color: ink.withValues(alpha: .78)),
          ),
        Semantics(
          header: true,
          child: Text(
            all
                ? l10n.leaguePrizesAllDone
                : l10n.leaguePrizesProgress(done, total),
            style: text.headlineMedium?.copyWith(
              color: ink,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        Text(
          all ? l10n.leaguePrizesAllDoneSub : l10n.leaguePrizesSub,
          style: text.bodyMedium?.copyWith(color: ink),
        ),
        if (total > 0)
          SizedBox(
            width: 280,
            child: LinearProgressIndicator(
              value: done / total,
              minHeight: 6,
              color: ink,
              backgroundColor: ink.withValues(alpha: .25),
              borderRadius: BorderRadius.circular(AppRadius.s),
            ),
          ),
      ],
    );
  }
}
