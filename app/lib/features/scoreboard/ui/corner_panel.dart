import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../match/data/match_view.dart';
import '../../match/ui/corner.dart';
import '../../match/ui/fighter_text.dart';

/// One fighter as in Raul's design (2026-11-30): a rounded card in the corner's colour with the
/// name, "Rojo · club" and the score on top; under it a [note] (before the match: their rest)
/// or the [buttons]. [winner] marks the winner once it is over.
class CornerPanel extends StatelessWidget {
  const CornerPanel({
    super.key,
    required this.side,
    required this.corner,
    this.buttons,
    this.note,
    this.winner = false,
  });

  final Side side;
  final Corner corner;
  final Widget? buttons;
  final String? note;
  final bool winner;

  @override
  Widget build(BuildContext context) {
    final color = cornerColor(side);
    final onColor = TextStyle(color: color.onColor);
    final note = this.note;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s),
      child: Material(
        color: color.color,
        borderRadius: BorderRadius.circular(AppRadius.l),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.m),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.s,
            children: [
              Expanded(
                child: _Top(
                  side: side,
                  corner: corner,
                  winner: winner,
                  style: onColor,
                ),
              ),
              if (note != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.m,
                    vertical: AppSpacing.s,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(color: color.onColor, width: 2),
                    borderRadius: BorderRadius.circular(AppRadius.m),
                  ),
                  child: Text(
                    note,
                    style: onColor.copyWith(fontSize: 15),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ?buttons,
            ],
          ),
        ),
      ),
    );
  }
}

/// Name and "Rojo · club" on the left, the score as big as the card allows on the right.
class _Top extends StatelessWidget {
  const _Top({
    required this.side,
    required this.corner,
    required this.winner,
    required this.style,
  });

  final Side side;
  final Corner corner;
  final bool winner;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final details = _details(AppLocalizations.of(context), text);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s,
      children: [
        Expanded(
          flex: 3,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.topStart,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: details,
            ),
          ),
        ),
        Flexible(
          flex: 2,
          child: FittedBox(
            alignment: AlignmentDirectional.topEnd,
            child: Text(
              '${corner.points}',
              style: text.displayLarge?.merge(style).copyWith(height: 0.9),
            ),
          ),
        ),
      ],
    );
  }

  // The name (shrunk, never cut, with large text), "Rojo · club", a team's members, and the
  // winner's or the disqualified fighter's badge.
  List<Widget> _details(AppLocalizations l10n, TextTheme text) {
    final name = corner.label(l10n);
    final club = corner.club;
    final members = corner.membersLine;
    Widget small(String line) => Text(
      line,
      style: style.copyWith(fontSize: 13),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
    return [
      Tooltip(
        message: name,
        excludeFromSemantics: true,
        child: Text(
          name,
          style: text.titleMedium?.merge(style),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      small(
        club == null
            ? cornerName(l10n, side)
            : l10n.cornerOfClub(cornerName(l10n, side), club),
      ),
      if (members != null) small(members),
      if (winner) _Badge(text: l10n.winnerBadge, color: cornerColor(side)),
      if (corner.disqualified)
        _Badge(
          text: l10n.disqualified,
          color: cornerColor(side),
          outlined: true,
        ),
    ];
  }
}

class _Badge extends StatelessWidget {
  const _Badge({
    required this.text,
    required this.color,
    this.outlined = false,
  });

  final String text;
  final CompetitorColor color;
  final bool outlined;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(top: AppSpacing.xs),
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s, vertical: 2),
    decoration: BoxDecoration(
      color: outlined ? null : color.onColor,
      border: outlined ? Border.all(color: color.onColor, width: 2) : null,
      borderRadius: BorderRadius.circular(AppRadius.s),
    ),
    child: Text(
      text,
      style: Theme.of(context).textTheme.titleSmall
          ?.copyWith(color: outlined ? color.onColor : color.color),
    ),
  );
}
