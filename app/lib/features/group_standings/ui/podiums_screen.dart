import 'dart:async';

import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/medal.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../data/podium.dart';
import '../state/group_standings_providers.dart';
import '../state/podium_deliveries.dart';

/// Widest a group's card grows; wider windows put several side by side.
const _cardWidth = 440.0;

/// «Podios»: the finished groups, the latest first, and who gets each medal. For the helper at
/// the medal table, who reads the names out loud: the names are what stands out. It updates on
/// its own as groups end. «Premios entregados» folds a group away at the end, undoable, and works
/// without network.
class PodiumsScreen extends ConsumerWidget {
  const PodiumsScreen({super.key, required this.eventId});

  final String eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final provider = podiumsProvider(eventId);
    final marks = ref.watch(podiumDeliveriesProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.podiumsTitle)),
      body: AsyncView(
        value: ref.watch(provider),
        onRetry: () => ref.invalidate(provider),
        data: (podiums) => podiums.isEmpty
            ? _Empty(text: l10n.podiumsEmpty)
            : _Podiums(
                eventId: eventId,
                podiums: podiums,
                marks: {
                  for (final MapEntry(:key, :value) in marks.entries)
                    if (key.startsWith('$eventId/'))
                      key.substring(eventId.length + 1): value,
                },
              ),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.text, this.title});

  final String text;
  final String? title;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (title != null) ...[
            Icon(
              Icons.check_circle_outline,
              size: 36,
              color: BracketyColors.of(context).success,
            ),
            const SizedBox(height: AppSpacing.s),
            Text(title!, style: Theme.of(context).textTheme.titleMedium),
          ],
          Text(text, textAlign: TextAlign.center),
        ],
      ),
    ),
  );
}

/// Still to hand out first, side by side; what was handed out folded at the end, each undoable.
/// [marks]: groupId → delivered, made on this device and not on the server yet.
class _Podiums extends ConsumerWidget {
  const _Podiums({
    required this.eventId,
    required this.podiums,
    required this.marks,
  });

  final String eventId;
  final List<Podium> podiums;
  final Map<String, bool> marks;

  bool _delivered(Podium p) => marks[p.groupId] ?? p.deliveredAt != null;

  Future<void> _mark(
    BuildContext context,
    WidgetRef ref,
    Podium podium,
    bool delivered,
  ) async {
    final l10n = AppLocalizations.of(context);
    final toasts = Toasts.of(context);
    final deliveries = ref.read(podiumDeliveriesProvider.notifier);
    if (delivered) {
      toasts.show(
        l10n.podiumDeliveredDone(_title(l10n, podium)),
        kind: ToastKind.success,
        action: (
          label: l10n.undo,
          onPressed: () =>
              unawaited(deliveries.mark(eventId, podium.groupId, false)),
        ),
      );
    }
    if (!await deliveries.mark(eventId, podium.groupId, delivered)) {
      toasts.show(l10n.podiumDeliverRefused, kind: ToastKind.error);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final pending = [
      for (final p in podiums)
        if (!_delivered(p)) p,
    ];
    final done = [
      for (final p in podiums)
        if (_delivered(p)) p,
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final room = constraints.maxWidth - 2 * AppSpacing.l;
        final columns = (room / _cardWidth).floor().clamp(1, 4);
        final width = columns == 1
            ? room
            : (room - (columns - 1) * AppSpacing.l) / columns;
        return SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.l),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.podiumsCount(pending.length, done.length),
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: AppSpacing.m),
              if (pending.isEmpty)
                _Empty(
                  title: l10n.podiumsAllDelivered,
                  text: l10n.podiumsAllDeliveredHint,
                )
              else
                Wrap(
                  spacing: AppSpacing.l,
                  runSpacing: AppSpacing.l,
                  children: [
                    for (final p in pending)
                      SizedBox(
                        width: width,
                        child: PodiumCard(
                          podium: p,
                          onDelivered: () =>
                              unawaited(_mark(context, ref, p, true)),
                        ),
                      ),
                  ],
                ),
              if (done.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.l),
                _Delivered(
                  podiums: done,
                  unsent: {
                    for (final p in done)
                      if (marks.containsKey(p.groupId)) p.groupId,
                  },
                  onUndo: (p) => unawaited(_mark(context, ref, p, false)),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

String _title(AppLocalizations l10n, Podium podium) =>
    podium.categoryName == null
    ? l10n.bandGroup(podium.groupNumber)
    : l10n.podiumGroup(podium.categoryName!, podium.groupNumber);

/// «Entregados (N)», folded: one line each with who marked it; opened, its medals.
class _Delivered extends StatelessWidget {
  const _Delivered({
    required this.podiums,
    required this.unsent,
    required this.onUndo,
  });

  final List<Podium> podiums;
  final Set<String> unsent;
  final void Function(Podium) onUndo;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    String detail(Podium p) {
      final at = p.deliveredAt;
      if (unsent.contains(p.groupId) || at == null) {
        return l10n.podiumDeliveryPending;
      }
      final time = DateFormat.Hm(locale).format(at);
      return p.deliveredBy == null
          ? l10n.podiumDeliveredAt(time)
          : l10n.podiumDeliveredBy(time, p.deliveredBy!);
    }

    return Card.outlined(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        shape: const Border(),
        title: Text(
          l10n.podiumsDelivered(podiums.length),
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: scheme.onSurfaceVariant,
          ),
        ),
        children: [
          for (final p in podiums)
            _DeliveredRow(
              podium: p,
              detail: detail(p),
              onUndo: () => onUndo(p),
            ),
        ],
      ),
    );
  }
}

