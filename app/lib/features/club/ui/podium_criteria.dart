import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/podium_rules.dart';
import 'podium_fields.dart';

/// The criteria in order, each to move up or remove, the ones left to add, and what a tie that
/// survives them all does.
class TieCriteria extends StatelessWidget {
  const TieCriteria({super.key, required this.rules, required this.onChanged});

  final PodiumRules rules;
  final ValueChanged<PodiumRules>? onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final list = rules.criteria;
    final change = onChanged;
    void set(List<TieCriterion> criteria) =>
        change?.call(rules.copyWith(criteria: criteria));
    final left = [
      for (final c in TieCriterion.values)
        if (!list.contains(c)) c,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, c) in list.indexed) ...[
          _CriterionRow(
            number: i + 1,
            name: criterionText(l10n, c),
            onUp: change == null || i == 0
                ? null
                : () => set(
                    [...list]
                      ..removeAt(i)
                      ..insert(i - 1, c),
                  ),
            onRemove: change == null || list.length == 1
                ? null
                : () => set([...list]..removeAt(i)),
          ),
          const Divider(height: 1),
        ],
        if (left.isNotEmpty)
          _AddCriterion(
            left: left,
            onAdd: change == null ? null : (c) => set([...list, c]),
          ),
        const SizedBox(height: AppSpacing.s),
        DropdownButtonFormField<TieRule>(
          menuMaxHeight: 320,
          initialValue: rules.fallback ?? TieRule.club,
          isExpanded: true,
          decoration: InputDecoration(labelText: l10n.tieStillTied),
          items: [
            for (final t in [TieRule.club, TieRule.match, TieRule.share])
              DropdownMenuItem(value: t, child: Text(tieText(l10n, t))),
          ],
          onChanged: change == null
              ? null
              : (t) => change(rules.copyWith(fallback: t)),
        ),
      ],
    );
  }
}

class _CriterionRow extends StatelessWidget {
  const _CriterionRow({
    required this.number,
    required this.name,
    required this.onUp,
    required this.onRemove,
  });

  final int number;
  final String name;
  final VoidCallback? onUp;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      children: [
        SizedBox(
          width: 28,
          child: Text(
            '$number',
            style: Theme.of(context).textTheme.titleSmall
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
        Expanded(child: Text(name)),
        IconButton(
          tooltip: l10n.criterionUp(name),
          icon: const Icon(Icons.arrow_upward),
          onPressed: onUp,
        ),
        IconButton(
          tooltip: l10n.criterionRemove(name),
          icon: const Icon(Icons.close),
          onPressed: onRemove,
        ),
      ],
    );
  }
}

/// «Añadir criterio» with the ones not in the list yet.
class _AddCriterion extends StatelessWidget {
  const _AddCriterion({required this.left, required this.onAdd});

  final List<TieCriterion> left;
  final ValueChanged<TieCriterion>? onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final add = onAdd;
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: MenuAnchor(
        menuChildren: [
          for (final c in left)
            MenuItemButton(
              onPressed: add == null ? null : () => add(c),
              child: Text(criterionText(l10n, c)),
            ),
        ],
        builder: (context, menu, _) => TextButton.icon(
          style: TextButton.styleFrom(
            minimumSize: const Size(0, AppSizes.touchTarget),
          ),
          icon: const Icon(Icons.add),
          label: Text(l10n.criterionAdd),
          onPressed: add == null
              ? null
              : () => menu.isOpen ? menu.close() : menu.open(),
        ),
      ),
    );
  }
}
