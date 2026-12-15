import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../match/data/mat_board.dart';
import '../../match/data/match_view.dart';
import '../../match/ui/fighter_text.dart';
import '../../match/ui/mat_label.dart';
import '../../offline/state/board_providers.dart';

/// Another match started on this mat: a band to go to it (never a jump on its own: someone may be
/// reading this one). Finished with none started yet: it says it waits for the next one.
class NewMatchBand extends ConsumerStatefulWidget {
  const NewMatchBand({super.key, required this.view});

  final MatchView view;

  @override
  ConsumerState<NewMatchBand> createState() => _NewMatchBandState();
}

class _NewMatchBandState extends ConsumerState<NewMatchBand> {
  /// The new match the viewer chose to stay away from.
  String? _stayed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final view = widget.view;
    final matId = view.matId;
    if (matId == null) return const SizedBox.shrink();
    // Who may not see the mat's board just gets no band.
    final board = ref.watch(matBoardProvider(matId)).value;
    if (board == null) return const SizedBox.shrink();
    final other = board.matches
        .where((m) => m.status == MatchStatus.inProgress && m.id != view.id)
        .firstOrNull;
    final mat = matLabel(l10n, view.matNumber);
    if (other == null || other.id == _stayed) {
      return !view.finished || other != null
          ? const SizedBox.shrink()
          : Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.l,
                AppSpacing.l,
                AppSpacing.l,
                0,
              ),
              child: Text(l10n.watchWaitingNext(mat), style: text.bodyLarge),
            );
    }
    return _Band(
      mat: mat,
      other: other,
      onStay: () => setState(() => _stayed = other.id),
    );
  }
}

class _Band extends StatelessWidget {
  const _Band({required this.mat, required this.other, required this.onStay});

  final String mat;
  final BoardMatch other;
  final VoidCallback onStay;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = BracketyColors.of(context);
    final ink = TextStyle(color: colors.onWarningContainer);
    return Semantics(
      liveRegion: true,
      child: ColoredBox(
        color: colors.warningContainer,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.l),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.s,
            children: [
              Text(l10n.watchNewMatch(mat), style: text.titleLarge?.merge(ink)),
              Text(
                l10n.watchNewMatchWho(
                  other.groupNumber,
                  other.red.title(l10n),
                  other.blue.title(l10n),
                ),
                style: text.bodyLarge?.merge(ink),
              ),
              Wrap(
                spacing: AppSpacing.s,
                runSpacing: AppSpacing.s,
                children: [
                  FilledButton(
                    onPressed: () =>
                        context.pushReplacement('/club/matches/${other.id}'),
                    child: Text(l10n.watchNewMatchOpen),
                  ),
                  TextButton(
                    style: TextButton.styleFrom(
                      foregroundColor: colors.onWarningContainer,
                    ),
                    onPressed: onStay,
                    child: Text(l10n.watchStayHere),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
