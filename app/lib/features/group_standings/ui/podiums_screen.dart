import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/medal.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../data/podium.dart';
import '../state/group_standings_providers.dart';

/// Widest a group's card grows; wider windows put several side by side.
const _cardWidth = 440.0;

/// «Podios»: the finished groups, the latest first, and who gets each medal. For the helper at
/// the medal table, who reads the names out loud: the names are what stands out. It updates on
/// its own as groups end.
class PodiumsScreen extends ConsumerWidget {
  const PodiumsScreen({super.key, required this.eventId});

  final String eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final provider = podiumsProvider(eventId);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.podiumsTitle)),
      body: AsyncView(
        value: ref.watch(provider),
        onRetry: () => ref.invalidate(provider),
        data: (podiums) => podiums.isEmpty
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  child: Text(l10n.podiumsEmpty, textAlign: TextAlign.center),
                ),
              )
            : _Grid(podiums: podiums),
      ),
    );
  }
}

/// One column on a phone; side by side, as many as fit, on wider windows.
class _Grid extends StatelessWidget {
  const _Grid({required this.podiums});

  final List<Podium> podiums;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final room = constraints.maxWidth - 2 * AppSpacing.l;
      final columns = (room / _cardWidth).floor().clamp(1, 4);
      final width = columns == 1
          ? room
          : (room - (columns - 1) * AppSpacing.l) / columns;
      return SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.l),
        child: Wrap(
          spacing: AppSpacing.l,
          runSpacing: AppSpacing.l,
          children: [
            for (final p in podiums)
              SizedBox(
                width: width,
                child: PodiumCard(podium: p),
              ),
          ],
        ),
      );
    },
  );
}

/// A finished group: where and when it ended and its places; outlined in amber while a tie waits.
class PodiumCard extends StatelessWidget {
  const PodiumCard({super.key, required this.podium});

  final Podium podium;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = BracketyColors.of(context);
    final scheme = Theme.of(context).colorScheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final title = podium.categoryName == null
        ? l10n.bandGroup(podium.groupNumber)
        : l10n.podiumGroup(podium.categoryName!, podium.groupNumber);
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
