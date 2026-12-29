import 'package:brackety_core/brackety_core.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error_codes.dart';
import '../../../core/group_number.dart';
import '../../../core/up_button.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../auth/data/api_error.dart';
import '../../events/data/mat_overview.dart';
import '../../events/data/my_event.dart';
import '../../events/state/club_providers.dart';
import '../../events/state/events_providers.dart';
import '../../match/ui/mat_label.dart';
import '../data/grouping_models.dart';
import '../data/grouping_repository.dart';
import '../state/grouping_providers.dart';
import 'create_groups.dart';
import 'mat_list.dart';

/// «Por enviar» on its own, for whoever comes from the mats and not from the categories.
class WaitingGroupsScreen extends StatelessWidget {
  const WaitingGroupsScreen({super.key, required this.eventId});

  final String eventId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        leading: UpButton(
          label: l10n.matGroupsTitle,
          fallback: '/events/$eventId/mat-groups',
        ),
        leadingWidth: UpButton.leadingWidth(context),
        title: Text(l10n.waitingGroupsTitle),
      ),
      body: WaitingGroupsView(eventId: eventId),
    );
  }
}

/// The groups made that no mat has yet (TR-2): sent one by one or all at once, to the mat picked or
/// each to the one free first. The mat picked stays for the next ones.
class WaitingGroupsView extends ConsumerStatefulWidget {
  const WaitingGroupsView({super.key, required this.eventId});

  final String eventId;

  @override
  ConsumerState<WaitingGroupsView> createState() => _WaitingGroupsViewState();
}

class _WaitingGroupsViewState extends ConsumerState<WaitingGroupsView> {
  /// Null = automatic.
  String? _matId;
  var _busy = false;

  Future<void> _send(List<WaitingGroup> groups) async {
    final l10n = AppLocalizations.of(context);
    final toasts = Toasts.of(context);
    setState(() => _busy = true);
    try {
      final sent = await ref.read(groupingRepositoryProvider).sendGroups(
        widget.eventId,
        [for (final g in groups) g.id],
        matId: _matId,
      );
      toasts.show(
        [
          for (final g in sent)
            l10n.groupSentTo(g.number, matLabel(l10n, g.matNumber)),
        ].join('\n'),
        kind: ToastKind.success,
      );
    } on DioException catch (e) {
      final error = ApiError.from(e);
      toasts.show(
        error.noResponse
            ? l10n.sendGroupsOffline
            : errorCodeMessage(l10n, error.code) ?? l10n.sendGroupsError,
        kind: ToastKind.error,
      );
    }
    ref.invalidate(waitingGroupsProvider(widget.eventId));
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _pickMat() async {
    final picked = await showModalBottomSheet<({String? matId})>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (context) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.l,
          0,
          AppSpacing.l,
          AppSpacing.l,
        ),
        child: MatList(
          eventId: widget.eventId,
          matId: _matId,
          onChanged: (id) => Navigator.of(context).pop((matId: id)),
        ),
      ),
    );
    if (picked != null && mounted) setState(() => _matId = picked.matId);
  }

  @override
  Widget build(BuildContext context) {
    final provider = waitingGroupsProvider(widget.eventId);
    return AsyncView(
      value: ref.watch(provider),
      onRetry: () => ref.invalidate(provider),
      data: (groups) =>
          groups.isEmpty ? const _NoneWaiting() : _content(groups),
    );
  }

  Widget _list(
    List<WaitingGroup> groups,
    MatOverview? mat, {
    required bool canUndo,
  }) {
    final l10n = AppLocalizations.of(context);
    return ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.l),
      itemCount: groups.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.m),
      itemBuilder: (context, i) => _WaitingCard(
        group: groups[i],
        sendLabel: mat == null || groups[i].sharesMats
            ? l10n.sendGroup
            : l10n.sendGroupToMat(mat.number),
        onSend: _busy ? null : () => _send([groups[i]]),
        onUndo: !canUndo || _busy
            ? null
            : () => undoGroup(
                context,
                ref,
                eventId: widget.eventId,
                groupId: groups[i].id,
                number: groups[i].number,
                refresh: () =>
                    ref.invalidate(waitingGroupsProvider(widget.eventId)),
              ),
      ),
    );
  }

  Widget _wide(Widget list, Widget sendAll) {
    final l10n = AppLocalizations.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(flex: 3, child: list),
        Expanded(
          flex: 2,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.l),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.m,
              children: [
                Text(
                  l10n.sendGroupsTo,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                MatList(
                  eventId: widget.eventId,
                  matId: _matId,
                  onChanged: (id) => setState(() => _matId = id),
                ),
                sendAll,
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _content(List<WaitingGroup> groups) {
    final l10n = AppLocalizations.of(context);
    final mats = ref.watch(matsOverviewProvider(widget.eventId)).value;
    // A mat removed or disabled meanwhile falls back to automatic.
    final mat = mats
        ?.where((m) => m.id == _matId && m.disabledAt == null)
        .firstOrNull;
    if (mats != null && mat == null) _matId = null;
    final canUndo = ref
        .watch(myPermissionsProvider(widget.eventId))
        .contains(EventPermission.groups);
    final wide = WindowSize.of(context) == WindowSize.expanded;
    final list = _list(groups, mat, canUndo: canUndo);
    final sendAll = FilledButton.icon(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(AppSizes.buttonHeight),
      ),
      onPressed: _busy ? null : () => _send(groups),
      icon: const Icon(Icons.send_outlined),
      label: Text(l10n.sendAllGroups(groups.length)),
    );
    if (wide) return _wide(list, sendAll);
    return Column(
      children: [
        Expanded(child: list),
        _SendBar(
          mat: mat == null ? l10n.matAuto : l10n.matTitle(mat.number),
          onPickMat: _pickMat,
          sendAll: sendAll,
        ),
      ],
    );
  }
}

/// Under the list on a phone or tablet: where they go, a tap to change it, and all at once.
class _SendBar extends StatelessWidget {
  const _SendBar({
    required this.mat,
    required this.onPickMat,
    required this.sendAll,
  });

  final String mat;
  final VoidCallback onPickMat;
  final Widget sendAll;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surfaceContainerLowest,
      elevation: 6,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.l),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.m,
            children: [
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(AppSizes.touchTarget),
                ),
                onPressed: onPickMat,
                child: Row(
                  children: [
                    Expanded(child: Text('${l10n.sendGroupsTo} $mat')),
                    const Icon(Icons.expand_more),
                  ],
                ),
              ),
              sendAll,
            ],
          ),
        ),
      ),
    );
  }
}

