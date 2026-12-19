import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/category_division.dart';
import '../../events/data/event_category.dart';
import '../../events/data/podium_rules.dart';
import '../../events/data/settings_input.dart';
import '../../events/data/sex.dart';
import 'category_division_text.dart';
import 'category_groups_field.dart';
import 'division_fields.dart';
import 'podium_fields.dart';

/// One category as a page (docs/producto/ajustes-rediseno.md, sesión 2): who competes (name, ages,
/// divisions) and how it competes (format, tests, mats, medals). Pops the categories to save: one,
/// or several when a new one is split by sex, weight and height.
class CategoryPage extends StatefulWidget {
  const CategoryPage({
    super.key,
    this.initial,
    required this.teams,
    required this.eventPodium,
    this.format = true,
    this.taken = const [],
    this.testNames = const [],
  });

  final EventCategory? initial;

  /// The event's other categories: a clash with one shows as it is typed.
  final List<EventCategory> taken;

  /// How it competes: only in an event without tests; with them it is each test's.
  final bool format;
  final bool teams;
  final PodiumRules eventPodium;

  /// The names of the tests it plays, in order.
  final List<String> testNames;

  @override
  State<CategoryPage> createState() => _CategoryPageState();
}

class _CategoryPageState extends State<CategoryPage> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.initial?.name);
  late final _min = TextEditingController(
    text: widget.initial?.minAge.toString(),
  );
  late final _max = TextEditingController(
    text: widget.initial?.maxAge.toString(),
  );
  late var _teamSize = widget.initial?.teamSize;
  // A new category: groups of 3 to 5, always, in case some are left over (Raul, 2026-11-30).
  late var _minGroup = widget.initial?.minGroupSize ?? 3;
  late var _maxGroup = widget.initial?.maxGroupSize ?? 5;
  late var _returnLeg = widget.initial?.returnLeg ?? false;
  late var _matMode = widget.initial?.matMode ?? MatMode.own;
  late var _podium = widget.initial?.podium;
  late Sex? _sex = _level(DivisionMeasure.sex)?.sex;
  late final _weightOver = _limit(DivisionMeasure.weight, (d) => d.over);
  late final _weightUpTo = _limit(DivisionMeasure.weight, (d) => d.upTo);
  late final _heightOver = _limit(DivisionMeasure.height, (d) => d.over);
  late final _heightUpTo = _limit(DivisionMeasure.height, (d) => d.upTo);
  var _split = false;
  var _splitSex = false;
  final _weightLimits = TextEditingController();
  final _heightLimits = TextEditingController();
  late final _length = TextEditingController(
    text: switch (widget.initial?.matchLength) {
      final Duration length => formatMatchLength(length),
      null => '',
    },
  );

  CategoryDivision? _level(DivisionMeasure m) =>
      widget.initial?.divisions.where((d) => d.measure == m).firstOrNull;

  TextEditingController _limit(
    DivisionMeasure m,
    int? Function(CategoryDivision) of,
  ) => TextEditingController(
    text: switch (_level(m)) {
      final d? => of(d)?.toString(),
      null => null,
    },
  );

  @override
  void dispose() {
    for (final c in [
      _name,
      _min,
      _max,
      _length,
      _weightOver,
      _weightUpTo,
      _heightOver,
      _heightUpTo,
      _weightLimits,
      _heightLimits,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  /// The levels of the one category typed, outer first: sex, weight, height.
  List<CategoryDivision> get _levels => [
    if (_sex != null) CategoryDivision(measure: DivisionMeasure.sex, sex: _sex),
    ?classOf(DivisionMeasure.weight, _weightOver.text, _weightUpTo.text),
    ?classOf(DivisionMeasure.height, _heightOver.text, _heightUpTo.text),
  ];

  /// What the split makes, null when its limits are not whole numbers.
  List<List<CategoryDivision>>? get _splitLevels {
    final weight = parseLimits(_weightLimits.text);
    final height = parseLimits(_heightLimits.text);
    if (weight == null || height == null) return null;
    return divide(
      sexes: _splitSex ? Sex.values : const [],
      weightLimits: weight,
      heightLimits: height,
    );
  }

  List<List<CategoryDivision>>? get _made => _split ? _splitLevels : [_levels];

  String _nameOf(AppLocalizations l10n, List<CategoryDivision> levels) =>
      _split && levels.isNotEmpty
      ? '${_name.text.trim()} ${levels.map((d) => divisionText(l10n, d)).join(' ')}'
      : _name.text.trim();

  /// Why it cannot be saved as it is: a bad limit, an empty class or a clash with another category.
  String? _problem(AppLocalizations l10n) {
    final made = _made;
    if (made == null) return l10n.divisionNoLimits;
    if (!_split) {
      for (final (over, upTo, m) in [
        (_weightOver, _weightUpTo, DivisionMeasure.weight),
        (_heightOver, _heightUpTo, DivisionMeasure.height),
      ]) {
        if (over.text.isEmpty && upTo.text.isEmpty) continue;
        final d = classOf(m, over.text, upTo.text);
        if (d == null) return l10n.divisionNoLimits;
        if (d.empty) return l10n.divisionEmptyClass;
      }
    }
    final min = int.tryParse(_min.text);
    final max = int.tryParse(_max.text);
    if (min == null || max == null) return null;
    for (final levels in made) {
      for (final c in widget.taken) {
        if (categoriesClash(
          (minAge: min, maxAge: max, divisions: levels),
          (minAge: c.minAge, maxAge: c.maxAge, divisions: c.divisions),
        )) {
          return l10n.categoryClash(c.name);
        }
      }
    }
    return null;
  }

  void _submit() {
    if (!_form.currentState!.validate()) return;
    final l10n = AppLocalizations.of(context);
    if (_problem(l10n) != null) return;
    final initial = widget.initial;
    Navigator.of(context).pop([
      for (final levels in _made!)
        EventCategory(
          id: initial?.id,
          name: _nameOf(l10n, levels),
          minAge: int.parse(_min.text),
          maxAge: int.parse(_max.text),
          teamSize: _teamSize,
          minGroupSize: _minGroup,
          maxGroupSize: _maxGroup,
          returnLeg: _returnLeg,
          matchLength: _length.text.trim().isEmpty
              ? null
              : parseMatchLength(_length.text),
          testIds: initial?.testIds ?? const [],
          matMode: _matMode,
          podium: _podium,
          divisions: levels,
        ),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    String? required(String? v) =>
        v == null || v.trim().isEmpty ? l10n.fieldRequired : null;
    String? age(String? v) {
      final n = int.tryParse(v ?? '');
      return n == null || n > 120 ? l10n.fieldRequired : null;
    }

    final problem = _problem(l10n);
    final made = _made;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.initial == null ? l10n.categoryAdd : l10n.categoryEdit,
        ),
      ),
      body: Form(
        key: _form,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.l),
              children: [
                Text(l10n.categoryWho, style: theme.textTheme.titleMedium),
                const SizedBox(height: AppSpacing.m),
                TextFormField(
                  controller: _name,
                  // No counter: it would sit on the age labels just below.
                  decoration: InputDecoration(
                    labelText: l10n.categoryNameLabel,
                    counterText: '',
                  ),
                  maxLength: 40,
                  validator: required,
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: AppSpacing.m),
                Row(
                  spacing: AppSpacing.m,
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _min,
                        decoration: InputDecoration(
                          labelText: l10n.categoryMinAge,
                          suffixText: l10n.categoryAgeSuffix,
                        ),
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        validator: age,
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                    Expanded(
                      child: TextFormField(
                        controller: _max,
                        decoration: InputDecoration(
                          labelText: l10n.categoryMaxAge,
                          suffixText: l10n.categoryAgeSuffix,
                        ),
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        validator: (v) {
                          final error = age(v);
                          if (error != null) return error;
                          final min = int.tryParse(_min.text);
                          return min != null && min > int.parse(v!)
                              ? l10n.categoryAgesInvalid
                              : null;
                        },
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.l),
                Text(
                  l10n.categoryDivisionsTitle,
                  style: theme.textTheme.titleSmall,
                ),
                Text(
                  l10n.categoryDivisionsHint,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.s),
                if (widget.initial == null)
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(l10n.categorySplit),
                    subtitle: Text(l10n.categorySplitHint),
                    value: _split,
                    onChanged: (on) => setState(() => _split = on),
                  ),
                if (_split) ..._splitFields(l10n) else ..._levelFields(l10n),
                if (_split && made != null && made.length > 1)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.s),
                    child: Text(
                      '${l10n.categorySplitCount(made.length)}. '
                      '${l10n.categorySplitNames(_nameOf(l10n, made.first))}',
                    ),
                  ),
                if (problem != null) ...[
                  const SizedBox(height: AppSpacing.m),
                  Text(
                    problem,
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                ],
                const SizedBox(height: AppSpacing.xl),
                Text(l10n.categoryHow, style: theme.textTheme.titleMedium),
                const SizedBox(height: AppSpacing.s),
                ..._how(l10n),
                const SizedBox(height: AppSpacing.xl),
                FilledButton(
                  onPressed: problem == null ? _submit : null,
                  child: Text(l10n.ok),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _levelFields(AppLocalizations l10n) => [
    _Choice<Sex?>(
      label: l10n.categorySexLevel,
      value: _sex,
      options: {
        null: l10n.categorySexAll,
        Sex.female: l10n.sexFemale,
        Sex.male: l10n.sexMale,
      },
      onChanged: (s) => setState(() => _sex = s),
    ),
    const SizedBox(height: AppSpacing.m),
    Text(l10n.categoryDivisionWeightClass),
    ClassLimitsFields(
      over: _weightOver,
      upTo: _weightUpTo,
      unit: 'kg',
      onChanged: () => setState(() {}),
    ),
    const SizedBox(height: AppSpacing.m),
    Text(l10n.categoryDivisionHeightClass),
    ClassLimitsFields(
      over: _heightOver,
      upTo: _heightUpTo,
      unit: 'cm',
      onChanged: () => setState(() {}),
    ),
  ];

  List<Widget> _splitFields(AppLocalizations l10n) => [
    SwitchListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(l10n.categorySplitSex),
      value: _splitSex,
      onChanged: (on) => setState(() => _splitSex = on),
    ),
    TextFormField(
      controller: _weightLimits,
      decoration: InputDecoration(
        labelText: l10n.categorySplitWeight,
        helperText: l10n.categorySplitLimitsHint,
      ),
      onChanged: (_) => setState(() {}),
    ),
    const SizedBox(height: AppSpacing.m),
    TextFormField(
      controller: _heightLimits,
      decoration: InputDecoration(
        labelText: l10n.categorySplitHeight,
        helperText: l10n.categorySplitLimitsHint,
      ),
      onChanged: (_) => setState(() {}),
    ),
  ];

  /// «Cómo compite»: with tests, those and the medals; without them, the format and the mats too.
  List<Widget> _how(AppLocalizations l10n) => [
    if (widget.format) ...[
      _Section(
        title: l10n.categoryFormatTitle,
        children: [
          TextFormField(
            controller: _length,
            decoration: InputDecoration(
              labelText: l10n.categoryMatchLength,
              helperText: l10n.categoryMatchLengthHint,
              helperMaxLines: 3,
            ),
            keyboardType: TextInputType.datetime,
            validator: (v) =>
                v == null || v.trim().isEmpty || parseMatchLength(v) != null
                ? null
                : l10n.settingsMatchLengthInvalid,
          ),
          // A team category stays editable as one even if the option went off.
          if (widget.teams || _teamSize != null)
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.categoryByTeams),
              value: _teamSize != null,
              onChanged: (on) => setState(() => _teamSize = on ? 3 : null),
            ),
          // Teams are always of 2 or 3 (Raul, 2026-11-13): nothing to choose.
          Text(
            l10n.categoryFormatGroupsTitle,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          CategoryGroupsField(
            min: _minGroup,
            max: _maxGroup,
            returnLeg: _returnLeg,
            onChanged: (min, max, returnLeg) => setState(() {
              _minGroup = min;
              _maxGroup = max;
              _returnLeg = returnLeg;
            }),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            enabled: false,
            title: Text(l10n.categoryFormatElimination),
            trailing: Text(l10n.categoryFormatEliminationSoon),
          ),
        ],
      ),
      _Section(
        title: l10n.categoryMatsTitle,
        children: [
          _Choice<MatMode>(
            label: l10n.categoryMats,
            value: _matMode,
            options: {
              MatMode.own: l10n.categoryMatsOwn,
              MatMode.shared: l10n.categoryMatsShared,
            },
            hint:
                '${_matMode == MatMode.shared ? l10n.categoryMatsSharedHint : l10n.categoryMatsOwnHint} '
                '${l10n.categoryMatsLater}',
            onChanged: (m) => setState(() => _matMode = m),
          ),
        ],
      ),
    ] else
      _Section(
        title: l10n.categoryTestsTitle,
        children: [
          Text(
            widget.testNames.isEmpty
                ? l10n.categoryTestsNone
                : l10n.categoryTestsPlays(widget.testNames.join(', ')),
          ),
        ],
      ),
    _Section(
      title: l10n.categoryPodium,
      initiallyExpanded: _podium != null,
      children: [
        _Choice<bool>(
          label: l10n.categoryPodium,
          value: _podium != null,
          options: {
            false: l10n.categoryPodiumEvent,
            true: l10n.categoryPodiumOwn,
          },
          onChanged: (own) =>
              setState(() => _podium = own ? widget.eventPodium : null),
        ),
        if (_podium case final podium?) ...[
          const SizedBox(height: AppSpacing.m),
          PodiumFields(
            framed: false,
            value: podium,
            onChanged: (p) => setState(() => _podium = p),
          ),
        ],
      ],
    ),
  ];
}

/// A part of «Cómo compite», folded away until it is needed.
class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.children,
    this.initiallyExpanded = false,
  });

  final String title;
  final List<Widget> children;
  final bool initiallyExpanded;

  @override
  Widget build(BuildContext context) => ExpansionTile(
    tilePadding: EdgeInsets.zero,
    childrenPadding: const EdgeInsets.only(bottom: AppSpacing.m),
    expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
    initiallyExpanded: initiallyExpanded,
    title: Text(title),
    children: children,
  );
}

/// A titled choice of two, as segments; [hint] says what the chosen one does.
class _Choice<T> extends StatelessWidget {
  const _Choice({
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
    this.hint,
  });

  final String label;
  final T value;
  final Map<T, String> options;
  final ValueChanged<T> onChanged;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s,
      children: [
        Text(
          label,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        SegmentedButton<T>(
          segments: [
            for (final MapEntry(:key, :value) in options.entries)
              ButtonSegment(value: key, label: Text(value)),
          ],
          selected: {value},
          onSelectionChanged: (s) => onChanged(s.single),
        ),
        if (hint case final hint?)
          Text(
            hint,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
      ],
    );
  }
}
