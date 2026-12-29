import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/medal.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../events/ui/blocked_event.dart';
import '../data/league_models.dart';
import '../state/league_prize_deliveries.dart';

/// A category's final podium, its state and the button to mark it handed out or undo it.
class LeaguePrizeCard extends ConsumerWidget {
  const LeaguePrizeCard({
    super.key,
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
    final changed = prize.deliveredPodium;
    final who = _who(context);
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
          _head(context),
          if (prize.places.isEmpty)
            Text(l10n.leaguePrizeNoMedals)
          else
            for (final p in prize.places) _Place(place: p),
          if (changed != null && delivered) _changed(context, changed),
          const Spacer(),
          if (who != null && delivered)
            Text(
              who,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          UnlessBlocked(
            eventId: eventId,
            child: delivered
                ? OutlinedButton(
                    onPressed: () => _mark(context, ref, false),
                    child: Text(l10n.undo),
                  )
                : FilledButton(
                    onPressed: prize.ready && prize.places.isNotEmpty
                        ? () => _mark(context, ref, true)
                        : null,
                    child: Text(
                      prize.ready
                          ? l10n.leaguePrizeMark
                          : l10n.leaguePrizeOpensLater,
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  /// The category and its state: handed out, to hand out, still fighting or waiting to send.
  Widget _head(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = BracketyColors.of(context);
    final (chip, fill, ink) = delivered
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
    return Row(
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
            color: fill,
            borderRadius: BorderRadius.circular(AppRadius.s),
          ),
          child: Text(
            unsent ? l10n.leaguePrizePending : chip,
            style: theme.textTheme.labelLarge?.copyWith(
              color: ink,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }

  /// Who handed it out and when; without network, that it will go later.
  String? _who(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final format = DateFormat.MMMd(
      Localizations.localeOf(context).toLanguageTag(),
    ).add_Hm();
    return switch ((unsent, prize.deliveredAt, prize.deliveredBy)) {
      (true, _, _) => l10n.leaguePrizeOffline,
      (_, null, _) => null,
      (_, final at?, final by?) => l10n.podiumDeliveredBy(
        format.format(at),
        by,
      ),
      (_, final at?, null) => l10n.podiumDeliveredAt(format.format(at)),
    };
  }

  /// The podium changed after handing it out: said, and the delivery holds.
  Widget _changed(BuildContext context, List<String> before) {
    final colors = BracketyColors.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s),
      decoration: BoxDecoration(
        color: colors.warningContainer,
        borderRadius: BorderRadius.circular(AppRadius.s),
      ),
      child: Text(
        AppLocalizations.of(context).leaguePrizeChanged(before.join(', ')),
        style: TextStyle(color: colors.onWarningContainer),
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
