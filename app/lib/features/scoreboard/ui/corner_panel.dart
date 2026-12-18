import 'dart:math';

import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../match/data/match_view.dart';
import '../../match/ui/corner.dart';
import '../../match/ui/fighter_text.dart';
import 'board_scale.dart';

/// One fighter: a card in the corner's colour with "Rojo · club", the name and the score; under
/// them a [note] (before the match: their rest) or the [buttons]. [winner] marks the winner once
/// it is over. [reasons]: why each of their points was scored ("+4 Espalda"), shown under the name
/// where there is room (Raul, 2026-12-08). A tall card (side by side, on a computer or a tablet) puts the score in the
/// middle as the thing to read from afar; a wide one (a phone upright) keeps it beside the name
/// so the buttons get the height (Raul, 2026-12-07).
class CornerPanel extends StatelessWidget {
  const CornerPanel({
    super.key,
    required this.side,
    required this.corner,
    this.buttons,
    this.note,
    this.winner = false,
    this.reasons = const [],
    this.scoreBeside = false,
  });

  final Side side;
  final Corner corner;
  final Widget? buttons;
  final String? note;
  final bool winner;
  final List<String> reasons;

  /// A phone on its side: little height, so the score beside the name and tighter margins.
  final bool scoreBeside;

  /// The name and the score always keep this much height; the buttons get the rest (Raul,
  /// 2026-12-18: on short screens only the buttons showed).
  static const _reserved = 56.0;

  @override
  Widget build(BuildContext context) {
    final color = cornerColor(side);
    final k = BoardScale.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s),
      child: Material(
        color: color.color,
        borderRadius: BorderRadius.circular(AppRadius.l),
        child: Padding(
          padding: EdgeInsets.all(
            (scoreBeside ? AppSpacing.s : AppSpacing.m) * k,
          ),
          child: LayoutBuilder(builder: _layout),
        ),
      ),
    );
  }

  // A tall card: the name on top and the score in the middle; a wide one, side by side.
  Widget _layout(BuildContext context, BoxConstraints size) {
    final color = cornerColor(side);
    final k = BoardScale.of(context);
    final note = this.note;
    // A tablet upright has height to spare too: the score in the middle there as well.
    final tall =
        !scoreBeside &&
        (size.maxHeight > size.maxWidth * 0.9 || size.maxHeight >= 400);
    final details = _Details(
      side: side,
      corner: corner,
      winner: winner,
      big: tall,
    );
    final score = _Score(points: corner.points, color: color, centred: tall);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s * k,
      children: [
        // With large text the name and the reasons shrink before the buttons do.
        if (tall) ...[
          Flexible(child: details),
          if (reasons.isNotEmpty)
            Flexible(
              child: _Reasons(reasons: reasons, color: color),
            ),
          Expanded(child: score),
        ] else
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.s,
              children: [
                Expanded(flex: 3, child: details),
                Flexible(flex: 2, child: score),
              ],
            ),
          ),
        if (note != null) _Note(text: note, color: color),
        if (buttons case final buttons?)
          ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: max(
                0,
                size.maxHeight - (_reserved + AppSpacing.s) * k,
              ),
            ),
            child: buttons,
          ),
      ],
    );
  }
}

/// The score as big as its room allows: centred in a tall card, top right in a wide one.
class _Score extends StatelessWidget {
  const _Score({
    required this.points,
    required this.color,
    required this.centred,
  });

  final int points;
  final CompetitorColor color;
  final bool centred;

  // As tall as its room, up to what reads well from the other side of the mat: in a tall card
  // centred, in a wide one beside the name. Bigger, it pushed the name and the buttons.
  @override
  Widget build(BuildContext context) {
    final cap = (centred ? 220.0 : 110.0) * BoardScale.of(context);
    return LayoutBuilder(
      builder: (context, size) => Align(
        alignment: centred ? Alignment.center : AlignmentDirectional.topEnd,
        child: SizedBox(
          height: size.maxHeight.isFinite
              ? size.maxHeight.clamp(0, cap).toDouble()
              : cap,
          child: _number(context),
        ),
      ),
    );
  }

  Widget _number(BuildContext context) => FittedBox(
    alignment: centred ? Alignment.center : AlignmentDirectional.topEnd,
    child: Text(
      '$points',
      style: Theme.of(context).textTheme.displayLarge
          ?.copyWith(color: color.onColor, height: 0.9),
    ),
  );
}

