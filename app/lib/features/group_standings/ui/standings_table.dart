import 'package:brackety_core/brackety_core.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error_codes.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../data/group_standings.dart';
import '../state/group_standings_providers.dart';

/// A group's table: place, name, and the three numbers that decide it in labelled columns
/// (wins, points, warnings), the tied ones marked. With [onTap] each row opens the student's
/// warnings and notes; [selectedId] is the one open.
class StandingsTable extends StatelessWidget {
  const StandingsTable({
    super.key,
    required this.rows,
    this.onTap,
    this.selectedId,
  });

  final List<StandingsRow> rows;
  final ValueChanged<StandingsRow>? onTap;
  final String? selectedId;

  static const _place = 56.0;
  static const _number = 36.0;
  // Room for the flag of a warning away from any match.
  static const _warnings = _number + 16;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final head = theme.textTheme.labelMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    Widget column(String short, String full, {double width = _number}) =>
        SizedBox(
          width: width,
          child: Tooltip(
            message: full,
            child: Semantics(
              label: full,
              excludeSemantics: true,
              child: Text(short, style: head, textAlign: TextAlign.end),
            ),
          ),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.xs),
          child: Row(
            children: [
              SizedBox(
                width: _place,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(l10n.standingsColPlace, style: head),
                ),
              ),
              Expanded(child: Text(l10n.standingsColName, style: head)),
              column(l10n.standingsColWins, l10n.standingsColWinsFull),
              column(l10n.standingsColPoints, l10n.standingsColPointsFull),
              column(
                l10n.standingsColWarnings,
                l10n.standingsColWarningsFull,
                width: _warnings,
              ),
            ],
          ),
        ),
        for (final (i, row) in rows.indexed) ...[
          if (i > 0) const Divider(height: 1),
          _Row(
            row: row,
            onTap: onTap == null ? null : () => onTap!(row),
            selected: row.competitorId == selectedId,
          ),
        ],
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.row, this.onTap, this.selected = false});

  final StandingsRow row;
  final VoidCallback? onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final name = row.teamNumber == null
        ? row.name
        : l10n.teamName(row.teamNumber!);
    return Semantics(
      label: [
        l10n.standingsPlace(row.position),
        name,
        l10n.standingsLine(row.wins, row.points, row.warnings),
        if (row.offMatchWarnings > 0) l10n.standingsOffMatchLegend,
        if (row.note) l10n.standingsNoteLegend,
        if (row.tied) l10n.standingsTied,
      ].join('. '),
      button: onTap != null,
      selected: selected,
      excludeSemantics: true,
      child: Material(
        color: selected
            ? BracketyColors.of(context).actionContainer
            : Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.s),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.s),
          child: _line(context, l10n, theme, name),
        ),
      ),
    );
  }

  Widget _line(
    BuildContext context,
    AppLocalizations l10n,
    ThemeData theme,
    String name,
  ) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: AppSizes.touchTarget),
    child: Row(
      children: [
        SizedBox(
          width: StandingsTable._place,
          child: Text(
            l10n.standingsPlace(row.position),
            style: theme.textTheme.titleMedium,
          ),
        ),
        Expanded(
          child: Row(
            spacing: AppSpacing.xs,
            children: [
              Flexible(
                child: Text(
                  name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyLarge,
                ),
              ),
              if (row.note)
                Icon(
                  Icons.edit_note,
                  size: 18,
                  color: BracketyColors.of(context).action,
                ),
              if (row.tied)
                Tooltip(
                  message: l10n.standingsTied,
                  child: Icon(
                    Icons.balance,
                    size: 18,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
        _Number(row.wins),
        _Number(row.points),
        _Number(
          row.warnings,
          width: StandingsTable._warnings,
          flagged: row.offMatchWarnings > 0,
        ),
      ],
    ),
  );
}

/// A figure of the table, right-aligned with even digits so the columns line up.
class _Number extends StatelessWidget {
  const _Number(
    this.value, {
    this.width = StandingsTable._number,
    this.flagged = false,
  });

  final int value;
  final double width;

  /// Some of them away from any match.
  final bool flagged;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    child: Row(
      mainAxisAlignment: MainAxisAlignment.end,
      spacing: 2,
      children: [
        if (flagged)
          Icon(Icons.flag, size: 14, color: BracketyColors.of(context).warning),
        Text(
          '$value',
          textAlign: TextAlign.end,
          style: Theme.of(context).textTheme.bodyLarge
              ?.copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
        ),
      ],
    ),
  );
}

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
