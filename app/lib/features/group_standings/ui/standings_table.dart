import 'package:brackety_core/brackety_core.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error_codes.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../data/group_standings.dart';
import '../state/group_standings_providers.dart';

/// A group's table: place, name, and the three numbers that decide it in labelled columns
/// (wins, points, warnings), the tied ones marked.
class StandingsTable extends StatelessWidget {
  const StandingsTable({super.key, required this.rows});

  final List<StandingsRow> rows;

  static const _place = 56.0;
  static const _number = 36.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final head = theme.textTheme.labelMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    Widget column(String short, String full) => SizedBox(
      width: _number,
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
              column(l10n.standingsColWarnings, l10n.standingsColWarningsFull),
            ],
          ),
        ),
        for (final (i, row) in rows.indexed) ...[
          if (i > 0) const Divider(height: 1),
          _Row(row: row),
        ],
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.row});

  final StandingsRow row;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final name = row.teamNumber == null
        ? row.name
        : l10n.teamName(row.teamNumber!);
    return Semantics(
      label: [
        l10n.standingsPlace(row.place),
        name,
        l10n.standingsLine(row.wins, row.points, row.warnings),
        if (row.tied) l10n.standingsTied,
      ].join('. '),
      excludeSemantics: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSizes.touchTarget),
        child: Row(
          children: [
            SizedBox(
              width: StandingsTable._place,
              child: Text(
                l10n.standingsPlace(row.place),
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
            _Number(row.warnings),
          ],
        ),
      ),
    );
  }
}

/// A figure of the table, right-aligned with even digits so the columns line up.
class _Number extends StatelessWidget {
  const _Number(this.value);

  final int value;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: StandingsTable._number,
    child: Text(
      '$value',
      textAlign: TextAlign.end,
      style: Theme.of(context).textTheme.bodyLarge
          ?.copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
    ),
  );
}

/// The tied ones, best first: dragged or moved with Up and Down (WCAG 2.5.7), then saved.
class TieOrder extends ConsumerStatefulWidget {
  const TieOrder({super.key, required this.group, required this.tied});

  final GroupRef group;
  final List<StandingsRow> tied;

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
        for (final r in _order) r.competitorId,
      ]);
      ref.invalidate(groupStandingsProvider(widget.group));
      toasts.show(l10n.standingsTieSaved, kind: ToastKind.success);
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
                key: ValueKey(r.competitorId),
                index: i,
                name: r.teamNumber == null
                    ? r.name
                    : l10n.teamName(r.teamNumber!),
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
