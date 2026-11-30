import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../match/data/match_state.dart';
import '../../match/data/match_view.dart';
import '../../match/ui/corner.dart';
import '../../match/ui/fighter_text.dart';
import 'action_sheet.dart';
import 'corner_cells.dart';
import 'point_pair.dart';
import 'scoreboard_text.dart';

/// What a corner's win button does: a sport's [finish] (a submission, by name), the extra time
/// or the referee's decision.
typedef CornerChoice = ({MatchAction action, String? finish});

/// The corner's buttons as in Raul's design, option B (2026-11-30): each value as [+N|−N], two
/// equal white buttons, and the flag at the end of the first row; under them, what each +N with
/// several actions can be, and why a locked one is off. A +N with several actions asks which one
/// scored. [canPoint]: the points, also when the clock already shows 0:00 (F1-3).
/// [canSanction]: the flag and the wins. [canRemove]: taking points back is a correction, also
/// once the time or the points ended the match. [extraTimeDue], [refereeDue]: a tie no tiebreak
/// settled; the referee says who won, and only that. [locks]: what this corner cannot score now.
class CornerButtons extends StatelessWidget {
  const CornerButtons({
    super.key,
    required this.side,
    required this.corner,
    required this.scoring,
    required this.canPoint,
    required this.canSanction,
    required this.canRemove,
    required this.extraTimeDue,
    this.refereeDue = false,
    this.locks = const {},
    this.short = false,
    required this.onPoint,
    required this.onRemovePoint,
    required this.onChoice,
    required this.onFlag,
  });

  final Side side;
  final Corner corner;
  final Scoring scoring;
  final bool canPoint;
  final bool canSanction;
  final bool canRemove;
  final bool extraTimeDue;
  final bool refereeDue;
  final Map<String, ActionBlock> locks;

  /// Little height for the corner (a phone): lower rows, the wins as squares.
  final bool short;

  /// [reason]: the action's label; null for a sport with a single action (tambo).
  final void Function(int value, String? reason) onPoint;
  final void Function(int value) onRemovePoint;
  final void Function(CornerChoice choice) onChoice;
  final VoidCallback onFlag;

