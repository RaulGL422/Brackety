import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../match/ui/mat_label.dart';
import '../data/grouping_models.dart';

/// The groups this category already has (Raul's mock A, TN-7): one short line each, with
/// «Deshacer» while none of its matches started; the one waiting for the network says so.
/// The list below keeps only who still has no group.
class DoneGroups extends StatelessWidget {
  const DoneGroups({super.key, required this.participants, this.onUndo});

  final List<CategoryParticipant> participants;

  /// Null for whoever may not change the groups.
  final void Function(CategoryParticipant member)? onUndo;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final byGroup = <int, List<CategoryParticipant>>{};
    for (final p in participants) {
      if (p.groupNumber case final n?) (byGroup[n] ??= []).add(p);
    }
    final groups = byGroup.values.toList()
      ..sort((a, b) => b.first.groupNumber!.compareTo(a.first.groupNumber!));
    final queued = participants.where((p) => p.queued && !p.isGrouped).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.xs,
      children: [
        if (queued.isNotEmpty)
          _DoneRow(
            title: l10n.draftTitle,
            names: _names(queued),
            note: l10n.doneGroupsPending,
          ),
        for (final members in groups)
          _DoneRow(
            title: l10n.participantGrouped(
              members.first.groupNumber!,
              matLabel(l10n, members.first.matNumber),
            ),
            names: _names(members),
            onUndo: onUndo == null || !members.first.canUndoGroup
                ? null
                : () => onUndo!(members.first),
            undoLabel: l10n.undoGroupNumber(members.first.groupNumber!),
          ),
      ],
    );
  }

  /// First names; the full one for a name twice in the group («Alba, Alba» said nothing).
  static String _names(List<CategoryParticipant> people) => people
      .map(
        (p) => people.where((q) => q.firstName == p.firstName).length > 1
            ? '${p.firstName} ${p.lastName}'.trim()
            : p.firstName,
      )
      .join(', ');
}

class _DoneRow extends StatelessWidget {
  const _DoneRow({
    required this.title,
    required this.names,
    this.note,
    this.onUndo,
    this.undoLabel,
  });

  final String title;
  final String names;
  final String? note;
  final VoidCallback? onUndo;
  final String? undoLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppRadius.m),
        border: Border.all(color: scheme.outline),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.only(
          start: AppSpacing.m,
          top: AppSpacing.xs,
          bottom: AppSpacing.xs,
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: text.titleSmall),
                  Text(
                    names,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            if (note != null)
              Padding(
                padding: const EdgeInsets.all(AppSpacing.s),
                child: Text(note!, style: text.labelMedium),
              ),
            if (onUndo != null)
              TextButton(
                onPressed: onUndo,
                child: Text(l10n.undo, semanticsLabel: undoLabel),
              ),
          ],
        ),
      ),
    );
  }
}

/// Nobody left without a group: say so instead of an empty list.
class AllGrouped extends StatelessWidget {
  const AllGrouped({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.l),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.s,
          children: [
            Text(
              l10n.allGroupedTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Text(l10n.allGroupedBody),
          ],
        ),
      ),
    );
  }
}
