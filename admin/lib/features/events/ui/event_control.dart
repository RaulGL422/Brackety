import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/run_action.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../auth/data/admin_api_error.dart';
import '../data/events_api.dart';
import '../state/events_controller.dart';
import 'event_detail_view.dart';

/// The control panel's own messages for the errors the server names.
String? controlError(AppLocalizations l10n, AdminApiError error) =>
    switch (error.code) {
      'MATCH_IN_PROGRESS' => l10n.controlMatchInProgress,
      'MATCH_NOT_PENDING' => l10n.controlMatchNotPending,
      'MAT_DISABLED' => l10n.controlMatIsDisabled,
      'ORDER_CHANGED' => l10n.controlOrderChanged,
      'TEAM_SIZE' => l10n.controlTeamSize,
      'GROUP_STARTED' => l10n.controlGroupStarted,
      'SAME_FIGHTER' => l10n.controlSameFighter,
      'MATCH_IN_REVIEW' => l10n.controlMatInReview,
      'NO_OTHER_MAT' => l10n.controlNoOtherMat,
      _ => null,
    };

Future<void> _control(BuildContext context, Future<void> Function() change) {
  final l10n = AppLocalizations.of(context);
  return runAction(
    context,
    change,
    done: (_) => l10n.controlDone,
    notFound: l10n.eventChanged,
    explain: (error) => controlError(l10n, error),
  );
}

/// A mat in use (with or without a mat manager yet) other than [current]; null if cancelled.
Future<AdminMat?> _pickMat(
  BuildContext context,
  AdminEventDetail event, {
  int? current,
}) {
  final l10n = AppLocalizations.of(context);
  final mats = event.mats
      .where((m) => !m.disabled && m.number != current)
      .toList();
  return showDialog<AdminMat>(
    context: context,
    builder: (context) => SimpleDialog(
      title: Text(l10n.controlPickMat),
      children: [
        if (mats.isEmpty)
          Padding(
            padding: const EdgeInsets.all(AppSpacing.l),
            child: Text(l10n.controlNoOtherMat),
          ),
        for (final m in mats)
          SimpleDialogOption(
            onPressed: () => Navigator.pop(context, m),
            child: Text(
              l10n.controlMatOption(
                m.number,
                m.matManager ?? l10n.controlNoMatManager,
                m.plan.length,
              ),
            ),
          ),
      ],
    ),
  );
}

enum _MatchChoice { move, waiveRest }

/// On a pending match: move it to another mat (individual only), or let it start without the
/// least rest.
class MatchControlMenu extends ConsumerWidget {
  const MatchControlMenu({
    super.key,
    required this.event,
    required this.group,
    required this.match,
  });

  final AdminEventDetail event;
  final AdminGroup group;
  final AdminMatch match;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final controller = ref.read(eventDetailProvider(event.id).notifier);
    return PopupMenuButton<_MatchChoice>(
      tooltip: l10n.controlMenu,
      icon: const Icon(Icons.more_vert),
      itemBuilder: (_) => [
        if (group.matNumber != null)
          PopupMenuItem(
            value: _MatchChoice.move,
            child: Text(l10n.controlMoveMatch),
          ),
        PopupMenuItem(
          value: _MatchChoice.waiveRest,
          child: Text(l10n.controlWaiveRest),
        ),
      ],
      onSelected: (choice) async {
        switch (choice) {
          case _MatchChoice.move:
            final mat = await _pickMat(
              context,
              event,
              current: group.matNumber,
            );
            if (mat == null || !context.mounted) return;
            await _control(
              context,
              () => controller.moveMatch(match.id, mat.id),
            );
          case _MatchChoice.waiveRest:
            final sure = await showDialog<bool>(
              context: context,
              builder: (context) => AlertDialog(
                scrollable: true,
                title: Text(l10n.controlWaiveRestTitle),
                content: Text(
                  l10n.controlWaiveRestBody(
                    sideName(l10n, match.red),
                    sideName(l10n, match.blue),
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: Text(CoreLocalizations.of(context).cancel),
                  ),
                  FilledButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: Text(l10n.controlConfirm),
                  ),
                ],
              ),
            );
            if (sure != true || !context.mounted) return;
            await _control(context, () => controller.waiveRest(match.id));
        }
      },
    );
  }
}

