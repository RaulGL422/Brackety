import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/event_test.dart';
import '../data/setup_draft.dart';
import 'setup_widgets.dart';

/// «Categorías»: only names and ages (Raul, 2026-12-12). How each competes is its tests'.
class CategoriesStep extends StatelessWidget {
  const CategoriesStep({super.key, required this.draft, required this.changed});

  final SetupDraft draft;
  final VoidCallback changed;

  static const _oldest = 120;

  String _ages(AppLocalizations l10n, SetupCategory c) => c.maxAge >= _oldest
      ? l10n.setupAgesFrom(c.minAge)
      : l10n.setupAges(c.minAge, c.maxAge);

  Future<void> _edit(BuildContext context, int? index) async {
    final current = index == null ? null : draft.categories[index];
    final edited = await showDialog<SetupCategory>(
      context: context,
      builder: (_) => _CategoryDialog(
        initial: current,
        taken: [
          for (final (i, c) in draft.categories.indexed)
            if (i != index) c,
        ],
      ),
    );
    if (edited == null) return;
    if (current == null) {
      draft.categories = [...draft.categories, edited]
        ..sort((a, b) => a.minAge.compareTo(b.minAge));
    } else {
      _rename(current.name, edited.name);
      current
        ..name = edited.name
        ..minAge = edited.minAge
        ..maxAge = edited.maxAge;
      draft.categories.sort((a, b) => a.minAge.compareTo(b.minAge));
    }
    changed();
  }

  /// Tests, orders and medals name categories: they follow a new name.
  void _rename(String from, String to) {
    if (from == to) return;
    draft.tests = [
      for (final t in draft.tests)
        t.withPlays(t.format, [
          for (final p in t.plays ?? const <TestPlay>[])
            p.category == from ? _renamed(p, to) : p,
        ]),
    ];
    if (draft.order.containsKey(from)) {
      draft.order[to] = draft.order.remove(from)!;
    }
    final medals = draft.categoryPodiums.remove(from);
    if (medals != null) draft.categoryPodiums[to] = medals;
  }

  static TestPlay _renamed(TestPlay p, String to) => TestPlay(
    category: to,
    teamSize: p.teamSize,
    matchLength: p.matchLength,
    pointsLimit: p.pointsLimit,
    actions: p.actions,
  );

  void _remove(int index) {
    final name = draft.categories[index].name;
    draft.categories = [...draft.categories]..removeAt(index);
    draft.tests = [
      for (final t in draft.tests)
        t.withPlays(t.format, [
          for (final p in t.plays ?? const <TestPlay>[])
            if (p.category != name) p,
        ]),
    ];
    draft.order.remove(name);
    draft.categoryPodiums.remove(name);
    changed();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        StepHeading(
          title: l10n.setupCategoriesTitle,
          hint: l10n.setupCategoriesHint,
        ),
        if (draft.categories.isEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.l),
            child: Text(l10n.setupCategoriesEmpty),
          ),
        for (final (i, c) in draft.categories.indexed)
          Card(
            margin: const EdgeInsets.only(bottom: AppSpacing.s),
            child: ListTile(
              title: Text(c.name),
              subtitle: Text(_ages(l10n, c)),
              onTap: () => _edit(context, i),
              trailing: IconButton(
                tooltip: l10n.categoryRemove,
                onPressed: () => _remove(i),
                icon: const Icon(Icons.delete_outline),
              ),
            ),
          ),
        const SizedBox(height: AppSpacing.s),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: OutlinedButton.icon(
            onPressed: () => _edit(context, null),
            icon: const Icon(Icons.add),
            label: Text(l10n.categoryAdd),
          ),
        ),
      ],
    );
  }
}

/// Name and ages; «Hasta» empty is «y más».
class _CategoryDialog extends StatefulWidget {
  const _CategoryDialog({required this.initial, required this.taken});

  final SetupCategory? initial;
  final List<SetupCategory> taken;

  @override
  State<_CategoryDialog> createState() => _CategoryDialogState();
}

class _CategoryDialogState extends State<_CategoryDialog> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.initial?.name);
  late final _min = TextEditingController(
    text: widget.initial == null ? '' : '${widget.initial!.minAge}',
  );
  late final _max = TextEditingController(
    text: widget.initial == null || widget.initial!.maxAge >= 120
        ? ''
        : '${widget.initial!.maxAge}',
  );

  @override
  void dispose() {
    _name.dispose();
    _min.dispose();
    _max.dispose();
    super.dispose();
  }

  String? _check(AppLocalizations l10n) {
    final min = int.tryParse(_min.text) ?? -1;
    final max = _max.text.trim().isEmpty ? 120 : int.tryParse(_max.text) ?? -1;
    if (min < 0 || max < 0 || min > 120 || max > 120) {
      return l10n.setupAgesInvalid;
    }
    if (min > max) return l10n.errorCategoryAgesInverted;
    final name = _name.text.trim().toLowerCase();
    for (final c in widget.taken) {
      if (c.name.toLowerCase() == name) return l10n.setupCategoryNameTaken;
      if (min <= c.maxAge && max >= c.minAge) {
        return l10n.errorCategoryAgesOverlap;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final core = CoreLocalizations.of(context);
    final numbers = [FilteringTextInputFormatter.digitsOnly];
    return AlertDialog(
      title: Text(
        widget.initial == null ? l10n.categoryAdd : l10n.categoryEdit,
      ),
      content: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _name,
              autofocus: true,
              maxLength: 40,
              decoration: InputDecoration(labelText: l10n.categoryNameLabel),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? l10n.fieldRequired : null,
            ),
            Row(
              spacing: AppSpacing.m,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _min,
                    keyboardType: TextInputType.number,
                    inputFormatters: numbers,
                    decoration: InputDecoration(labelText: l10n.categoryMinAge),
                  ),
                ),
                Expanded(
                  child: TextFormField(
                    controller: _max,
                    keyboardType: TextInputType.number,
                    inputFormatters: numbers,
                    decoration: InputDecoration(
                      labelText: l10n.categoryMaxAge,
                      helperText: l10n.setupAgesNoTop,
                    ),
                  ),
                ),
              ],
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
          onPressed: () {
            if (!_form.currentState!.validate()) return;
            final problem = _check(l10n);
            if (problem != null) {
              Toasts.of(context).show(problem, kind: ToastKind.error);
              return;
            }
            Navigator.of(context).pop(
              SetupCategory(
                name: _name.text.trim(),
                minAge: int.parse(_min.text),
                maxAge: _max.text.trim().isEmpty ? 120 : int.parse(_max.text),
              ),
            );
          },
          child: Text(core.save),
        ),
      ],
    );
  }
}
