import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

import '../../../core/full_screen_form.dart';
import '../../../l10n/gen/app_localizations.dart';

/// Picks some of [items] and their order: the chosen ones first, in order, dragged or moved
/// with Up and Down (WCAG 2.5.7); then the rest, unticked. The chosen list, or null when
/// cancelled.
Future<List<T>?> pickInOrder<T>(
  BuildContext context, {
  required String title,
  required List<T> items,
  required List<T> selected,
  required String Function(T item) label,
}) => showFullScreen<List<T>>(
  context,
  _OrderedPicker<T>(
    title: title,
    items: items,
    selected: selected,
    label: label,
  ),
);

class _OrderedPicker<T> extends StatefulWidget {
  const _OrderedPicker({
    required this.title,
    required this.items,
    required this.selected,
    required this.label,
  });

  final String title;
  final List<T> items;
  final List<T> selected;
  final String Function(T item) label;

  @override
  State<_OrderedPicker<T>> createState() => _OrderedPickerState<T>();
}

class _OrderedPickerState<T> extends State<_OrderedPicker<T>> {
  late final _chosen = [...widget.selected];

  List<T> get _rest => [
    for (final i in widget.items)
      if (!_chosen.contains(i)) i,
  ];

  void _move(int from, int to) => setState(() {
    final item = _chosen.removeAt(from);
    _chosen.insert(to, item);
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final core = CoreLocalizations.of(context);
    return FullScreenForm(
      title: Text(widget.title),
      content: SizedBox(
        width: 420,
        child: ListView(
          shrinkWrap: true,
          children: [
            ReorderableListView(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              buildDefaultDragHandles: false,
              onReorderItem: _move,
              children: [
                for (final (i, item) in _chosen.indexed)
                  _chosenTile(l10n, i, item),
              ],
            ),
            for (final item in _rest)
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                value: false,
                title: Text(widget.label(item)),
                onChanged: (_) => setState(() => _chosen.add(item)),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(core.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_chosen),
          child: Text(core.save),
        ),
      ],
    );
  }

  Widget _chosenTile(AppLocalizations l10n, int i, T item) => ListTile(
    key: ValueKey(item),
    contentPadding: EdgeInsets.zero,
    leading: Checkbox(
      value: true,
      semanticLabel: widget.label(item),
      onChanged: (_) => setState(() => _chosen.remove(item)),
    ),
    title: Text('${i + 1}. ${widget.label(item)}'),
    trailing: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: l10n.moveUp,
          icon: const Icon(Icons.arrow_upward),
          onPressed: i == 0 ? null : () => _move(i, i - 1),
        ),
        IconButton(
          tooltip: l10n.moveDown,
          icon: const Icon(Icons.arrow_downward),
          onPressed: i == _chosen.length - 1 ? null : () => _move(i, i + 1),
        ),
        ReorderableDragStartListener(
          index: i,
          child: const Padding(
            padding: EdgeInsets.all(AppSpacing.s),
            child: Icon(Icons.drag_handle),
          ),
        ),
      ],
    ),
  );
}
