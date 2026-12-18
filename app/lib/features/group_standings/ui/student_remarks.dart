import 'package:brackety_core/brackety_core.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/error_codes.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../data/group_remark.dart';
import '../data/group_standings.dart';
import '../state/group_remarks.dart';
import '../state/group_standings_providers.dart';
import 'student_remarks_parts.dart';

enum _Mode { card, warning, note }

/// A student of the group from «Clasificación» (Raul, 2026-12-18): their numbers, their warnings
/// and notes, and, for the club or the mat's mat manager ([canEdit]), a warning away from any
/// match (for the whole group; it counts for «fewer warnings») or a note (it changes nothing).
/// Without network they wait on the device.
class StudentRemarks extends ConsumerStatefulWidget {
  const StudentRemarks({
    super.key,
    required this.group,
    required this.competitorId,
    required this.canEdit,
    this.onClose,
  });

  final GroupRef group;
  final String competitorId;
  final bool canEdit;
  final VoidCallback? onClose;

  @override
  ConsumerState<StudentRemarks> createState() => _StudentRemarksState();
}

class _StudentRemarksState extends ConsumerState<StudentRemarks> {
  var _mode = _Mode.card;
  String? _reason;
  final _other = TextEditingController();
  final _note = TextEditingController();
  var _saving = false;
  var _failed = false;
  var _missing = false;
  var _tieChanged = false;

  @override
  void didUpdateWidget(StudentRemarks old) {
    super.didUpdateWidget(old);
    if (old.competitorId != widget.competitorId) _reset();
  }

  @override
  void dispose() {
    _other.dispose();
    _note.dispose();
    super.dispose();
  }

  void _reset() => setState(() {
    _mode = _Mode.card;
    _reason = null;
    _other.clear();
    _note.clear();
    _failed = _missing = _tieChanged = false;
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final standings = ref.watch(groupStandingsProvider(widget.group)).value;
    final row = standings?.rows
        .where((r) => r.competitorId == widget.competitorId)
        .firstOrNull;
    if (standings == null || row == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final pending = [
      for (final p in ref.watch(pendingRemarksProvider))
        if (p.groupId == widget.group.groupId &&
            p.competitorId == widget.competitorId)
          p,
    ];
    final colors = BracketyColors.of(context);
    final scheme = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.l),
      children: [
        RemarksHeader(
          place:
              '${l10n.standingsPlace(row.position)} · '
              '${l10n.bandGroup(standings.groupNumber)}',
          name: _name(l10n, row),
          onClose: widget.onClose,
        ),
        if (!widget.canEdit)
          RemarksBanner(
            title: l10n.remarksReadOnlyTitle,
            body: l10n.remarksReadOnly,
            fill: scheme.surfaceContainerHigh,
            ink: scheme.onSurface,
          ),
        if (pending.isNotEmpty)
          RemarksBanner(
            title: l10n.remarksOfflineTitle,
            body: l10n.remarksOffline,
            fill: colors.warningContainer,
            ink: colors.onWarningContainer,
          ),
        if (_tieChanged && standings.pendingTie != null)
          RemarksBanner(
            title: l10n.remarksTieTitle,
            body: l10n.remarksTieBody,
            fill: colors.warningContainer,
            ink: colors.onWarningContainer,
            action: widget.onClose == null
                ? null
                : (label: l10n.remarksDecide, onPressed: widget.onClose!),
          ),
        if (_failed)
          RemarksBanner(
            title: l10n.remarksErrorTitle,
            body: l10n.remarksError,
            fill: scheme.errorContainer,
            ink: scheme.onErrorContainer,
          ),
        ...switch (_mode) {
          _Mode.card => _card(l10n, row, pending),
          _Mode.warning => _warningForm(l10n, row),
          _Mode.note => _noteForm(l10n),
        },
      ],
    );
  }

  String _name(AppLocalizations l10n, StandingsRow row) =>
      row.teamNumber == null ? row.name : l10n.teamName(row.teamNumber!);

