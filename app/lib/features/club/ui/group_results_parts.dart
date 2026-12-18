import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../group_standings/data/group_result.dart';
import '../../group_standings/ui/group_sheet.dart';

/// The open group's sheet beside the list: whose group it is, and closing it.
class GroupSidePanel extends StatelessWidget {
  const GroupSidePanel({
    super.key,
    required this.eventId,
    required this.group,
    required this.onClose,
  });

  final String eventId;
  final GroupResult group;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.l,
            AppSpacing.m,
            AppSpacing.s,
            0,
          ),
          child: Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    l10n.resultsGroupOf(
                      group.groupNumber,
                      group.categoryName ?? '',
                    ),
                    style: text.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              IconButton(
                tooltip: l10n.resultsCloseGroup,
                onPressed: onClose,
                icon: const Icon(Icons.close),
              ),
            ],
          ),
        ),
        Expanded(
          child: GroupSheet(
            key: ValueKey(group.groupId),
            group: (eventId: eventId, groupId: group.groupId),
          ),
        ),
      ],
    );
  }
}

/// Before any group: what fills this tab, and where groups are made.
class NoGroupsYet extends StatelessWidget {
  const NoGroupsYet({
    super.key,
    required this.eventId,
    required this.pad,
    required this.makesGroups,
  });

  final String eventId;
  final double pad;

  /// The club: the way to make them. A helper only waits for them.
  final bool makesGroups;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: EdgeInsets.all(pad),
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.l,
            vertical: AppSpacing.xxl,
          ),
          child: Column(
            spacing: AppSpacing.m,
            children: [
              CircleAvatar(
                radius: 36,
                backgroundColor: theme.colorScheme.surfaceContainerHighest,
                child: Icon(
                  Icons.grid_view,
                  size: 32,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              Semantics(
                header: true,
                child: Text(
                  l10n.resultsNoGroupsTitle,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: Text(
                  l10n.resultsNoGroupsBody,
                  textAlign: TextAlign.center,
                ),
              ),
              if (makesGroups)
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, AppSizes.touchTarget),
                  ),
                  icon: const Icon(Icons.grid_view),
                  label: Text(l10n.resultsNoGroupsAction),
                  onPressed: () => context.push('/events/$eventId/categories'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
