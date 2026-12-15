import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/event_test.dart';
import '../data/setup_draft.dart';
import 'category_setup_dialog.dart';
import 'setup_widgets.dart';

/// «Categorías»: only names and ages (Raul, 2026-12-12). How each competes is its tests'.
class CategoriesStep extends StatelessWidget {
  const CategoriesStep({super.key, required this.draft, required this.changed});

  final SetupDraft draft;
  final VoidCallback changed;

  static const _oldest = 120;

  String _ages(AppLocalizations l10n, SetupCategory c) => [
    c.maxAge >= _oldest
        ? l10n.setupAgesFrom(c.minAge)
        : l10n.setupAges(c.minAge, c.maxAge),
    ?c.division?.label,
  ].join(' · ');

  static int _byAgeAndClass(SetupCategory a, SetupCategory b) {
    final ages = a.minAge.compareTo(b.minAge);
    if (ages != 0) return ages;
    return (a.division?.over ?? -1).compareTo(b.division?.over ?? -1);
  }

  Future<void> _edit(BuildContext context, int? index) async {
    final current = index == null ? null : draft.categories[index];
    final edited = await showDialog<List<SetupCategory>>(
      context: context,
      builder: (_) => CategorySetupDialog(
        initial: current,
        taken: [
          for (final (i, c) in draft.categories.indexed)
            if (i != index) c,
        ],
      ),
    );
    if (edited == null) return;
    if (current == null) {
      draft.categories = [...draft.categories, ...edited]..sort(_byAgeAndClass);
    } else {
      final one = edited.single;
      _rename(current.name, one.name);
      current
        ..name = one.name
        ..minAge = one.minAge
        ..maxAge = one.maxAge
        ..division = one.division;
      draft.categories.sort(_byAgeAndClass);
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