/// "+2 Derribo" "+4 Espalda": the newest that fit in two lines.
class _Reasons extends StatelessWidget {
  const _Reasons({required this.reasons, required this.color});

  final List<String> reasons;
  final CompetitorColor color;

  @override
  Widget build(BuildContext context) {
    final k = BoardScale.of(context);
    final style = Theme.of(context).textTheme.labelLarge?.copyWith(
      color: color.onColor,
      fontSize: 15 * k,
      fontWeight: FontWeight.w700,
    );
    final line = MediaQuery.textScalerOf(context).scale(15 * k) * 1.4 + 8 * k;
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: line * 2 + AppSpacing.xs * k),
      child: ClipRect(
        child: Wrap(
          spacing: AppSpacing.s * k,
          runSpacing: AppSpacing.xs * k,
          // Newest first, so the clipped ones are the oldest.
          children: [
            for (final reason in reasons.reversed)
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: AppSpacing.s * k,
                  vertical: 2 * k,
                ),
                decoration: BoxDecoration(
                  border: Border.all(color: color.onColor, width: 1.5),
                  borderRadius: BorderRadius.circular(AppRadius.s),
                ),
                child: Text(reason, style: style, maxLines: 1),
              ),
          ],
        ),
      ),
    );
  }
}

/// Before the match: "Puede empezar: descansó 1:20".
class _Note extends StatelessWidget {
  const _Note({required this.text, required this.color});

  final String text;
  final CompetitorColor color;

  @override
  Widget build(BuildContext context) {
    final k = BoardScale.of(context);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.m * k,
        vertical: AppSpacing.s * k,
      ),
      decoration: BoxDecoration(
        border: Border.all(color: color.onColor, width: 2),
        borderRadius: BorderRadius.circular(AppRadius.m),
      ),
      child: Text(
        text,
        style: Theme.of(context).textTheme.bodyLarge
            ?.copyWith(color: color.onColor, fontSize: 17 * k),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}

/// "Rojo · club" over the name (one line, shrunk and never cut, whole in the tooltip), a team's
/// members and the winner's or the disqualified fighter's badge. [big]: the tall card's sizes.
class _Details extends StatelessWidget {
  const _Details({
    required this.side,
    required this.corner,
    required this.winner,
    required this.big,
  });

  final Side side;
  final Corner corner;
  final bool winner;
  final bool big;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final k = BoardScale.of(context);
    final color = cornerColor(side);
    final ink = TextStyle(color: color.onColor);
    final name = corner.label(l10n);
    final club = corner.club;
    final members = corner.membersLine;
    Widget small(String line) => Text(
      line,
      style: text.bodyMedium?.merge(ink).copyWith(fontSize: 15 * k),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
    final column = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      spacing: 2 * k,
      children: [
        small(
          club == null
              ? cornerName(l10n, side)
              : l10n.cornerOfClub(cornerName(l10n, side), club),
        ),
        Tooltip(
          message: name,
          excludeFromSemantics: true,
          child: Text(
            name,
            style: text.titleLarge
                ?.merge(ink)
                .copyWith(fontSize: (big ? 30 : 22) * k, height: 1.15),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (members != null) small(members),
        if (winner) _Badge(text: l10n.winnerBadge, color: color),
        if (corner.disqualified)
          _Badge(text: l10n.disqualified, color: color, outlined: true),
      ],
    );
    // A long name or large text shrinks the block, never cuts it or pushes the buttons.
    return Align(
      alignment: AlignmentDirectional.topStart,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: AlignmentDirectional.topStart,
        child: column,
      ),
    );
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
  Widget build(BuildContext context) {
    final k = BoardScale.of(context);
    return Container(
      margin: EdgeInsets.only(top: AppSpacing.xs * k),
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.s * k, vertical: 2),
      decoration: BoxDecoration(
        color: outlined ? null : color.onColor,
        border: outlined ? Border.all(color: color.onColor, width: 2) : null,
        borderRadius: BorderRadius.circular(AppRadius.s),
      ),
      child: Text(
        text,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
          color: outlined ? color.onColor : color.color,
          fontSize: 16 * k,
        ),
      ),
    );
  }
}