class _DeliveredRow extends StatelessWidget {
  const _DeliveredRow({
    required this.podium,
    required this.detail,
    required this.onUndo,
  });

  final Podium podium;
  final String detail;
  final VoidCallback onUndo;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final title = [
      _title(l10n, podium),
      if (podium.matNumber != null) l10n.bandMat(podium.matNumber!),
    ].join(' · ');
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: scheme.outlineVariant)),
      ),
      child: ExpansionTile(
        shape: const Border(),
        controlAffinity: ListTileControlAffinity.leading,
        title: Text(title),
        subtitle: Text(detail),
        textColor: scheme.onSurfaceVariant,
        collapsedTextColor: scheme.onSurfaceVariant,
        trailing: Tooltip(
          message: l10n.podiumUndoLabel(title),
          child: OutlinedButton.icon(
            onPressed: onUndo,
            icon: const Icon(Icons.undo),
            label: Text(l10n.undo),
          ),
        ),
        childrenPadding: const EdgeInsets.fromLTRB(
          AppSpacing.l,
          0,
          AppSpacing.l,
          AppSpacing.s,
        ),
        children: [for (final place in podium.places) _PlaceRow(place: place)],
      ),
    );
  }
}

/// A finished group: where and when it ended and its places; outlined in amber while a tie waits.
class PodiumCard extends StatelessWidget {
  const PodiumCard({
    super.key,
    required this.podium,
    required this.onDelivered,
  });

  final Podium podium;
  final VoidCallback onDelivered;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = BracketyColors.of(context);
    final scheme = Theme.of(context).colorScheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final title = _title(l10n, podium);
    final when = podium.finishedAt == null
        ? null
        : DateFormat.Hm(locale).format(podium.finishedAt!);
    final where = switch ((podium.matNumber, when)) {
      (final mat?, final at?) => l10n.podiumMatAt(mat, at),
      (final mat?, null) => l10n.bandMat(mat),
      (null, final at?) => l10n.podiumAt(at),
      _ => null,
    };
    return Card.outlined(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.l),
        side: BorderSide(
          color: podium.awaitsMatManager
              ? colors.warning
              : scheme.outlineVariant,
          width: podium.awaitsMatManager ? 2 : 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.l),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(title, style: text.titleMedium),
            ),
            if (where != null)
              Text(
                where,
                style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
            if (podium.awaitsMatManager) ...[
              const SizedBox(height: AppSpacing.s),
              _Waiting(text: l10n.podiumAwaitsMatManager),
            ],
            const SizedBox(height: AppSpacing.s),
            for (final place in podium.places) _PlaceRow(place: place),
            const SizedBox(height: AppSpacing.s),
            if (podium.awaitsMatManager)
              OutlinedButton(
                onPressed: null,
                child: Text(l10n.podiumDeliverAfterTie),
              )
            else
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: colors.success,
                  foregroundColor: colors.onSuccess,
                  minimumSize: const Size.fromHeight(48),
                ),
                onPressed: onDelivered,
                icon: const Icon(Icons.check),
                label: Text(l10n.podiumDeliver),
              ),
          ],
        ),
      ),
    );
  }
}

class _Waiting extends StatelessWidget {
  const _Waiting({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = BracketyColors.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.warningContainer,
        borderRadius: BorderRadius.circular(AppRadius.s),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s),
        child: Text(
          text,
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: colors.onWarningContainer),
        ),
      ),
    );
  }
}

/// The medal and the name, large, to read out; the club or the team's people below.
class _PlaceRow extends StatelessWidget {
  const _PlaceRow({required this.place});

  final PodiumPlace place;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final name = place.teamNumber == null
        ? place.name
        : l10n.teamName(place.teamNumber!);
    final detail = [
      if (place.members.isNotEmpty) place.members.join(', '),
      ?place.club,
    ].join('\n');
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.s),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PlaceBadge(place: place.place),
          const SizedBox(width: AppSpacing.m),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: text.titleLarge),
                if (detail.isNotEmpty)
                  Text(
                    detail,
                    style: text.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          if (place.tied)
            Tooltip(
              message: l10n.standingsTied,
              child: const Icon(Icons.balance),
            ),
        ],
      ),
    );
  }
}
