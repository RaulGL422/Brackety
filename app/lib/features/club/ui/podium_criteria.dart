import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/podium_rules.dart';
import 'choice_tile.dart';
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
    // Without criteria the rules say what decides straight away: a match or the club.
    final byCriteria = rules.tie == TieRule.criteria;
    final list = byCriteria ? rules.sendable.criteria : const <TieCriterion>[];
    final still = byCriteria ? rules.fallback ?? TieRule.club : rules.tie;
    final change = onChanged;
    void set(List<TieCriterion> criteria) => change?.call(
      criteria.isEmpty
          ? rules.copyWith(tie: still, criteria: criteria)
          : rules.copyWith(
              tie: TieRule.criteria,
              criteria: criteria,
              fallback: still,
            ),
    );
    final left = [
      for (final c in TieCriterion.values)
        if (!list.contains(c)) c,
    ];
    final title = Theme.of(context).textTheme.titleMedium;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s,
      children: [
        Text(l10n.tieCriteriaTitle, style: title),
        for (final (i, c) in list.indexed) ...[
          const Divider(height: 1),
          _CriterionRow(
            number: i + 1,
            name: criterionText(l10n, c),
            onUp: change == null || i == 0
                ? null
                : () => set(_moved(list, i, i - 1)),
            onDown: change == null || i == list.length - 1
                ? null
                : () => set(_moved(list, i, i + 1)),
            onRemove: change == null ? null : () => set([...list]..removeAt(i)),
          ),
        ],
        if (left.isNotEmpty)
          _AddCriterion(
            left: left,
            onAdd: change == null ? null : (c) => set([...list, c]),
          ),
        Text(l10n.tieStillTied, style: title),
        _StillTied(
          value: still,
          onChanged: change == null
              ? null
              : (t) => change(
                  byCriteria
                      ? rules.copyWith(fallback: t)
                      : rules.copyWith(tie: t),
                ),
        ),
      ],
    );
  }

  static List<TieCriterion> _moved(List<TieCriterion> list, int from, int to) =>
      [...list]
        ..removeAt(from)
        ..insert(to, list[from]);
}

/// What a tie that survives the criteria does: a match, or the club orders them.
class _StillTied extends StatelessWidget {
  const _StillTied({required this.value, required this.onChanged});

  final TieRule value;
  final ValueChanged<TieRule>? onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return RadioGroup<TieRule>(
      groupValue: value,
      onChanged: (t) => onChanged?.call(t!),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final t in [TieRule.match, TieRule.club])
            ChoiceTile<TieRule>(
              value: t,
              title: tieText(l10n, t),
              hint: tieHint(l10n, t),
              selected: value == t,
              enabled: onChanged != null,
            ),
        ],
      ),
    );
  }
}

class _CriterionRow extends StatelessWidget {
  const _CriterionRow({
    required this.number,
    required this.name,
    required this.onUp,
    required this.onDown,
    required this.onRemove,
  });

  final int number;
  final String name;
  final VoidCallback? onUp;
  final VoidCallback? onDown;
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
        IconButton.outlined(
          tooltip: l10n.criterionUp(name),
          icon: const Icon(Icons.arrow_upward),
          onPressed: onUp,
        ),
        IconButton.outlined(
          tooltip: l10n.criterionDown(name),
          icon: const Icon(Icons.arrow_downward),
          onPressed: onDown,
        ),
        IconButton.outlined(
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
        builder: (context, menu, _) => OutlinedButton(
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(0, AppSizes.touchTarget),
          ),
          onPressed: add == null
              ? null
              : () => menu.isOpen ? menu.close() : menu.open(),
          child: Text(l10n.criterionAdd),
        ),
      ),
    );
  }
}
