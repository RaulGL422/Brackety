import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../match/data/mat_board.dart';
import '../../match/data/match_view.dart';

/// The foot's buttons: the moment's action and Deshacer, a thumb's size apart.
const footButtonHeight = 64.0;

/// The one thing the moment asks for, in words, at the bottom left (TN-6): filled to go on
/// (Empezar, Seguir, Finalizar, Siguiente combate), outlined to stop (Parar), so it also says
/// whether the clock runs. None while a tie waits for the mat manager or the extra time; off in
/// review.
class MainButton extends StatelessWidget {
  const MainButton({
    super.key,
    required this.label,
    required this.filled,
    required this.onPressed,
    this.height = footButtonHeight,
  });

  final String Function(AppLocalizations l10n) label;
  final bool filled;
  final VoidCallback? onPressed;
  final double height;

  MainButton withHeight(double height) => MainButton(
    label: label,
    filled: filled,
    onPressed: onPressed,
    height: height,
  );

  static MainButton? of(
    MatchView view,
    bool over,
    void Function(MatchAction action) onAction,
    VoidCallback onNext,
  ) {
    final off = view.review != null;
    VoidCallback? act(MatchAction a) => off ? null : () => onAction(a);
    if (view.finished) {
      return MainButton(
        label: (l10n) => l10n.nextMatch,
        filled: true,
        onPressed: onNext,
      );
    }
    if (view.needsMatManagerDecision || view.needsExtraTime) return null;
    if (over) {
      return MainButton(
        label: (l10n) => l10n.stripFinish,
        filled: true,
        onPressed: act(MatchAction.finish),
      );
    }
    if (view.running) {
      return MainButton(
        label: (l10n) => l10n.clockStop,
        filled: false,
        onPressed: act(MatchAction.stop),
      );
    }
    return MainButton(
      label: (l10n) => view.status == MatchStatus.pending
          ? l10n.clockStart
          : l10n.clockResume,
      filled: true,
      onPressed: act(MatchAction.start),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(label(AppLocalizations.of(context)), maxLines: 1),
    );
    final style = ButtonStyle(
      minimumSize: WidgetStatePropertyAll(Size(88, height)),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: AppSpacing.l),
      ),
      textStyle: WidgetStatePropertyAll(
        Theme.of(context).textTheme.titleLarge
            ?.copyWith(fontSize: height * 0.3, fontWeight: FontWeight.w700),
      ),
    );
    if (filled) {
      return FilledButton(style: style, onPressed: onPressed, child: text);
    }
    final ink = Theme.of(context).colorScheme.onSurface;
    return OutlinedButton(
      style: style.merge(
        OutlinedButton.styleFrom(
          foregroundColor: ink,
          side: BorderSide(color: ink, width: 2),
        ),
      ),
      onPressed: onPressed,
      child: text,
    );
  }
}
