import 'dart:async';

import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../events/state/events_providers.dart';
import '../data/podium.dart';
import '../state/group_standings_providers.dart';
import '../state/podium_deliveries.dart';
import 'podium_card.dart';
import 'podiums_screen.dart';

/// «Medallas por entregar» in Directo: one line per finished group not handed out, to mark it there.
/// What was handed out is undone in «Podios». Nothing until a group finishes, or for who cannot see
/// the podiums.
class LiveMedals extends ConsumerWidget {
  const LiveMedals({super.key, required this.eventId});

  final String eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final podiums = ref.watch(podiumsProvider(eventId)).value ?? const [];
    if (podiums.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final marks = marksOf(ref.watch(podiumDeliveriesProvider), eventId);
    final pending = podiums.where((p) => !isDelivered(p, marks)).toList();
    final done = podiums.length - pending.length;
    final blocked = ref.watch(eventBlockedProvider(eventId));
    void open() => unawaited(context.push('/events/$eventId/podiums'));
    return Card.outlined(
      margin: const EdgeInsets.only(bottom: AppSpacing.l),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.l),
        child: pending.isEmpty
            ? _AllDone(done: done, onOpen: open)
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Header(pending: pending.length, done: done),
                  // Many groups end at once: a box that scrolls, so the cards below stay near.
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 320),
                    child: Scrollbar(
                      child: SingleChildScrollView(
                        primary: false,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (final p in pending)
                              _Row(
                                podium: p,
                                onDelivered: blocked
                                    ? null
                                    : () => unawaited(
                                        markDelivered(
                                          context,
                                          ref,
                                          eventId,
                                          p,
                                          true,
                                        ),
                                      ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const Divider(height: 1),
                  TextButton.icon(
                    style: TextButton.styleFrom(
                      alignment: Alignment.centerLeft,
                    ),
                    onPressed: open,
                    icon: const Icon(Icons.chevron_right),
                    label: Text(l10n.liveMedalsOpen(done)),
                  ),
                ],
              ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.pending, required this.done});

  final int pending;
  final int done;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.end,
      spacing: AppSpacing.s,
      children: [
        Semantics(
          header: true,
          child: Text(
            l10n.liveMedalsTitle,
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        Text(l10n.podiumsCount(pending, done)),
      ],
    );
  }
}

/// Every finished group handed out: one line with how many, and the way to «Podios».
class _AllDone extends StatelessWidget {
  const _AllDone({required this.done, required this.onOpen});

  final int done;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.s,
          children: [
            Icon(
              Icons.check_circle_outline,
              color: BracketyColors.of(context).success,
            ),
            Text(
              l10n.liveMedalsAllDone(done),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        TextButton(onPressed: onOpen, child: Text(l10n.liveMedalsSeePodiums)),
      ],
    );
  }
}

/// Group and mat, when it ended and who is first; «Entregados», or «Aún no» while a tie waits.
class _Row extends StatelessWidget {
  const _Row({required this.podium, required this.onDelivered});

  final Podium podium;

  /// Null: it can only be looked at.
  final VoidCallback? onDelivered;

  String _detail(AppLocalizations l10n, String locale) {
    final names = podium.places.take(2).map((p) => p.name).join(', ');
    return [
      if (podium.finishedAt != null)
        l10n.podiumAt(DateFormat.Hm(locale).format(podium.finishedAt!)),
      if (names.isNotEmpty) podium.places.length > 2 ? '$names…' : names,
    ].join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final title = [
      podiumTitle(l10n, podium),
      if (podium.matNumber != null) l10n.bandMat(podium.matNumber!),
    ].join(' · ');
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: scheme.outlineVariant)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.s),
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.m,
          runSpacing: AppSpacing.s,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                if (podium.awaitsMatManager)
                  const _TieWaits()
                else
                  Text(
                    _detail(l10n, locale),
                    style: TextStyle(color: scheme.onSurfaceVariant),
                  ),
              ],
            ),
            if (onDelivered case final deliver?)
              _Button(waits: podium.awaitsMatManager, onPressed: deliver),
          ],
        ),
      ),
    );
  }
}

class _TieWaits extends StatelessWidget {
  const _TieWaits();

  @override
  Widget build(BuildContext context) {
    final colors = BracketyColors.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.warningContainer,
        borderRadius: BorderRadius.circular(AppRadius.s),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s),
        child: Text(
          AppLocalizations.of(context).liveMedalsTieWaits,
          style: TextStyle(color: colors.onWarningContainer),
        ),
      ),
    );
  }
}

class _Button extends StatelessWidget {
  const _Button({required this.waits, required this.onPressed});

  final bool waits;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = BracketyColors.of(context);
    if (waits) {
      return OutlinedButton(
        onPressed: null,
        child: Text(l10n.liveMedalsNotYet),
      );
    }
    return FilledButton.icon(
      style: FilledButton.styleFrom(
        backgroundColor: colors.success,
        foregroundColor: colors.onSuccess,
      ),
      onPressed: onPressed,
      icon: const Icon(Icons.check),
      label: Text(l10n.liveMedalsDeliver),
    );
  }
}
