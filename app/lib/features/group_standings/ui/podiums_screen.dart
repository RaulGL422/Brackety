import 'dart:async';

import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/up_button.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../events/state/events_providers.dart';
import '../data/podium.dart';
import '../state/group_standings_providers.dart';
import '../state/podium_deliveries.dart';
import 'podium_card.dart';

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
      appBar: AppBar(
        leading: UpButton(label: l10n.eventsTitle, fallback: '/'),
        leadingWidth: UpButton.leadingWidth(context),
        title: Text(l10n.podiumsTitle),
      ),
      body: AsyncView(
        value: ref.watch(provider),
        onRetry: () => ref.invalidate(provider),
        data: (podiums) => podiums.isEmpty
            ? _Empty(text: l10n.podiumsEmpty)
            : _Podiums(
                eventId: eventId,
                podiums: podiums,
                marks: marksOf(marks, eventId),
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

  bool _delivered(Podium p) => isDelivered(p, marks);

  /// The club chose how the list goes: latest finished first, or by category and group.
  List<Podium> _sorted(Iterable<Podium> list, bool byCategory) => list.toList()
    ..sort((a, b) {
      if (!byCategory) {
        return (b.finishedAt ?? DateTime(0)).compareTo(
          a.finishedAt ?? DateTime(0),
        );
      }
      final category = '${a.categoryName}'.compareTo('${b.categoryName}');
      return category != 0 ? category : a.groupNumber.compareTo(b.groupNumber);
    });

  Widget _sized(BuildContext context, WidgetRef ref, double width, Podium p) =>
      SizedBox(
        width: width,
        child: PodiumCard(
          podium: p,
          onDelivered: ref.watch(eventBlockedProvider(eventId))
              ? null
              : () => unawaited(markDelivered(context, ref, eventId, p, true)),
        ),
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final byCategory =
        ref.watch(myEventProvider(eventId)).value?.podiumsByCategory ?? false;
    final pending = _sorted(podiums.where((p) => !_delivered(p)), byCategory);
    final done = podiums.where(_delivered).toList();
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
                    for (final p in pending) _sized(context, ref, width, p),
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
                  onUndo: ref.watch(eventBlockedProvider(eventId))
                      ? null
                      : (p) => unawaited(
                          markDelivered(context, ref, eventId, p, false),
                        ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

/// Handed out, on the server or marked on this device ([marks]: groupId → delivered).
bool isDelivered(Podium p, Map<String, bool> marks) =>
    marks[p.groupId] ?? p.deliveredAt != null;

/// Marks it (or undoes it) with a notice to undo; says so when the server refuses it.
Future<void> markDelivered(
  BuildContext context,
  WidgetRef ref,
  String eventId,
  Podium podium,
  bool delivered,
) async {
  final l10n = AppLocalizations.of(context);
  final toasts = Toasts.of(context);
  final deliveries = ref.read(podiumDeliveriesProvider.notifier);
  if (delivered) {
    toasts.show(
      l10n.podiumDeliveredDone(podiumTitle(l10n, podium)),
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

/// «Entregados (N)», folded: one line each with who marked it; opened, its medals.
class _Delivered extends StatelessWidget {
  const _Delivered({
    required this.podiums,
    required this.unsent,
    required this.onUndo,
  });

  final List<Podium> podiums;
  final Set<String> unsent;
  final void Function(Podium)? onUndo;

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
              onUndo: onUndo == null ? null : () => onUndo!(p),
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
  final VoidCallback? onUndo;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final title = [
      podiumTitle(l10n, podium),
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
        // On a phone the word would squeeze the group's line: the icon, with its label.
        trailing: onUndo == null
            ? const SizedBox.shrink()
            : MediaQuery.sizeOf(context).width < 600
            ? IconButton.outlined(
                tooltip: l10n.podiumUndoLabel(title),
                onPressed: onUndo,
                icon: const Icon(Icons.undo),
              )
            : Tooltip(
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
        children: [
          for (final place in podium.places) PodiumPlaceRow(place: place),
        ],
      ),
    );
  }
}
