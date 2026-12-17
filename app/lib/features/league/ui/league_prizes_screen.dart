import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/medal.dart';
import '../../../core/up_button.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../group_standings/state/podium_deliveries.dart';
import '../data/league_models.dart';
import '../state/league_prize_deliveries.dart';
import '../state/league_providers.dart';
import 'league_actions.dart';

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
    final width = MediaQuery.sizeOf(context).width;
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
        data: (prizes) {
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
          final columns = width >= 1100
              ? 3
              : width >= 720
              ? 2
              : 1;
          return ListView(
            padding: EdgeInsets.all(
              width >= 600 ? AppSpacing.xl : AppSpacing.m,
            ),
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
                        Wrap(
                          spacing: AppSpacing.s,
                          runSpacing: AppSpacing.s,
                          children: [
                            for (final (f, label) in [
                              (
                                _Filter.all,
                                l10n.leaguePrizesAll(prizes.length),
                              ),
                              (
                                _Filter.todo,
                                l10n.leaguePrizesTodo(prizes.length - done),
                              ),
                              (_Filter.done, l10n.leaguePrizesDone(done)),
                            ])
                              ChoiceChip(
                                label: Text(label),
                                selected: _filter == f,
                                onSelected: (_) => setState(() => _filter = f),
                              ),
                          ],
                        ),
                        _Grid(
                          columns: columns,
                          children: [
                            for (final p in shown)
                              _PrizeCard(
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
        },
      ),
    );
  }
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
    final text = Theme.of(context).textTheme;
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
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.xs,
            children: [
              if (league != null)
                Text(
                  league.name,
                  style: text.bodyMedium?.copyWith(
                    color: ink.withValues(alpha: .78),
                  ),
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
          ),
          if (all && league != null && !league.closed)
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
}

class _PrizeCard extends ConsumerWidget {
  const _PrizeCard({
    required this.eventId,
    required this.prize,
    required this.delivered,
    required this.unsent,
  });

  final String eventId;
  final LeaguePrize prize;
  final bool delivered;

  /// Marked on this device and not on the server yet.
  final bool unsent;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = BracketyColors.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final (chip, chipFill, chipInk) = delivered
        ? (
            l10n.leaguePrizeDelivered,
            colors.successContainer,
            colors.onSuccessContainer,
          )
        : prize.ready
        ? (
            l10n.leaguePrizeTodo,
            colors.actionContainer,
            colors.onActionContainer,
          )
        : (
            l10n.leaguePrizeWaits,
            theme.colorScheme.surfaceContainerHighest,
            theme.colorScheme.onSurface,
          );
    final at = prize.deliveredAt;
    final who = switch ((unsent, at, prize.deliveredBy)) {
      (true, _, _) => l10n.leaguePrizeOffline,
      (_, null, _) => null,
      (_, final at?, final by?) => l10n.podiumDeliveredBy(
        DateFormat.MMMd(locale).add_Hm().format(at),
        by,
      ),
      (_, final at?, null) => l10n.podiumDeliveredAt(
        DateFormat.MMMd(locale).add_Hm().format(at),
      ),
    };
    final changed = prize.deliveredPodium;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.m),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border.all(
          color: delivered
              ? theme.colorScheme.outlineVariant
              : theme.colorScheme.outline,
        ),
        borderRadius: BorderRadius.circular(AppRadius.l),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s,
        children: [
          Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    prize.categoryName,
                    style: theme.textTheme.headlineSmall,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.s,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: chipFill,
                  borderRadius: BorderRadius.circular(AppRadius.s),
                ),
                child: Text(
                  unsent ? l10n.leaguePrizePending : chip,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: chipInk,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          if (prize.places.isEmpty)
            Text(l10n.leaguePrizeNoMedals)
          else
            for (final p in prize.places) _Place(place: p),
          if (changed != null && delivered)
            Container(
              padding: const EdgeInsets.all(AppSpacing.s),
              decoration: BoxDecoration(
                color: colors.warningContainer,
                borderRadius: BorderRadius.circular(AppRadius.s),
              ),
              child: Text(
                l10n.leaguePrizeChanged(changed.join(', ')),
                style: TextStyle(color: colors.onWarningContainer),
              ),
            ),
          const Spacer(),
          if (who != null && delivered)
            Text(
              who,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          if (delivered)
            OutlinedButton(
              onPressed: () => _mark(context, ref, false),
              child: Text(l10n.undo),
            )
          else
            FilledButton(
              onPressed: prize.ready && prize.places.isNotEmpty
                  ? () => _mark(context, ref, true)
                  : null,
              child: Text(
                prize.ready ? l10n.leaguePrizeMark : l10n.leaguePrizeOpensLater,
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _mark(BuildContext context, WidgetRef ref, bool on) async {
    final l10n = AppLocalizations.of(context);
    final toasts = Toasts.of(context);
    final ok = await ref
        .read(leaguePrizeDeliveriesProvider.notifier)
        .mark(eventId, prize.categoryName, on);
    if (!ok) toasts.show(l10n.podiumDeliverRefused, kind: ToastKind.error);
  }
}

class _Place extends StatelessWidget {
  const _Place({required this.place});

  final ({
    int medal,
    int position,
    String name,
    String? organizationName,
    int total,
  })
  place;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final name = medalName(l10n, place.medal);
    return Row(
      spacing: AppSpacing.s,
      children: [
        Tooltip(
          message: name,
          child: Semantics(
            label: name,
            child: Container(
              width: 32,
              height: 32,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: medalColor(place.medal),
                shape: BoxShape.circle,
              ),
              child: Text(
                '${place.position}',
                style: theme.textTheme.titleSmall?.copyWith(
                  color: Colors.black,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                place.name,
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (place.organizationName case final org?)
                Text(
                  org,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
        Text('${place.total}', style: theme.textTheme.titleMedium),
      ],
    );
  }
}
