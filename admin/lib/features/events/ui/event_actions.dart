import 'package:brackety_core/brackety_core.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/reason_dialog.dart';
import '../../../core/run_action.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../auth/data/admin_api_error.dart';
import '../../auth/ui/admin_texts.dart';
import '../data/events_api.dart';
import '../state/events_controller.dart';
import 'change_event_dialog.dart';
import 'event_state_tag.dart';

/// The event as a whole: whether it is held or being deleted, its facts and what can be done to it,
/// apart from what cuts it short.
class EventActions extends ConsumerStatefulWidget {
  const EventActions({super.key, required this.event});

  final AdminEventDetail event;

  @override
  ConsumerState<EventActions> createState() => _EventActionsState();
}

class _EventActionsState extends ConsumerState<EventActions> {
  /// Why the last operation was refused: its title and the reason.
  (String, String)? _failure;

  AdminEventDetail get _event => widget.event;

  EventDetailController get _controller =>
      ref.read(eventDetailProvider(_event.id).notifier);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final hold = _event.hold;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.l,
      children: [
        ..._notices(l10n, scheme),
        _facts(l10n),
        if (hold.deleted)
          _Buttons([
            FilledButton.icon(
              icon: const Icon(Icons.undo),
              label: Text(l10n.eventRestore),
              onPressed: _restore,
            ),
          ])
        else ...[
          _Buttons([
            OutlinedButton.icon(
              icon: const Icon(Icons.edit_outlined),
              label: Text(l10n.eventChange),
              onPressed: _change,
            ),
            if (hold.blocked)
              FilledButton.icon(
                icon: const Icon(Icons.lock_open),
                label: Text(l10n.eventUnblock),
                onPressed: _unblock,
              )
            else
              OutlinedButton.icon(
                icon: const Icon(Icons.lock_outline),
                label: Text(l10n.eventBlock),
                onPressed: _block,
              ),
          ]),
          const Divider(height: 1),
          ..._cuts(l10n),
        ],
      ],
    );
  }

  /// How it is held, and why the last operation was refused.
  List<Widget> _notices(AppLocalizations l10n, ColorScheme scheme) {
    final hold = _event.hold;
    return [
      if (hold.deletesOn case final day?)
        EventNotice(
          icon: Icons.delete_outline,
          color: scheme.error,
          title: l10n.eventDeletedTitle(day),
          body: l10n.eventDeletedBody,
        )
      else if (hold.blockedAt case final since?)
        EventNotice(
          icon: Icons.lock_outline,
          color: BracketyColors.of(context).warning,
          title: l10n.eventBlockedTitle(since),
          body: l10n.eventBlockedBody,
        ),
      if (_failure case (final title, final why))
        EventNotice(
          icon: Icons.warning_amber,
          color: scheme.error,
          title: title,
          body: why,
        ),
    ];
  }

  Widget _facts(AppLocalizations l10n) => Column(
    spacing: AppSpacing.s,
    children: [
      _Fact(l10n.eventColumnDate, l10n.eventDate(_event.date)),
      _Fact(l10n.eventColumnOwner, _event.ownerEmail),
      _Fact(
        l10n.eventColumnEntries,
        l10n.eventEntriesInMats(_event.entries, _event.mats.length),
      ),
    ],
  );

  List<Widget> _cuts(AppLocalizations l10n) => [
    Semantics(
      header: true,
      child: Text(
        l10n.eventCuts,
        style: Theme.of(context).textTheme.titleMedium,
      ),
    ),
    _Buttons([
      if (!_event.finished)
        _cut(Icons.flag_outlined, l10n.eventForceFinish, _finish),
      _cut(
        Icons.restart_alt,
        l10n.competitionClear,
        // Teams without a group go too: they cannot be undone one by one.
        _event.groups.isEmpty && _event.teams.isEmpty ? null : _clear,
      ),
      _cut(Icons.delete_outline, l10n.eventDelete, _delete),
    ]),
  ];

  Widget _cut(IconData icon, String label, VoidCallback? onPressed) {
    final scheme = Theme.of(context).colorScheme;
    return OutlinedButton.icon(
      style: OutlinedButton.styleFrom(
        foregroundColor: scheme.error,
        side: onPressed == null
            ? null
            : BorderSide(color: scheme.error, width: 2),
      ),
      icon: Icon(icon),
      label: Text(label),
      onPressed: onPressed,
    );
  }

  Future<void> _block() async {
    final l10n = AppLocalizations.of(context);
    final reason = await askReason(
      context,
      title: l10n.eventBlockTitle(_event.name),
      body: l10n.eventBlockBody,
      confirmLabel: l10n.eventBlock,
      destructive: false,
    );
    if (reason == null) return;
    await _run(
      () => _controller.block(reason),
      done: l10n.eventBlockDone,
      failed: l10n.eventBlockFailed,
    );
  }

  Future<void> _unblock() async {
    final l10n = AppLocalizations.of(context);
    final reason = await askReason(
      context,
      title: l10n.eventUnblockTitle(_event.name),
      body: l10n.eventUnblockBody,
      confirmLabel: l10n.eventUnblock,
      destructive: false,
    );
    if (reason == null) return;
    await _run(
      () => _controller.unblock(reason),
      done: l10n.eventUnblockDone,
      failed: l10n.eventUnblockFailed,
    );
  }

  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context);
    final reason = await askReason(
      context,
      title: l10n.eventDeleteTitle(_event.name),
      body: l10n.eventDeleteBody,
      confirmLabel: l10n.eventDelete,
      typeToConfirm: _event.name,
    );
    if (reason == null) return;
    await _run(
      () => _controller.delete(reason),
      done: l10n.eventDeleteDone,
      failed: l10n.eventDeleteFailed,
    );
  }

  Future<void> _restore() async {
    final l10n = AppLocalizations.of(context);
    final reason = await askReason(
      context,
      title: l10n.eventRestoreTitle(_event.name),
      body: l10n.eventRestoreBody,
      confirmLabel: l10n.eventRestore,
      destructive: false,
    );
    if (reason == null) return;
    await _run(
      () => _controller.restore(reason),
      done: l10n.eventRestoreDone,
      failed: l10n.eventRestoreFailed,
    );
  }

  Future<void> _change() async {
    final l10n = AppLocalizations.of(context);
    final change = await askEventChange(context, _event);
    if (change == null) return;
    await _run(
      () => _controller.change(change),
      done: l10n.eventChangeDone,
      failed: l10n.eventChangeFailed,
    );
  }

  /// A refusal stays on the page, over the event it is about, until the next operation.
  Future<void> _run(
    Future<void> Function() action, {
    required String done,
    required String failed,
  }) async {
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    final toasts = Toasts.of(context);
    setState(() => _failure = null);
    try {
      await action();
      toasts.show(done);
    } on DioException catch (e) {
      final why = _why(l10n, AdminApiError.from(e));
      if (mounted && why != null) setState(() => _failure = (failed, why));
    }
  }

  static String? _why(AppLocalizations l10n, AdminApiError error) =>
      switch (error.code) {
        'PHASE_TAKEN' => l10n.eventPhaseTaken,
        'OWNER_DELETED' => l10n.eventOwnerDeleted,
        'DATE_LOCKED' => l10n.eventDateLocked,
        _ when error.status == 404 => l10n.eventChanged,
        _ when error.status == 400 => l10n.eventChangeInvalid,
        _ => actionErrorMessage(l10n, error),
      };

  Future<void> _clear() async {
    final l10n = AppLocalizations.of(context);
    final reason = await askReason(
      context,
      title: l10n.competitionClearTitle(_event.name),
      body: l10n.competitionClearBody,
      confirmLabel: l10n.competitionClear,
      typeToConfirm: _event.name,
    );
    if (reason == null || !mounted) return;
    await runAction(
      context,
      () => _controller.clearCompetition(reason),
      done: (cleared) => l10n.competitionCleared(cleared.groups, cleared.teams),
      notFound: l10n.eventChanged,
    );
  }

  /// The superadmin's way out of a phase left open; the club reopens it.
  Future<void> _finish() async {
    final l10n = AppLocalizations.of(context);
    final reason = await askReason(
      context,
      title: l10n.eventForceFinishTitle(_event.name),
      body: l10n.eventForceFinishBody,
      confirmLabel: l10n.eventForceFinish,
      typeToConfirm: _event.name,
    );
    if (reason == null || !mounted) return;
    await runAction(
      context,
      () => _controller.forceFinish(reason),
      done: (_) => l10n.eventForceFinished,
      notFound: l10n.eventChanged,
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: AppSpacing.m,
    children: [
      SizedBox(
        width: 96,
        child: Text(
          label,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ),
      Expanded(child: Text(value)),
    ],
  );
}

/// In a row; on a phone one under the other, full width.
class _Buttons extends StatelessWidget {
  const _Buttons(this.children);

  final List<Widget> children;

  @override
  Widget build(BuildContext context) =>
      WindowSize.of(context) == WindowSize.compact
      ? Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.m,
          children: children,
        )
      : Wrap(
          spacing: AppSpacing.m,
          runSpacing: AppSpacing.m,
          children: children,
        );
}
