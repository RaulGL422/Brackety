import 'dart:math';

import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../match/data/match_state.dart';
import '../../match/data/match_view.dart';
import '../../match/ui/corner.dart';
import '../../match/ui/fighter_text.dart';
import 'action_sheet.dart';
import 'board_scale.dart';
import 'corner_cells.dart';
import 'point_buttons.dart';
import 'scoreboard_text.dart';

/// What a corner's win button does: a sport's [finish] (a submission, by name), the extra time
/// or the mat manager's decision.
typedef CornerChoice = ({MatchAction action, String? finish});

/// The corner's buttons as in the design Raul approved (2026-12-08): one big +N per value, filled
/// white, on its own row (more rows when they do not fit); the −N, outlined, on the row under it;
/// then Avisos and the sport's finishes. On a phone the flag closes the +N row and the finishes the
/// −N one, as trophies. A +N with several actions asks which one scored; with one, it is saved
/// with it at once. [canPoint]: the points, also when the clock already shows 0:00 (F1-3).
/// [canSanction]: the wins. [canWarn]: the flag, also once the time ended. [canRemove]: taking points back is a correction, also
/// once the time or the points ended the match. [extraTimeDue], [matManagerDue]: a tie no tiebreak
/// settled; the mat manager says who won, and only that. [locks]: what this corner cannot score now.
class CornerButtons extends StatelessWidget {
  const CornerButtons({
    super.key,
    required this.side,
    required this.corner,
    required this.scoring,
    required this.canPoint,
    required this.canSanction,
    required this.canWarn,
    required this.canRemove,
    required this.extraTimeDue,
    this.matManagerDue = false,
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
  final bool canWarn;
  final bool canRemove;
  final bool extraTimeDue;
  final bool matManagerDue;
  final Map<String, ActionBlock> locks;

  /// Little height for the corner (a phone): lower rows, the flag and the finishes at the ends.
  final bool short;

  /// [reason]: the action's label; null for a sport with a single action (tambo).
  final void Function(int value, String? reason) onPoint;
  final void Function(int value) onRemovePoint;
  final void Function(CornerChoice choice) onChoice;
  final VoidCallback onFlag;

  /// The narrowest a button may get before the row wraps.
  static const _minCell = AppSizes.touchTarget;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cornerLabel = cornerName(l10n, side);
    final color = cornerColor(side);
    if (extraTimeDue || matManagerDue) return _decide(l10n, color, cornerLabel);
    final k = BoardScale.of(context);
    final values = {for (final a in scoring.actions) a.value}.toList()..sort();
    final gap = AppSpacing.s * k;
    return LayoutBuilder(
      builder: (context, size) {
        List<(bool, List<Widget>)> rowsOf(double primary, double secondary) =>
            values.length == 1
            ? _singleValue(
                context,
                l10n,
                values.single,
                color,
                cornerLabel,
                primary,
              )
            : _severalValues(
                context,
                l10n,
                values,
                color,
                cornerLabel,
                (size.maxWidth, gap, k),
                (primary, secondary),
              );
        var primary = (short ? 64.0 : 84.0) * k;
        var secondary = (short ? 52.0 : 60.0) * k;
        var rows = rowsOf(primary, secondary);
        final caption = _caption(l10n, values);
        final gaps = gap * (rows.length - 1);
        double tall(double p, double s) =>
            rows.fold(gaps, (sum, row) => sum + (row.$1 ? p : s));
        // Little room under the reserved name and score: the caption (why a + is off) keeps one
        // line, then the rows shrink, never under a touch target (Raul, 2026-12-18).
        final room = size.maxHeight;
        final line = MediaQuery.textScalerOf(context).scale(15 * k) * 1.4;
        var captionLines = min(caption.length, short ? 2 : 3);
        if (tall(primary, secondary) + line * captionLines + gap > room) {
          captionLines = min(captionLines, 1);
        }
        final captionHeight = caption.isEmpty ? 0 : line * captionLines + gap;
        if (tall(primary, secondary) + captionHeight > room) {
          final squeeze =
              (room - captionHeight - gaps) / (tall(primary, secondary) - gaps);
          primary = max(primary * squeeze, AppSizes.touchTarget);
          secondary = max(secondary * squeeze, AppSizes.touchTarget);
          rows = rowsOf(primary, secondary);
        }
        // Scrolls only when even the smallest rows do not fit (a tiny window, large text).
        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: gap,
            children: [
              // Fixed: with large text the labels shrink, the rows do not grow over the score.
              for (final (adds, row) in rows)
                SizedBox(
                  height: adds ? primary : secondary,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: gap,
                    children: row,
                  ),
                ),
              if (caption.isNotEmpty)
                Text(
                  caption.join('\n'),
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: color.onColor, fontSize: 15 * k),
                  maxLines: captionLines,
                  overflow: TextOverflow.ellipsis,
                ),
            ],
          ),
        );
      },
    );
  }

  // A tie no tiebreak settled: the mat manager says who won, and only that.
  Widget _decide(
    AppLocalizations l10n,
    CompetitorColor color,
    String cornerLabel,
  ) => DecideButton(
    color: color,
    name: corner.label(l10n),
    how: matManagerDue ? l10n.decideByMatManager : l10n.decideByExtraTime,
    semantics: matManagerDue
        ? l10n.matManagerWinsFor(cornerLabel)
        : l10n.extraTimeWonBy(cornerLabel),
    onPressed: () => onChoice((
      action: matManagerDue
          ? MatchAction.matManagerDecision
          : MatchAction.extraTime,
      finish: null,
    )),
  );

  // Tambo: one row, the +1 wide on the left; the −1 and the flag set apart on the right. Each
  // row says whether it is a row of +N (the tall one).
  List<(bool, List<Widget>)> _singleValue(
    BuildContext context,
    AppLocalizations l10n,
    int value,
    CompetitorColor color,
    String cornerLabel,
    double height,
  ) {
    return [
      (
        true,
        [
          Expanded(
            flex: 3,
            child: _add(
              context,
              l10n,
              value,
              color,
              cornerLabel,
              scoring.actions.length > 1,
              height,
            ),
          ),
          SizedBox(width: AppSpacing.m * BoardScale.of(context)),
          Expanded(child: _remove(value, color, cornerLabel, height)),
          Expanded(child: _flag(l10n, color, cornerLabel)),
        ],
      ),
      if (scoring.finishes.isNotEmpty)
        (
          false,
          [
            for (final finish in scoring.finishes)
              Expanded(child: _win(l10n, finish, color, cornerLabel, false)),
          ],
        ),
    ];
  }

  // Several values (grappling): the +N, as many to a row as fit, the −N under them, then the
  // flag and the finishes. On a phone with room for all in one row, the flag closes the +N row
  // and the finishes the −N one, as trophies.
  List<(bool, List<Widget>)> _severalValues(
    BuildContext context,
    AppLocalizations l10n,
    List<int> values,
    CompetitorColor color,
    String cornerLabel,
    (double, double, double) room,
    (double, double) heights,
  ) {
    final (primary, secondary) = heights;
    final named = scoring.actions.length > 1;
    final wins = scoring.finishes;
    final atEnds = short && _fits(values.length + 1, room);
    final perRow = _perRow(values.length, room);
    final chunks = [
      for (var i = 0; i < values.length; i += perRow)
        values.sublist(i, (i + perRow).clamp(0, values.length)),
    ];
    Widget cell(Widget child) => Expanded(child: child);
    return [
      for (final (i, chunk) in chunks.indexed)
        (
          true,
          [
            for (final v in chunk)
              cell(_add(context, l10n, v, color, cornerLabel, named, primary)),
            // The last row as wide as the others.
            for (var n = chunk.length; n < perRow; n++)
              const Expanded(child: SizedBox.shrink()),
            if (atEnds && i == 0) cell(_flag(l10n, color, cornerLabel)),
          ],
        ),
      for (final (i, chunk) in chunks.indexed)
        (
          false,
          [
            for (final v in chunk)
              cell(_remove(v, color, cornerLabel, secondary)),
            for (var n = chunk.length; n < perRow; n++)
              const Expanded(child: SizedBox.shrink()),
            if (atEnds && i == 0) ...[
              for (final finish in wins)
                cell(_win(l10n, finish, color, cornerLabel, true)),
              // Under the flag, so the −N stay under their +N.
              if (wins.isEmpty) const Expanded(child: SizedBox.shrink()),
            ],
          ],
        ),
      if (!atEnds)
        (
          false,
          [
            cell(_flag(l10n, color, cornerLabel)),
            for (final finish in wins)
              cell(_win(l10n, finish, color, cornerLabel, false)),
          ],
        ),
    ];
  }

  // Whether [count] buttons fit side by side, none narrower than a touch.
  static bool _fits(int count, (double, double, double) room) {
    final (width, gap, k) = room;
    return (width - gap * (count - 1)) / count >= _minCell * k;
  }

  // As many to a row as fit.
  static int _perRow(int count, (double, double, double) room) {
    var perRow = count;
    while (perRow > 1 && !_fits(perRow, room)) {
      perRow--;
    }
    return perRow;
  }

  Widget _add(
    BuildContext context,
    AppLocalizations l10n,
    int value,
    CompetitorColor color,
    String cornerLabel,
    bool named,
    double height,
  ) => AddPointButton(
    value: value,
    labels: named
        ? orList(l10n, [for (final a in scoring.actionsWorth(value)) a.label])
        : null,
    lock: _lockOf(l10n, value),
    cornerLabel: cornerLabel,
    color: color,
    height: height,
    onPressed: canPoint ? () => _score(context, value, named, color) : null,
  );

  Widget _remove(
    int value,
    CompetitorColor color,
    String cornerLabel,
    double height,
  ) => RemovePointButton(
    value: value,
    cornerLabel: cornerLabel,
    color: color,
    height: height,
    onPressed: canRemove && corner.points >= value
        ? () => onRemovePoint(value)
        : null,
  );

  Widget _flag(
    AppLocalizations l10n,
    CompetitorColor color,
    String cornerLabel,
  ) => FlagButton(
    corner: corner,
    color: color,
    label: l10n.flagWarnings(
      cornerLabel,
      corner.warnings + corner.oneHandWarnings,
    ),
    onPressed: canWarn ? onFlag : null,
  );

  // A narrow cell has no room for the name: a trophy, named in its tooltip.
  Widget _win(
    AppLocalizations l10n,
    String finish,
    CompetitorColor color,
    String cornerLabel,
    bool square,
  ) => WinButton(
    color: color,
    text: finish,
    square: square,
    semantics: l10n.finishFor(finish, cornerLabel),
    onPressed: canSanction
        ? () => onChoice((action: MatchAction.submission, finish: finish))
        : null,
  );

  // Why each locked value is off, under the buttons.
  List<String> _caption(AppLocalizations l10n, List<int> values) => [
    for (final value in values)
      if (_lockOf(l10n, value) case final why?)
        l10n.lockedCaption(value, scoring.actionsWorth(value).first.label, why),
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
