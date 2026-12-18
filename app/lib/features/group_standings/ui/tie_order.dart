import 'package:brackety_core/brackety_core.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error_codes.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../data/group_standings.dart';
import '../state/group_standings_providers.dart';

/// The tied ones, best first: dragged or moved with Up and Down (WCAG 2.5.7), then saved.
/// One of a tie: its id and the name shown.
typedef Tied = ({String id, String name});

/// The tied ones in the order chosen by hand, best first: by the mat's mat manager or by the club.
class TieOrder extends ConsumerStatefulWidget {
  const TieOrder({
    super.key,
    required this.group,
    required this.tied,
    this.onSaved,
    this.showTitle = true,
  });

  final GroupRef group;
  final List<Tied> tied;
  final VoidCallback? onSaved;

  /// False where a dialog already says it.
  final bool showTitle;

  @override
  ConsumerState<TieOrder> createState() => _TieOrderState();
}

class _TieOrderState extends ConsumerState<TieOrder> {
  late var _order = [...widget.tied];
  var _saving = false;

  void _move(int from, int to) => setState(() {
    _order = [..._order];
    _order.insert(to, _order.removeAt(from));
  });

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final toasts = Toasts.of(context);
    setState(() => _saving = true);
    try {
      await ref.read(groupStandingsRepositoryProvider).decide(widget.group, [
        for (final r in _order) r.id,
      ]);
      ref
        ..invalidate(groupStandingsProvider(widget.group))
        ..invalidate(groupResultsProvider(widget.group.eventId));
      toasts.show(l10n.standingsTieSaved, kind: ToastKind.success);
      widget.onSaved?.call();
    } on DioException catch (e) {
      toasts.show(errorMessage(l10n, e, l10n.saveError), kind: ToastKind.error);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.showTitle)
          Text(l10n.standingsTieTitle, style: text.titleMedium),
        Text(l10n.standingsTieHint, style: text.bodySmall),
        ReorderableListView(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          buildDefaultDragHandles: false,
          onReorderItem: _move,
          children: [
            for (final (i, r) in _order.indexed)
              _TiedTile(
                key: ValueKey(r.id),
                index: i,
                name: r.name,
                onUp: i == 0 ? null : () => _move(i, i - 1),
                onDown: i == _order.length - 1 ? null : () => _move(i, i + 1),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.s),
        FilledButton(
          style: FilledButton.styleFrom(
            minimumSize: const Size(0, AppSizes.touchTarget),
          ),
          onPressed: _saving ? null : _save,
          child: Text(l10n.standingsTieSave),
        ),
      ],
    );
  }
}

class _TiedTile extends StatelessWidget {
  const _TiedTile({
    super.key,
    required this.index,
    required this.name,
    required this.onUp,
    required this.onDown,
  });

  final int index;
  final String name;
  final VoidCallback? onUp;
  final VoidCallback? onDown;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text('${index + 1}. $name'),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: l10n.moveUp,
            icon: const Icon(Icons.arrow_upward),
            onPressed: onUp,
          ),
          IconButton(
            tooltip: l10n.moveDown,
            icon: const Icon(Icons.arrow_downward),
            onPressed: onDown,
          ),
          ReorderableDragStartListener(
            index: index,
            child: const Padding(
              padding: EdgeInsets.all(AppSpacing.s),
              child: Icon(Icons.drag_handle),
            ),
          ),
        ],
      ),
    );
  }
}

/// With «Combate de desempate»: adds the match between the tied ones on the group's mat.
class TiebreakMatchButton extends ConsumerStatefulWidget {
  const TiebreakMatchButton({super.key, required this.group});

  final GroupRef group;

  @override
  ConsumerState<TiebreakMatchButton> createState() =>
      _TiebreakMatchButtonState();
}

class _TiebreakMatchButtonState extends ConsumerState<TiebreakMatchButton> {
  var _saving = false;

  Future<void> _add() async {
    final l10n = AppLocalizations.of(context);
    final toasts = Toasts.of(context);
    setState(() => _saving = true);
    try {
      await ref
          .read(groupStandingsRepositoryProvider)
          .addTiebreak(widget.group);
      ref
        ..invalidate(groupStandingsProvider(widget.group))
        ..invalidate(groupResultsProvider(widget.group.eventId));
      toasts.show(l10n.tiebreakMatchAdded, kind: ToastKind.success);
    } on DioException catch (e) {
      toasts.show(errorMessage(l10n, e, l10n.saveError), kind: ToastKind.error);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => FilledButton.icon(
    style: FilledButton.styleFrom(
      minimumSize: const Size(0, AppSizes.touchTarget),
    ),
    icon: const Icon(Icons.add),
    label: Text(AppLocalizations.of(context).tiebreakMatchAdd),
    onPressed: _saving ? null : _add,
  );
}

/// What a finished group's tie for a medal waits for, and how to settle it here.
class PendingTieBlock extends StatelessWidget {
  const PendingTieBlock({
    super.key,
    required this.group,
    required this.standings,
  });

  final GroupRef group;
  final GroupStandings standings;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return switch (standings.pendingTie) {
      null => const SizedBox.shrink(),
      PendingTie.decide => TieOrder(
        group: group,
        tied: [
          for (final r in standings.tied)
            (
              id: r.competitorId,
              name: r.teamNumber == null
                  ? r.name
                  : l10n.teamName(r.teamNumber!),
            ),
        ],
      ),
      PendingTie.match => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s,
        children: [
          Text(l10n.tiebreakMatchDue),
          TiebreakMatchButton(group: group),
        ],
      ),
      PendingTie.matchRunning => Text(l10n.tiebreakMatchRunning),
    };
  }
}
