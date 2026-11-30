import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../match/data/mat_board.dart';
import '../../match/data/match_view.dart';

/// The one thing the moment asks for, in words: filled to go on (Empezar, Seguir, Finalizar,
/// Siguiente combate), outlined to stop (Parar), so it also says whether the clock runs. None
/// while a tie waits for the referee or the extra time; off in review.
class MainButton extends StatelessWidget {
  const MainButton({
    super.key,
    required this.label,
    required this.filled,
    required this.onPressed,
  });

  final String Function(AppLocalizations l10n) label;
  final bool filled;
  final VoidCallback? onPressed;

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
    if (view.needsRefereeDecision || view.needsExtraTime) return null;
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
      minimumSize: const WidgetStatePropertyAll(Size(88, 56)),
      maximumSize: const WidgetStatePropertyAll(Size(180, 56)),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: AppSpacing.l),
      ),
      textStyle: WidgetStatePropertyAll(
        Theme.of(context).textTheme.titleMedium,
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

/// "…": adjust the stopped clock, cancel the match.
class MoreButton extends StatelessWidget {
  const MoreButton({
    super.key,
    required this.adjustable,
    required this.onAdjust,
    required this.onCancel,
  });

  final bool adjustable;
  final VoidCallback onAdjust;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ink = Theme.of(context).colorScheme.onSurface;
    return SizedBox(
      width: 56,
      child: PopupMenuButton<VoidCallback>(
        tooltip: l10n.stripMore,
        onSelected: (action) => action(),
        itemBuilder: (_) => [
          PopupMenuItem(
            value: onAdjust,
            enabled: adjustable,
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.timer_outlined),
              title: Text(l10n.adjustClock),
            ),
          ),
          PopupMenuItem(
            value: onCancel,
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.block),
              title: Text(l10n.cancelMatch),
            ),
          ),
        ],
        child: Container(
          height: 56,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            border: Border.all(color: ink, width: 2),
            borderRadius: BorderRadius.circular(AppRadius.m),
          ),
          child: Icon(Icons.more_horiz, color: ink),
        ),
      ),
    );
  }
}
