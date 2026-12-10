import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../match/ui/mat_label.dart';

/// One member as the helper reads it out: name and club.
typedef CreatedMember = ({String name, String? club});

/// What the helper chose in the window of a new group.
enum GroupCreatedChoice { next, undo }

/// The new group, big (Raul, 2026-12-10: the small notice went unseen): its number, category, the
/// mat it goes to and who is in it. [left]: who still has no group in the category; 0 offers
/// another category instead of the next group.
Future<GroupCreatedChoice?> showGroupCreated(
  BuildContext context, {
  required int number,
  required String? category,
  required int? matNumber,
  required List<CreatedMember> members,
  required int? left,
  required bool canUndo,
}) => showDialog<GroupCreatedChoice>(
  context: context,
  builder: (context) => _GroupCreated(
    number: number,
    category: category,
    matNumber: matNumber,
    members: members,
    left: left,
    canUndo: canUndo,
  ),
);

class _GroupCreated extends StatelessWidget {
  const _GroupCreated({
    required this.number,
    required this.category,
    required this.matNumber,
    required this.members,
    required this.left,
    required this.canUndo,
  });

  final int number;
  final String? category;
  final int? matNumber;
  final List<CreatedMember> members;
  final int? left;
  final bool canUndo;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = BracketyColors.of(context);
    final done = left == 0;
    return Dialog(
      clipBehavior: Clip.antiAlias,
      insetPadding: const EdgeInsets.all(AppSpacing.l),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 500),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Header(
                number: number,
                subtitle: [
                  ?category,
                  l10n.groupCreatedPeople(members.length),
                ].join(' · '),
                background: colors.successContainer,
                ink: colors.onSuccessContainer,
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.l),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppSpacing.m,
                  children: [
                    if (matNumber != null) _MatBox(matNumber: matNumber!),
                    for (final (i, m) in members.indexed)
                      _Member(position: i + 1, member: m),
                    if (left != null)
                      Text(
                        done
                            ? l10n.groupCreatedAllDone(category ?? '')
                            : l10n.groupCreatedLeft(left!, category ?? ''),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontWeight: done ? FontWeight.w700 : null,
                        ),
                      ),
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: AppSpacing.s,
                      runSpacing: AppSpacing.s,
                      children: [
                        if (canUndo)
                          TextButton(
                            onPressed: () =>
                                Navigator.of(context)
                                    .pop(GroupCreatedChoice.undo),
                            child: Text(l10n.undo),
                          ),
                        FilledButton(
                          onPressed: () =>
                              Navigator.of(context)
                                  .pop(GroupCreatedChoice.next),
                          child: Text(
                            done
                                ? l10n.groupCreatedOtherCategory
                                : l10n.groupCreatedNext,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.number,
    required this.subtitle,
    required this.background,
    required this.ink,
  });

  final int number;
  final String subtitle;
  final Color background;
  final Color ink;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return ColoredBox(
      color: background,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.l),
        child: Row(
          spacing: AppSpacing.l,
          children: [
            ExcludeSemantics(
              child: Text(
                '$number',
                style: text.displayLarge?.copyWith(
                  color: ink,
                  fontWeight: FontWeight.w700,
                  height: 1,
                ),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      l10n.groupCreatedTitle(number),
                      style: text.headlineSmall?.copyWith(
                        color: ink,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Text(subtitle, style: text.bodyLarge?.copyWith(color: ink)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The mat, boxed: what the helper tells the group to walk to.
class _MatBox extends StatelessWidget {
  const _MatBox({required this.matNumber});

  final int matNumber;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: theme.colorScheme.onSurface, width: 2),
        borderRadius: BorderRadius.circular(AppRadius.m),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.m),
        child: Row(
          spacing: AppSpacing.m,
          children: [
            const Icon(Icons.crop_landscape, size: 28),
            Expanded(
              child: Text(
                l10n.groupCreatedGoesTo(matLabel(l10n, matNumber)),
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Member extends StatelessWidget {
  const _Member({required this.position, required this.member});

  final int position;
  final CreatedMember member;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(AppRadius.s),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.m,
          vertical: AppSpacing.s,
        ),
        child: Row(
          spacing: AppSpacing.m,
          children: [
            Text('$position', style: theme.textTheme.titleMedium),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    member.name,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (member.club case final club?)
                    Text(
                      club,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
