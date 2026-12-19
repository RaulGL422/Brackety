import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/mat_overview.dart';
import '../../events/data/my_event.dart';
import '../../events/state/club_providers.dart';
import '../../events/state/events_providers.dart';
import '../../group_standings/ui/live_medals.dart';
import '../../grouping/state/grouping_providers.dart';
import '../../offline/state/offline_sync.dart';
import '../../phase/data/phase_repository.dart';
import '../../phase/ui/phase_bar.dart';
import 'day_timeline.dart';
import 'live_day_card.dart';
import 'live_mat_card.dart';
import 'live_recent_results.dart';
import 'live_shared_matches.dart';
import 'mat_card.dart';

/// «Directo» (docs/producto/panel-club-rediseno.md, 3): only to watch. The day and its state on top
/// (finishing it at the card's end), when each group plays, what each mat has on now and the last
/// results. Setting the mats up is in «Tapices».
class LiveTab extends ConsumerWidget {
  const LiveTab({super.key, required this.eventId});

  final String eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final provider = matsOverviewProvider(eventId);
    final phase = ref.watch(phaseProvider(eventId)).value;
    if (phase?.state == PhaseState.notStarted) {
      // Before the start there is nothing to watch: on the day, the checklist to start it.
      final date = ref.watch(myEventProvider(eventId)).value?.date;
      final today = DateUtils.dateOnly(ref.watch(deviceClockProvider)());
      final onTheDay = date != null && !DateUtils.dateOnly(date).isAfter(today);
      return ListView(
        children: [
          PhaseBar(eventId: eventId),
          if (!onTheDay)
            Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Text(l10n.liveNotStarted, textAlign: TextAlign.center),
            ),
        ],
      );
    }
    return AsyncView(
      value: ref.watch(provider),
      onRetry: () => ref.invalidate(provider),
      data: (mats) => mats.isEmpty
          ? Center(child: Text(l10n.matsEmpty))
          : _Live(eventId: eventId, mats: mats, phase: phase),
    );
  }
}

class _Live extends ConsumerStatefulWidget {
  const _Live({required this.eventId, required this.mats, this.phase});

  final String eventId;
  final List<MatOverview> mats;
  final Phase? phase;

  @override
  ConsumerState<_Live> createState() => _LiveState();
}

class _LiveState extends ConsumerState<_Live> {
  /// Each mat's card, for [MatJumps] to scroll to it.
  final _keys = <String, GlobalKey>{};

  /// On a phone each card carries its mat's day.
  Widget _grid(int columns) => _Grid(
    columns: columns,
    children: [
      for (final mat in widget.mats)
        KeyedSubtree(
          key: _keys.putIfAbsent(mat.id, GlobalKey.new),
          child: mat.isDisabled
              ? _DisabledMatCard(eventId: widget.eventId, mat: mat)
              : LiveMatCard(
                  eventId: widget.eventId,
                  mat: mat,
                  withForecast: columns == 1,
                ),
        ),
    ],
  );

  /// Beside the mats on a wide window: the medals to hand out above the last results. A league
  /// hands out its medals when it ends, not in each phase (Raul, 2026-12-15).
  Widget _aside(Widget results) => Column(
    children: [
      if (ref.watch(isCompetitionProvider(widget.eventId)) &&
          (ref.watch(myEventProvider(widget.eventId)).value?.givesMedals ??
              true))
        LiveMedals(eventId: widget.eventId),
      results,
    ],
  );

  @override
  Widget build(BuildContext context) {
    final now = ref.watch(deviceClockProvider)();
    final mats = widget.mats;
    final eventId = widget.eventId;
    final ungrouped = _ungrouped(ref, eventId);
    return LayoutBuilder(
      builder: (context, box) {
        final side = box.maxWidth >= 1200;
        final columns = box.maxWidth >= (side ? 1500 : 1100)
            ? 3
            : box.maxWidth >= 700
            ? 2
            : 1;
        final phone = columns == 1;
        final results = RecentResults(mats: mats);
        return ListView(
          padding: EdgeInsets.all(
            box.maxWidth >= 900 ? AppSpacing.xl : AppSpacing.l,
          ),
          children: [
            LiveDayCard(
              eventId: eventId,
              mats: mats,
              ungrouped: ungrouped,
              phase: widget.phase,
            ),
            const SizedBox(height: AppSpacing.l),
            if (phone && mats.length > 1)
              MatJumps(eventId: widget.eventId, mats: mats, keys: _keys)
            else if (!phone)
              DayTimeline(
                mats: [
                  for (final m in mats)
                    if (!m.isDisabled) m,
                ],
                now: now,
              ),
            const SizedBox(height: AppSpacing.l),
            // Groups waiting for a free mat: up here, not below every mat (Raul, 2026-12-15).
            SharedMatches(eventId: eventId),
            if (side)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.l,
                children: [
                  Expanded(child: _grid(columns)),
                  SizedBox(width: 360, child: _aside(results)),
                ],
              )
            else ...[
              _grid(columns),
              const SizedBox(height: AppSpacing.l),
              _aside(results),
            ],
          ],
        );
      },
    );
  }
}

/// Students without a group, only for who may make groups: a number, not a task for the club (Raul,
/// 2026-12-06). Null for the rest.
int? _ungrouped(WidgetRef ref, String eventId) {
  final me = ref.watch(myEventProvider(eventId)).value;
  if (!(me?.can(EventPermission.groups) ?? false)) return null;
  final categories = ref.watch(categoriesProvider(eventId)).value;
  if (categories == null) return null;
  final individual = categories.where((c) => !c.isTeam);
  return individual.fold<int>(0, (sum, c) => sum + c.participants - c.grouped);
}

class _Grid extends StatelessWidget {
  const _Grid({required this.columns, required this.children});

  final int columns;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final width = (box.maxWidth - AppSpacing.l * (columns - 1)) / columns;
      return Wrap(
        spacing: AppSpacing.l,
        runSpacing: AppSpacing.l,
        children: [
          for (final child in children) SizedBox(width: width, child: child),
        ],
      );
    },
  );
}

/// Out of use: since when; who controls the mats puts it back here.
class _DisabledMatCard extends ConsumerWidget {
  const _DisabledMatCard({required this.eventId, required this.mat});

  final String eventId;
  final MatOverview mat;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final controls = ref
        .watch(myPermissionsProvider(eventId))
        .contains(EventPermission.control);
    final time = DateFormat.Hm(Localizations.localeOf(context).toLanguageTag());
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: EdgeInsets.zero,
      color: scheme.surfaceContainerHighest,
      child: Column(
        children: [
          ListTile(
            textColor: scheme.onSurfaceVariant,
            iconColor: scheme.onSurfaceVariant,
            leading: const Icon(Icons.block),
            title: Text('${l10n.matTitle(mat.number)}, ${l10n.matDisabled}'),
            subtitle: Text(l10n.matDisabledSince(time.format(mat.disabledAt!))),
          ),
          if (controls)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.l),
              child: MatAvailability(eventId: eventId, mat: mat),
            ),
        ],
      ),
    );
  }
}
