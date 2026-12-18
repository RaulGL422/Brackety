import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

import '../../../core/status_tag.dart';
import '../../../l10n/gen/app_localizations.dart';

/// «Gana» with a cup beside the winner's name in a list of played matches: who won is never
/// left to the scores (a tie the mat manager decided, a disqualification).
class WinnerTag extends StatelessWidget {
  const WinnerTag({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return StatusTag(
      icon: Icons.emoji_events,
      label: AppLocalizations.of(context).winnerBadge,
      fill: scheme.primaryContainer,
      ink: scheme.onPrimaryContainer,
    );
  }
}

/// One side of a match in a list: its corner's mark, the name, «Gana» on the winner and its
/// points at the end of the line, never far from the name they belong to.
class ResultLine extends StatelessWidget {
  const ResultLine({
    super.key,
    required this.color,
    required this.name,
    this.score,
    this.winner = false,
  });

  final Color color;
  final String name;
  final int? score;
  final bool winner;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final weight = winner ? FontWeight.w800 : null;
    return Row(
      spacing: AppSpacing.s,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        Expanded(
          child: Row(
            spacing: AppSpacing.s,
            children: [
              Flexible(
                child: Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.bodyLarge?.copyWith(
                    fontWeight: weight ?? FontWeight.w500,
                  ),
                ),
              ),
              if (winner) const WinnerTag(),
            ],
          ),
        ),
        if (score != null)
          Text(
            '$score',
            style: text.titleLarge?.copyWith(
              fontWeight: weight,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
      ],
    );
  }
}