/// On an individual group: move it with its pending matches, or reorder those.
class GroupControlButtons extends ConsumerWidget {
  const GroupControlButtons({
    super.key,
    required this.event,
    required this.group,
  });

  final AdminEventDetail event;
  final AdminGroup group;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final controller = ref.read(eventDetailProvider(event.id).notifier);
    final pending = [
      for (final m in group.matches)
        if (m.status == AdminMatchStatus.pending) m,
    ];
    return Wrap(
      spacing: AppSpacing.s,
      children: [
        TextButton.icon(
          icon: const Icon(Icons.swap_horiz),
          label: Text(l10n.controlMoveGroup),
          onPressed: () async {
            final mat = await _pickMat(
              context,
              event,
              current: group.matNumber,
            );
            if (mat == null || !context.mounted) return;
            await _control(
              context,
              () => controller.moveGroup(group.id, mat.id),
            );
          },
        ),
        if (pending.length > 1)
          TextButton.icon(
            icon: const Icon(Icons.low_priority),
            label: Text(l10n.controlReorder),
            onPressed: () async {
              final order = await showDialog<List<String>>(
                context: context,
                builder: (_) => _ReorderDialog(pending: pending),
              );
              if (order == null || !context.mounted) return;
              await _control(
                context,
                () => controller.reorder(group.id, order),
              );
            },
          ),
      ],
    );
  }
}

/// On a mat with a mat manager: put it out of use. Each individual group with pending matches goes
/// to the mat chosen for it, or the one free first; it takes no more team matches.
class DisableMatButton extends ConsumerWidget {
  const DisableMatButton({super.key, required this.event, required this.mat});

  final AdminEventDetail event;
  final AdminMat mat;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: TextButton.icon(
        icon: const Icon(Icons.block),
        label: Text(l10n.controlDisableMat),
        onPressed: () async {
          final groupMats = await showDialog<Map<String, String>>(
            context: context,
            builder: (_) => _DisableMatDialog(event: event, mat: mat),
          );
          if (groupMats == null || !context.mounted) return;
          await _control(
            context,
            () => ref
                .read(eventDetailProvider(event.id).notifier)
                .disableMat(mat.id, groupMats),
          );
        },
      ),
    );
  }
}

/// On a mat out of use: back in use with the mat manager it had.
class EnableMatButton extends ConsumerWidget {
  const EnableMatButton({super.key, required this.event, required this.mat});

  final AdminEventDetail event;
  final AdminMat mat;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: FilledButton.tonalIcon(
        icon: const Icon(Icons.play_arrow),
        label: Text(l10n.controlEnableMat),
        onPressed: () => _control(
          context,
          () => ref
              .read(eventDetailProvider(event.id).notifier)
              .enableMat(mat.id),
        ),
      ),
    );
  }
}

/// Where each individual group of [mat] with matches to play goes; pops the chosen mats
/// (group id → mat id; Automatic ones left out), or null if cancelled.
class _DisableMatDialog extends StatefulWidget {
  const _DisableMatDialog({required this.event, required this.mat});

  final AdminEventDetail event;
  final AdminMat mat;

  @override
  State<_DisableMatDialog> createState() => _DisableMatDialogState();
}

class _DisableMatDialogState extends State<_DisableMatDialog> {
  final _chosen = <String, String>{};

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final groups = [
      for (final g in widget.event.groups)
        if (g.matNumber == widget.mat.number &&
            g.matches.any((m) => m.status == AdminMatchStatus.pending))
          g,
    ];
    final mats = widget.event.mats
        .where((m) => !m.disabled && m.id != widget.mat.id)
        .toList();
    return AlertDialog(
      scrollable: true,
      title: Text(l10n.controlDisableMatTitle(widget.mat.number)),
      content: SizedBox(
        width: 480,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.m,
            children: [
              Text(l10n.controlDisableMatBody),
              if (mats.isEmpty) Text(l10n.controlNoOtherMat),
              if (mats.isNotEmpty)
                for (final g in groups)
                  DropdownButtonFormField<String?>(
                    initialValue: _chosen[g.id],
                    decoration: InputDecoration(
                      labelText: l10n.groupTitle(g.number, g.category),
                    ),
                    items: [
                      DropdownMenuItem(
                        value: null,
                        child: Text(l10n.controlMatAutomatic),
                      ),
                      for (final m in mats)
                        DropdownMenuItem(
                          value: m.id,
                          child: Text(
                            m.matManager == null
                                ? l10n.eventMatNoMatManager(m.number)
                                : l10n.eventMatManager(m.number, m.matManager!),
                          ),
                        ),
                    ],
                    onChanged: (id) => setState(
                      () => id == null
                          ? _chosen.remove(g.id)
                          : _chosen[g.id] = id,
                    ),
                  ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(CoreLocalizations.of(context).cancel),
        ),
        FilledButton(
          onPressed: mats.isEmpty
              ? null
              : () => Navigator.pop(context, _chosen),
          child: Text(l10n.controlDisableMat),
        ),
      ],
    );
  }
}

