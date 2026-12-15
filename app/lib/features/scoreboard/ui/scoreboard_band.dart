import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../match/data/match_view.dart';
import 'board_scale.dart';

/// The band on top of Raul's design (2026-11-30): "Tapiz 1  Grupo 2 … Combate 4 de 6" and,
/// under it, the test and "prueba 2 de 3". The test's name shrinks, never gets cut: "…de pie"
/// and "…en suelo" differ only at the end.
class BandTitle extends StatelessWidget {
  const BandTitle({super.key, required this.view});

  final MatchView view;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final ink = BracketyColors.of(context).onBand;
    final k = BoardScale.of(context);
    final secondary = TextStyle(
      color: ink.withValues(alpha: 0.82),
      fontSize: 14 * k,
      fontWeight: FontWeight.w600,
    );
    final progress = view.progress;
    final test = view.test;
    final where = [
      if (view.matNumber case final mat?) l10n.bandMat(mat),
      l10n.bandGroup(view.groupNumber),
    ];
    // A phone: one short line ("Tapiz 2 · Grupo 1 · Combate 2/6"); with room, the match apart.
    final narrow = MediaQuery.sizeOf(context).width < 600;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (narrow)
          _oneLine(l10n, where, secondary)
        else
          _apart(l10n, where, secondary),
        if (test != null)
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: test,
                    style: text.headlineSmall?.copyWith(
                      color: ink,
                      fontSize: (text.headlineSmall?.fontSize ?? 24) * k,
                    ),
                  ),
                  if (progress?.test case final n? when n > 0)
                    TextSpan(
                      text: '  ${l10n.bandTestOf(n, progress!.tests!)}',
                      style: secondary,
                    ),
                ],
              ),
              maxLines: 1,
            ),
          ),
      ],
    );
  }

  // A phone: "Tapiz 2 · Grupo 1 · Combate 2/6", shrunk rather than cut.
  Widget _oneLine(AppLocalizations l10n, List<String> where, TextStyle style) {
    final progress = view.progress;
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: AlignmentDirectional.centerStart,
      child: Text(
        [
          ...where,
          if (progress != null)
            l10n.bandMatchShort(progress.match, progress.matches),
        ].join(' · '),
        style: style.copyWith(fontSize: 13),
        maxLines: 1,
      ),
    );
  }

  // With room: where on the left, "Combate 4 de 6" at the end.
  Widget _apart(AppLocalizations l10n, List<String> where, TextStyle style) {
    final progress = view.progress;
    return Row(
      children: [
        Expanded(
          child: Text(
            where.join('   '),
            style: style,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (progress != null)
          Padding(
            padding: const EdgeInsetsDirectional.only(start: AppSpacing.s),
            child: Text(
              l10n.bandMatchOf(progress.match, progress.matches),
              style: style,
            ),
          ),
      ],
    );
  }
}
