import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

import '../../../core/group_number.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../match/ui/mat_label.dart';
import '../data/grouping_models.dart';

/// The groups this category already has, apart from the list of who still has none (Raul,
/// 2026-12-08): the newest first, each with its number, its mat, who is in and whether it started;
/// «Deshacer» while none of its matches started. The one waiting for the network says so.
class DoneGroups extends StatelessWidget {
  const DoneGroups({super.key, required this.participants, this.onUndo});

  final List<CategoryParticipant> participants;

  /// Null for whoever may not change the groups.
  final void Function(CategoryParticipant member)? onUndo;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final byGroup = <int, List<CategoryParticipant>>{};
    for (final p in participants) {
      if (p.groupNumber case final n?) (byGroup[n] ??= []).add(p);
    }
    final groups = byGroup.values.toList()
      ..sort((a, b) => b.first.groupNumber!.compareTo(a.first.groupNumber!));
    final queued = participants.where((p) => p.queued && !p.isGrouped).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s,
      children: [
        if (queued.isNotEmpty)
          _DoneRow(
            title: l10n.draftTitle,
            names: _names(queued),
            state: l10n.doneGroupsPending,
          ),
        for (final members in groups)
          _DoneRow(
            number: members.first.groupNumber,
            title: groupPlace(
              l10n,
              members.first.matNumber,
              waiting: members.first.groupWaiting,
            ),
            names: _names(members),
            state: members.first.groupStarted
                ? l10n.doneGroupStarted
                : l10n.doneGroupNotStarted,
            onUndo: onUndo == null || !members.first.canUndoGroup
                ? null
                : () => onUndo!(members.first),
            undoLabel: l10n.undoGroupNumber(members.first.groupNumber!),
          ),
        if (groups.isEmpty && queued.isEmpty)
          Text(l10n.doneGroupsEmpty, style: text.bodyLarge)
        else if (onUndo != null)
          Text(
            l10n.doneGroupsNote,
            style: text.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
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
    required this.state,
    this.number,
    this.onUndo,
    this.undoLabel,
  });

  /// Null while it waits for the network.
  final int? number;
  final String title;
  final String names;
  final String state;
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
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpacing.m,
          AppSpacing.s,
          AppSpacing.xs,
          AppSpacing.s,
        ),
        child: Row(
          spacing: AppSpacing.m,
          children: [
            if (number != null) GroupNumber(number: number!),
            Expanded(
              child: Semantics(
                label: number == null ? null : l10n.draftGroup(number!),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: text.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      names,
                      style: text.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      state,
                      style: text.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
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