class _ReorderDialog extends StatefulWidget {
  const _ReorderDialog({required this.pending});

  final List<AdminMatch> pending;

  @override
  State<_ReorderDialog> createState() => _ReorderDialogState();
}

class _ReorderDialogState extends State<_ReorderDialog> {
  late final _order = [...widget.pending];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      scrollable: true,
      title: Text(l10n.controlReorder),
      content: SizedBox(
        width: 480,
        height: 64.0 * _order.length + 40,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.controlReorderHint),
            Expanded(
              child: ReorderableListView(
                onReorderItem: (from, to) => setState(() {
                  _order.insert(to, _order.removeAt(from));
                }),
                children: [
                  for (final (i, m) in _order.indexed)
                    ListTile(
                      key: ValueKey(m.id),
                      leading: Text('${i + 1}'),
                      title: Text(
                        '${sideName(l10n, m.red)} – ${sideName(l10n, m.blue)}',
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(CoreLocalizations.of(context).cancel),
        ),
        FilledButton(
          onPressed: () =>
              Navigator.pop(context, [for (final m in _order) m.id]),
          child: Text(CoreLocalizations.of(context).save),
        ),
      ],
    );
  }
}

/// The real teams, with a button to move one of their people to another team of the category
/// while their group has not started.
class TeamsControl extends ConsumerWidget {
  const TeamsControl({super.key, required this.event});

  final AdminEventDetail event;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final team in event.teams)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.controlTeamTitle(team.number, team.category)),
            subtitle: Text(
              [
                team.members
                    .map((m) => m.ghost ? l10n.ghostName(m.name) : m.name)
                    .join(', '),
                if (team.groupNumber != null)
                  team.groupStarted
                      ? l10n.controlTeamGroupStarted(team.groupNumber!)
                      : l10n.controlTeamInGroup(team.groupNumber!),
              ].join(' · '),
            ),
            trailing: team.groupStarted
                ? null
                : IconButton(
                    tooltip: l10n.controlMoveMember,
                    icon: const Icon(Icons.swap_horiz),
                    onPressed: () => _move(context, ref, team),
                  ),
          ),
      ],
    );
  }

  Future<void> _move(
    BuildContext context,
    WidgetRef ref,
    AdminTeam team,
  ) async {
    final l10n = AppLocalizations.of(context);
    final person = await showDialog<AdminTeamPerson>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(l10n.controlMoveMemberWho),
        children: [
          for (final m in team.members)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, m),
              child: Text(m.name),
            ),
        ],
      ),
    );
    if (person == null || !context.mounted) return;
    final to = await showDialog<AdminTeam>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(l10n.controlMoveMemberTo),
        children: [
          for (final t in event.teams)
            if (t.id != team.id &&
                t.category == team.category &&
                !t.groupStarted)
              SimpleDialogOption(
                onPressed: () => Navigator.pop(context, t),
                child: Text(
                  '${l10n.controlTeamTitle(t.number, t.category)} · '
                  '${t.members.map((m) => m.name).join(', ')}',
                ),
              ),
        ],
      ),
    );
    if (to == null || !context.mounted) return;
    await _control(
      context,
      () => ref
          .read(eventDetailProvider(event.id).notifier)
          .moveTeamMember(
            participantId: person.participantId,
            fromTeamId: team.id,
            toTeamId: to.id,
          ),
    );
  }
}