  List<Widget> _card(
    AppLocalizations l10n,
    StandingsRow row,
    List<PendingRemark> pending,
  ) {
    final remarks = ref.watch(groupRemarksProvider(widget.group));
    final mine = remarks.value?.of(widget.competitorId);
    final inMatch = row.warnings - row.offMatchWarnings;
    return [
      Row(
        spacing: AppSpacing.s,
        children: [
          RemarksStat(l10n.standingsColWinsFull, row.wins),
          RemarksStat(l10n.standingsColPointsFull, row.points),
          RemarksStat(
            l10n.standingsColWarningsFull,
            row.warnings,
            detail: row.warnings == 0
                ? l10n.remarksNone
                : row.offMatchWarnings == 0
                ? l10n.remarksSplitMatch(inMatch)
                : l10n.remarksSplit(inMatch, row.offMatchWarnings),
            warning: true,
          ),
        ],
      ),
      if (widget.canEdit) ...[
        const SizedBox(height: AppSpacing.l),
        Wrap(
          spacing: AppSpacing.s,
          runSpacing: AppSpacing.s,
          children: [
            FilledButton.icon(
              onPressed: () => setState(() => _mode = _Mode.warning),
              icon: const Icon(Icons.flag_outlined),
              label: Text(l10n.remarksAddWarning),
            ),
            OutlinedButton.icon(
              onPressed: () => setState(() => _mode = _Mode.note),
              icon: const Icon(Icons.edit_note),
              label: Text(l10n.remarksAddNote),
            ),
          ],
        ),
      ],
      const SizedBox(height: AppSpacing.l),
      Semantics(
        header: true,
        child: Text(
          l10n.remarksHistory,
          style: Theme.of(context).textTheme.titleSmall,
        ),
      ),
      for (final p in pending.reversed)
        RemarkTile(
          remark: GroupRemark(
            competitorId: p.competitorId,
            kind: p.kind,
            text: p.text,
          ),
          pending: true,
        ),
      if (mine == null && remarks.isLoading)
        const Padding(
          padding: EdgeInsets.all(AppSpacing.l),
          child: Center(child: CircularProgressIndicator()),
        ),
      if (mine != null && mine.isEmpty && pending.isEmpty)
        Padding(
          padding: const EdgeInsets.only(top: AppSpacing.s),
          child: Text(l10n.remarksEmpty),
        ),
      for (final r in mine ?? const <GroupRemark>[])
        RemarkTile(
          remark: r,
          onRemove: widget.canEdit && r.id != null ? () => _remove(r) : null,
        ),
    ];
  }

  List<Widget> _warningForm(AppLocalizations l10n, StandingsRow row) {
    final text = Theme.of(context).textTheme;
    final reasons = ref
        .watch(groupRemarksProvider(widget.group))
        .value
        ?.reasons;
    return [
      Text(l10n.remarksWarnTitle, style: text.titleMedium),
      Text(l10n.remarksWarnHint),
      const SizedBox(height: AppSpacing.m),
      Text(l10n.remarksReason, style: text.labelLarge),
      const SizedBox(height: AppSpacing.s),
      Wrap(
        spacing: AppSpacing.s,
        runSpacing: AppSpacing.s,
        children: [
          for (final r in reasons ?? const <String>[])
            ChoiceChip(
              label: Text(r),
              selected: _reason == r,
              onSelected: (on) => setState(() {
                _reason = on ? r : null;
                _missing = false;
              }),
            ),
        ],
      ),
      const SizedBox(height: AppSpacing.m),
      TextField(
        controller: _other,
        maxLength: 200,
        onChanged: (_) => setState(() => _missing = false),
        decoration: InputDecoration(
          labelText: l10n.remarksOtherReason,
          hintText: l10n.remarksOtherHint,
          errorText: _missing ? l10n.remarksPickReason : null,
        ),
      ),
      Text(
        l10n.remarksEffect(_name(l10n, row), row.warnings, row.warnings + 1),
      ),
      const SizedBox(height: AppSpacing.l),
      RemarkFormButtons(
        saving: _saving,
        confirm: l10n.remarksAddWarning,
        onCancel: _reset,
        onConfirm: () {
          final reason = _other.text.trim().isNotEmpty
              ? _other.text.trim()
              : _reason;
          if (reason == null) {
            setState(() => _missing = true);
            return;
          }
          _save(RemarkKind.warning, reason, _name(l10n, row));
        },
      ),
    ];
  }

