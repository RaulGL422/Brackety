import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../match/data/mat_board.dart';
import '../../offline/state/board_providers.dart';
import '../../rulebook/documents.dart';
import '../../rulebook/documents_ui.dart';
import '../../rulebook/rulebook_ui.dart';

/// The rulebook, where the mat manager looks first: with its word on wider windows, its icon on a
/// phone. Nothing when the club has not uploaded one.
class RulebookAction extends ConsumerWidget {
  const RulebookAction({
    super.key,
    required this.eventId,
    required this.matId,
    required this.labelled,
  });

  final String eventId;
  final String matId;
  final bool labelled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = BracketyColors.of(context);
    final hasDocuments =
        ref.watch(documentsProvider(eventId)).value?.isNotEmpty ?? false;
    if (!hasRulebooks(ref, eventId) && !hasDocuments) {
      return const SizedBox.shrink();
    }
    // The test played now on the mat: its rulebook goes first.
    final matches = ref.watch(localBoardProvider(matId)).value?.matches;
    final current =
        (matches
                    ?.where((m) => m.status == MatchStatus.inProgress)
                    .firstOrNull ??
                matches
                    ?.where((m) => m.status == MatchStatus.pending)
                    .firstOrNull)
            ?.test;
    void open() =>
        openStaffDocuments(context, ref, eventId, currentTest: current);
    if (!labelled) {
      return IconButton(
        icon: const Icon(Icons.menu_book_outlined),
        color: colors.onBand,
        tooltip: AppLocalizations.of(context).eventTabDocuments,
        onPressed: open,
      );
    }
    return TextButton.icon(
      style: TextButton.styleFrom(
        foregroundColor: colors.onBand,
        minimumSize: const Size(0, AppSizes.touchTarget),
      ),
      icon: const Icon(Icons.menu_book_outlined),
      label: Text(AppLocalizations.of(context).eventTabDocuments),
      onPressed: open,
    );
  }
}
