import 'package:brackety_core/brackety_core.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error_codes.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../data/group_standings.dart';
import '../state/group_standings_providers.dart';

/// A group's places counting every test (Trofeo de Navidad): wins, then points, then fewer
/// warnings. A tie for first or second, once the group is over, the referee orders by hand.
/// Opened from the group's card on the mat board, by the referee and by the club.
class GroupStandingsScreen extends ConsumerWidget {
  const GroupStandingsScreen({
    super.key,
    required this.eventId,
    required this.groupId,
  });

  final String eventId;
  final String groupId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final group = (eventId: eventId, groupId: groupId);
    final provider = groupStandingsProvider(group);
    final standings = ref.watch(provider);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          standings.value == null
              ? l10n.groupStandingsAction
              : l10n.groupStandingsTitle(standings.value!.groupNumber),
        ),
      ),
      body: AsyncView(
        value: standings,
        onRetry: () => ref.invalidate(provider),
        data: (s) => Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.l),
              children: [
                if (!s.complete)
                  _Note(
                    s.tied.isEmpty
                        ? l10n.standingsProvisional
                        : l10n.standingsTieLater,
                  ),
                for (final row in s.rows) _RowTile(row: row),
                if (s.awaitsReferee) ...[
                  const SizedBox(height: AppSpacing.l),
                  _TieOrder(group: group, tied: s.tied),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.m),
    child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
  );
}

/// Place, name, and the three numbers that decide it, in words.
class _RowTile extends StatelessWidget {
  const _RowTile({required this.row});

  final StandingsRow row;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final name = row.teamNumber == null
        ? row.name
        : l10n.teamName(row.teamNumber!);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: SizedBox(
        width: 48,
        child: Text(
          l10n.standingsPlace(row.place),
          style: text.headlineSmall,
          textAlign: TextAlign.center,
        ),
      ),
      title: Text(name),
      subtitle: Text(l10n.standingsLine(row.wins, row.points, row.warnings)),
      trailing: row.tied
          ? Tooltip(
              message: l10n.standingsTied,
              child: const Icon(Icons.balance),
            )
          : null,
    );
  }
}

/// The tied ones, best first: dragged or moved with Up and Down (WCAG 2.5.7), then saved.
class _TieOrder extends ConsumerStatefulWidget {
  const _TieOrder({required this.group, required this.tied});

  final GroupRef group;
  final List<StandingsRow> tied;

  @override
  ConsumerState<_TieOrder> createState() => _TieOrderState();
}

class _TieOrderState extends ConsumerState<_TieOrder> {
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
    // Outlined: apart from the table, it is the one thing left to do.
    return Card.outlined(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.m),
        child: Column(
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
                    onDown: i == _order.length - 1
                        ? null
                        : () => _move(i, i + 1),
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
        ),
      ),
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