  List<Widget> _noteForm(AppLocalizations l10n) => [
    Text(l10n.remarksAddNote, style: Theme.of(context).textTheme.titleMedium),
    Text(l10n.remarksNoteHint),
    const SizedBox(height: AppSpacing.m),
    TextField(
      controller: _note,
      maxLength: 200,
      minLines: 3,
      maxLines: 5,
      onChanged: (_) => setState(() => _missing = false),
      decoration: InputDecoration(
        labelText: l10n.remarksNoteLabel,
        errorText: _missing ? l10n.remarksNoteEmpty : null,
      ),
    ),
    const SizedBox(height: AppSpacing.m),
    RemarkFormButtons(
      saving: _saving,
      confirm: l10n.remarksSaveNote,
      onCancel: _reset,
      onConfirm: () {
        if (_note.text.trim().isEmpty) {
          setState(() => _missing = true);
          return;
        }
        _save(RemarkKind.note, _note.text.trim(), '');
      },
    ),
  ];

  Future<void> _save(RemarkKind kind, String text, String name) async {
    final l10n = AppLocalizations.of(context);
    final toasts = Toasts.of(context);
    final tieBefore = ref
        .read(groupStandingsProvider(widget.group))
        .value
        ?.pendingTie;
    final remark = PendingRemark(
      eventId: widget.group.eventId,
      groupId: widget.group.groupId,
      id: const Uuid().v4(),
      competitorId: widget.competitorId,
      kind: kind,
      text: text,
    );
    setState(() {
      _saving = true;
      _failed = false;
    });
    final accepted = await ref
        .read(pendingRemarksProvider.notifier)
        .add(remark);
    if (!mounted) return;
    if (!accepted) {
      setState(() {
        _saving = false;
        _failed = true;
      });
      return;
    }
    final sent = !ref
        .read(pendingRemarksProvider)
        .any((p) => p.id == remark.id);
    _reset();
    setState(() => _saving = false);
    if (kind == RemarkKind.note) {
      toasts.show(l10n.remarksNoted, kind: ToastKind.success);
      return;
    }
    toasts.show(
      l10n.remarksWarned(name),
      kind: ToastKind.success,
      action: sent
          ? (
              label: l10n.undo,
              onPressed: () => _delete(remark.id, l10n, toasts),
            )
          : null,
    );
    if (!sent) return;
    final now = await ref.read(groupStandingsProvider(widget.group).future);
    if (mounted && tieBefore == null && now.pendingTie != null) {
      setState(() => _tieChanged = true);
    }
  }

  Future<void> _remove(GroupRemark remark) async {
    final l10n = AppLocalizations.of(context);
    final toasts = Toasts.of(context);
    final ok = await confirmAction(
      context,
      body: remark.kind == RemarkKind.warning
          ? l10n.remarksRemoveWarning
          : l10n.remarksRemoveNote,
      confirmLabel: l10n.remarksRemove,
      destructive: true,
    );
    if (ok) await _delete(remark.id!, l10n, toasts);
  }

  Future<void> _delete(String id, AppLocalizations l10n, Toasts toasts) async {
    try {
      await ref
          .read(groupStandingsRepositoryProvider)
          .removeRemark(widget.group, id);
      ref
        ..invalidate(groupRemarksProvider(widget.group))
        ..invalidate(groupStandingsProvider(widget.group))
        ..invalidate(groupResultsProvider(widget.group.eventId));
      toasts.show(l10n.remarksRemoved, kind: ToastKind.success);
    } on DioException catch (e) {
      toasts.show(errorMessage(l10n, e, l10n.saveError), kind: ToastKind.error);
    }
  }
}