  /// A single row, as in the design; several rows keep to 56, still over 48.
  static const _oneRow = AppSizes.scoreTouchTarget;
  static const _rows = 56.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cornerLabel = cornerName(l10n, side);
    final color = cornerColor(side);
    if (extraTimeDue || refereeDue) {
      return DecideButton(
        color: color,
        name: corner.label(l10n),
        how: refereeDue ? l10n.decideByReferee : l10n.decideByExtraTime,
        semantics: refereeDue
            ? l10n.refereeWinsFor(cornerLabel)
            : l10n.extraTimeWonBy(cornerLabel),
        onPressed: () => onChoice((
          action: refereeDue
              ? MatchAction.refereeDecision
              : MatchAction.extraTime,
          finish: null,
        )),
      );
    }
    final values = {for (final a in scoring.actions) a.value}.toList()..sort();
    return LayoutBuilder(
      builder: (context, size) {
        // Two pairs a row when each button keeps 48 wide next to the flag; else one.
        final perRow = (size.maxWidth - _rows - 3 * AppSpacing.s) / 4 >= 48
            ? 2
            : 1;
        final lines = _lines(context, l10n, values, color, cornerLabel, perRow);
        final height = lines.length > 2 && perRow == 1
            ? AppSizes.touchTarget
            : lines.length > 1 || short
            ? _rows
            : _oneRow;
        // A narrow, short corner (a phone on its side) keeps the room for the buttons; the
        // buttons still say what each value is for.
        final caption = perRow == 1 && lines.length > 2
            ? const <String>[]
            : _caption(l10n, values);
        return _grid(lines, height, caption, color);
      },
    );
  }

  Widget _grid(
    List<List<Widget Function(double)>> lines,
    double height,
    List<String> caption,
    CompetitorColor color,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.xs,
      children: [
        // Fixed: with large text the labels shrink, the rows do not grow over the score.
        for (final line in lines)
          SizedBox(
            height: height,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.s,
              children: [for (final cell in line) cell(height)],
            ),
          ),
        if (caption.isNotEmpty)
          Text(
            caption.join('\n'),
            style: TextStyle(color: color.onColor, fontSize: 13),
            maxLines: short ? 2 : 3,
            overflow: TextOverflow.ellipsis,
          ),
      ],
    );
  }

  // Rows of cells, each built for the row's height: two pairs a row, the flag closing the first,
  // the wins the last.
  List<List<Widget Function(double)>> _lines(
    BuildContext context,
    AppLocalizations l10n,
    List<int> values,
    CompetitorColor color,
    String cornerLabel,
    int perRow,
  ) {
    final named = scoring.actions.length > 1;
    Widget Function(double) pair(int value) =>
        (height) => Expanded(
          flex: 2,
          child: PointPair(
            value: value,
            labels: named
                ? orList(l10n, [
                    for (final a in scoring.actionsWorth(value)) a.label,
                  ])
                : null,
            lock: _lockOf(l10n, value),
            cornerLabel: cornerLabel,
            color: color,
            height: height,
            onAdd: canPoint ? () => _score(context, value, named, color) : null,
            onRemove: canRemove && corner.points >= value
                ? () => onRemovePoint(value)
                : null,
          ),
        );
    final lines = <List<Widget Function(double)>>[
      for (var i = 0; i < values.length; i += perRow)
        [for (final v in values.skip(i).take(perRow)) pair(v)],
    ];
    lines.first.add(
      (height) => FlagButton(
        corner: corner,
        color: color,
        size: height,
        label: l10n.flagWarnings(
          cornerLabel,
          corner.warnings + corner.oneHandWarnings,
        ),
        onPressed: canSanction ? onFlag : null,
      ),
    );
    final wins = [
      for (final finish in scoring.finishes)
        (double height) => _win(l10n, finish, color, cornerLabel, height),
    ];
    if (wins.isNotEmpty) {
      short || (perRow == 2 && lines.last.length == 1)
          ? lines.last.addAll(wins)
          : lines.add(wins);
    }
    return lines;
  }

  // A short corner (a phone) has no room for a row of its own: the wins close the last row as
  // squares, named in their tooltip.
  Widget _win(
    AppLocalizations l10n,
    String finish,
    CompetitorColor color,
    String cornerLabel,
    double height,
  ) {
    final button = WinButton(
      color: color,
      text: finish,
      square: short,
      semantics: l10n.finishFor(finish, cornerLabel),
      onPressed: canSanction
          ? () => onChoice((action: MatchAction.submission, finish: finish))
          : null,
    );
    return short
        ? SizedBox(width: height, child: button)
        : Expanded(child: button);
  }

  // "+1: sacar del cuadrado, llegar a la espalda o derribar", and each locked value's reason.
  List<String> _caption(AppLocalizations l10n, List<int> values) => [
    for (final value in values)
      if (_lockOf(l10n, value) case final why?)
        l10n.lockedCaption(value, scoring.actionsWorth(value).first.label, why)
      else if (scoring.actionsWorth(value) case final worth
          when worth.length > 1)
        l10n.pointsCaption(
          value,
          orList(l10n, [for (final a in worth) a.label]),
        ),
  ];

  // Why the + of [value] is off: only when every action of that value is locked.
  String? _lockOf(AppLocalizations l10n, int value) {
    final worth = scoring.actionsWorth(value);
    if (worth.any((a) => !locks.containsKey(a.label))) return null;
    return lockText(l10n, worth.first, locks[worth.first.label]);
  }

  Future<void> _score(
    BuildContext context,
    int value,
    bool named,
    CompetitorColor color,
  ) async {
    final worth = scoring.actionsWorth(value);
    if (worth.length == 1) {
      onPoint(value, named ? worth.first.label : null);
      return;
    }
    final label = await chooseAction(
      context,
      value: value,
      cornerTitle: corner.label(AppLocalizations.of(context)),
      color: color,
      actions: worth,
      locks: locks,
    );
    if (label != null) onPoint(value, label);
  }
}
