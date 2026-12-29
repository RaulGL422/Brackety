import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../events/ui/blocked_event.dart';
import '../data/group_standings.dart';
import 'tie_order.dart';

/// A finished group's tie for a medal, in sight until it is settled (Raul, 2026-12-09): on top of
/// the mat manager's «Combates» and on the mat's card in the club's «Directo». A tiebreak match
/// already on the mat needs nothing, so callers leave that one out.
class TieAlert extends StatelessWidget {
  const TieAlert({
    super.key,
    required this.group,
    required this.number,
    required this.category,
    required this.pending,
    required this.tied,
  });

  final GroupRef group;
  final int number;
  final String? category;
  final PendingTie pending;

  /// Best first; they share [TiedPlace.place].
  final List<TiedPlace> tied;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = BracketyColors.of(context);
    final text = Theme.of(context).textTheme;
    final ink = colors.onWarningContainer;
    final names = tieNames(l10n, [for (final t in tied) t.name]);
    final place = tied.first.place;
    final decide = pending == PendingTie.decide;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: colors.warningContainer,
        border: Border.all(color: colors.warning, width: 2),
        borderRadius: BorderRadius.circular(AppRadius.s),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Head(text: decide ? l10n.resultsStateTie : l10n.tieAlertMatchTitle),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.m),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.s,
              children: [
                Text(
                  l10n.tieAlertPlace(
                    category == null
                        ? l10n.liveGroupNumber(number)
                        : l10n.liveGroupValue(number, category!),
                    place,
                  ),
                  style: text.titleMedium?.copyWith(color: ink),
                ),
                Text(
                  decide
                      ? l10n.tieAlertWaits(names)
                      : l10n.resultsTieMatch(names, place),
                  style: text.bodyMedium?.copyWith(color: ink),
                ),
                UnlessBlocked(
                  eventId: group.eventId,
                  child: _actionOf(context, this, decide),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Orders the tied ones in its window, or adds the tiebreak match.
Widget _actionOf(BuildContext context, TieAlert alert, bool decide) => decide
    ? FilledButton(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, AppSizes.touchTarget),
        ),
        onPressed: () => decideTie(
          context,
          group: alert.group,
          number: alert.number,
          tied: alert.tied,
        ),
        child: Text(AppLocalizations.of(context).tieAlertDecide),
      )
    : TiebreakMatchButton(group: alert.group);

/// The warning band on top: what waits, with its icon.
class _Head extends StatelessWidget {
  const _Head({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = BracketyColors.of(context);
    return ColoredBox(
      color: colors.warning,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.m,
          vertical: AppSpacing.s,
        ),
        child: Row(
          spacing: AppSpacing.s,
          children: [
            Icon(Icons.warning_amber, color: colors.warningContainer),
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  text,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: colors.warningContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One of a tie: its id, the name shown and the place they share.
typedef TiedPlace = ({String id, String name, int place});

/// The window where the tie is settled: from [TieAlert], from «Resultados» and, on its own, when
/// the group's last match ends on the mat manager's mat.
Future<void> decideTie(
  BuildContext context, {
  required GroupRef group,
  required int number,
  required List<TiedPlace> tied,
}) => showDialog<void>(
  context: context,
  builder: (dialog) {
    final l10n = AppLocalizations.of(dialog);
    final names = tieNames(l10n, [for (final t in tied) t.name]);
    // A plain Dialog: AlertDialog measures intrinsic widths, which the reorderable list has not.
    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.m,
            children: [
              Semantics(
                header: true,
                child: Text(
                  l10n.tieDialogTitle(number),
                  style: Theme.of(dialog).textTheme.headlineSmall,
                ),
              ),
              Text(l10n.resultsTieDecide(names, tied.first.place)),
              TieOrder(
                group: group,
                showTitle: false,
                tied: [for (final t in tied) (id: t.id, name: t.name)],
                onSaved: () => Navigator.of(dialog).pop(),
              ),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton(
                  style: TextButton.styleFrom(
                    minimumSize: const Size(0, AppSizes.touchTarget),
                  ),
                  onPressed: () => Navigator.of(dialog).pop(),
                  child: Text(l10n.tieDialogLater),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  },
);

/// «A, B y C».
String tieNames(AppLocalizations l10n, List<String> names) => names.length < 2
    ? names.join()
    : l10n.listTwo(names.sublist(0, names.length - 1).join(', '), names.last);

/// One of a tie as [TieAlert] shows them: a team by its number.
TiedPlace tiedPlace(
  AppLocalizations l10n,
  String id,
  String name,
  int? teamNumber,
  int position,
) => (
  id: id,
  name: teamNumber == null ? name : l10n.teamName(teamNumber),
  place: position,
);