/// A group to send: its number, category and everyone in it, one per line, to call them out.
class _WaitingCard extends StatelessWidget {
  const _WaitingCard({
    required this.group,
    required this.sendLabel,
    required this.onSend,
    required this.onUndo,
  });

  final WaitingGroup group;
  final String sendLabel;
  final VoidCallback? onSend;

  /// Null for whoever may not make groups.
  final VoidCallback? onUndo;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final muted = text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant);
    return Semantics(
      container: true,
      label: l10n.matGroupsGroup(group.number, group.categoryName),
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.m),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.s,
            children: [
              Row(
                spacing: AppSpacing.m,
                children: [
                  GroupNumber(number: group.number),
                  Expanded(
                    child: Text(group.categoryName, style: text.titleMedium),
                  ),
                ],
              ),
              for (final m in group.members)
                Text(m.ghost ? l10n.ghostOf(m.name) : m.name),
              if (group.sharesMats) Text(l10n.waitingSharesMats, style: muted),
              if (group.createdBy case final by?)
                Text(l10n.groupCreatedBy(by), style: muted),
              Wrap(
                alignment: WrapAlignment.end,
                spacing: AppSpacing.s,
                runSpacing: AppSpacing.s,
                children: [
                  if (onUndo != null)
                    TextButton(
                      onPressed: onUndo,
                      child: Text(
                        l10n.undo,
                        semanticsLabel: l10n.undoGroupNumber(group.number),
                      ),
                    ),
                  FilledButton.tonal(onPressed: onSend, child: Text(sendLabel)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NoneWaiting extends StatelessWidget {
  const _NoneWaiting();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          spacing: AppSpacing.s,
          children: [
            Text(
              l10n.waitingGroupsEmpty,
              style: text.titleMedium,
              textAlign: TextAlign.center,
            ),
            Text(l10n.waitingGroupsEmptyBody, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
