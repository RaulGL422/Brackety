import 'package:flutter/material.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/category_division.dart';
import '../../events/data/division_levels.dart';
import '../../events/data/sex.dart';
import 'category_division_text.dart';
import 'participant_sheet_parts.dart' show SheetCard;

/// «Divisiones» of a category: its levels, each a link to its page, and the categories they make
/// with who is enrolled in each. [onEdit] gets the level's index, or null to add one.
class CategoryLevelsCard extends StatelessWidget {
  const CategoryLevelsCard({
    super.key,
    required this.name,
    required this.ages,
    required this.levels,
    required this.leaves,
    required this.idOf,
    required this.enrolled,
    required this.onEdit,
  });

  final String name;

  /// «8-10 años», the tree's first row while the category has no name.
  final String ages;
  final List<DivisionLevel> levels;

  /// What the levels make, one list of divisions per category.
  final List<List<CategoryDivision>> leaves;

  /// The saved category of a leaf, if it already exists.
  final String? Function(List<CategoryDivision> path) idOf;
  final Map<String, int> enrolled;
  final void Function(int? index) onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SheetCard(
      title: l10n.categoryDivisionsTitle,
      children: _children(l10n, Theme.of(context)),
    );
  }

  static bool _samePrefix(
    List<CategoryDivision> path,
    List<CategoryDivision> prefix,
  ) {
    for (var i = 0; i < prefix.length; i++) {
      if (path[i] != prefix[i]) return false;
    }
    return true;
  }

  List<Widget> _children(AppLocalizations l10n, ThemeData theme) => [
    Text(l10n.levelsHint, style: theme.textTheme.bodySmall),
    for (final (i, level) in levels.indexed)
      Card(
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          leading: CircleAvatar(radius: 16, child: Text('${i + 1}')),
          title: Text(
            l10n.levelBy(_measureName(l10n, level.measure)),
            style: theme.textTheme.titleSmall,
          ),
          subtitle: Text(_levelHint(l10n, level)),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => onEdit(i),
        ),
      ),
    if (levels.length < DivisionMeasure.values.length)
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: OutlinedButton.icon(
          icon: const Icon(Icons.add),
          label: Text(l10n.levelAdd),
          onPressed: () => onEdit(null),
        ),
      ),
    if (leaves.length > 1 ||
        (leaves.isNotEmpty && leaves.first.isNotEmpty)) ...[
      Text(l10n.levelsTree, style: theme.textTheme.titleSmall),
      Card(
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: ListTile.divideTiles(
            color: theme.colorScheme.outlineVariant,
            tiles: _tree(l10n, theme),
          ).toList(),
        ),
      ),
    ],
  ];

  String _measureName(AppLocalizations l10n, DivisionMeasure m) => switch (m) {
    DivisionMeasure.sex => l10n.levelMeasureSex,
    DivisionMeasure.weight => l10n.levelMeasureWeight,
    DivisionMeasure.height => l10n.levelMeasureHeight,
  };

  String _levelHint(AppLocalizations l10n, DivisionLevel level) {
    if (level.measure == DivisionMeasure.sex) return l10n.levelSexBoth;
    String of(List<int> limits) => [
      for (final d in CategoryDivision.fromLimits(level.measure, limits))
        _className(l10n, d),
    ].join(' · ');
    if (level.perSex) {
      return [
        for (final s in Sex.values)
          '${s == Sex.female ? l10n.sexFemale : l10n.sexMale}: ${of(level.bySex[s] ?? const [])}',
      ].join(' — ');
    }
    return level.shared.isEmpty ? '—' : of(level.shared);
  }

  String _className(AppLocalizations l10n, CategoryDivision d) {
    if (d.measure == DivisionMeasure.sex) return divisionText(l10n, d);
    final unit = d.unit;
    return switch ((d.over, d.upTo)) {
      (final o?, final u?) => l10n.levelClassBetween(o, u, unit),
      (null, final u?) => l10n.levelClassUpTo(u, unit),
      (final o?, null) => l10n.levelClassOver(o, unit),
      _ => '',
    };
  }

  /// The leaves, each level indented under the one above, with who is enrolled in each.
  List<Widget> _tree(AppLocalizations l10n, ThemeData theme) {
    final made = leaves;
    int? count(List<CategoryDivision> prefix) {
      var total = 0;
      var known = false;
      for (final path in made) {
        if (path.length < prefix.length || !_samePrefix(path, prefix)) {
          continue;
        }
        if (idOf(path) case final id?) {
          known = true;
          total += enrolled[id] ?? 0;
        }
      }
      return known ? total : null;
    }

    Widget row(int depth, String label, int? n, {bool leaf = false}) =>
        Container(
          color: depth == 0 ? theme.colorScheme.surfaceContainerHighest : null,
          constraints: const BoxConstraints(minHeight: 40),
          padding: EdgeInsets.fromLTRB(14 + depth * 24, 6, 14, 6),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: depth == 0 || !leaf
                      ? theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        )
                      : theme.textTheme.bodyMedium,
                ),
              ),
              if (n != null)
                Text(
                  l10n.categoryEnrolled(n),
                  style: theme.textTheme.bodySmall,
                ),
            ],
          ),
        );

    final seen = <String>{};
    return [
      row(0, name.isEmpty ? ages : name, count(const [])),
      for (final path in made)
        for (var d = 1; d <= path.length; d++)
          if (seen.add('$d:${path.take(d).map((e) => e.toJson())}'))
            row(
              d,
              _className(l10n, path[d - 1]),
              count(path.take(d).toList()),
              leaf: d == path.length,
            ),
    ];
  }
}
