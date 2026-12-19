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
import 'category_page_parts.dart';
import 'division_fields.dart';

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
    this.onRemove,
  });

  /// Removes the category from its page; null when it is new or the only one.
  final Future<bool> Function()? onRemove;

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
    final problem = _problem(l10n);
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
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.l),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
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
                    validator: (v) => v == null || v.trim().isEmpty
                        ? l10n.fieldRequired
                        : null,
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: AppSpacing.m),
                  _ageFields(l10n),
                  const SizedBox(height: AppSpacing.l),
                  ..._divisionsFields(l10n, theme),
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
                  _how(),
                  const SizedBox(height: AppSpacing.xl),
                  FilledButton(
                    onPressed: problem == null ? _submit : null,
                    child: Text(l10n.ok),
                  ),
                  if (widget.onRemove case final remove?) ...[
                    const SizedBox(height: AppSpacing.m),
                    OutlinedButton.icon(
                      icon: const Icon(Icons.delete_outline),
                      label: Text(l10n.categoryRemove),
                      onPressed: () async {
                        final navigator = Navigator.of(context);
                        if (await remove() && mounted) navigator.pop();
                      },
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _ageFields(AppLocalizations l10n) {
    String? age(String? v) {
      final n = int.tryParse(v ?? '');
      return n == null || n > 120 ? l10n.fieldRequired : null;
    }

    return Row(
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
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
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
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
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
    );
  }

  List<Widget> _divisionsFields(AppLocalizations l10n, ThemeData theme) {
    final made = _made;
    return [
      Text(l10n.categoryDivisionsTitle, style: theme.textTheme.titleSmall),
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
      if (_split)
        CategorySplitFields(
          splitSex: _splitSex,
          weight: _weightLimits,
          height: _heightLimits,
          onSex: (on) => setState(() => _splitSex = on),
          onChanged: () => setState(() {}),
        )
      else
        ..._levelFields(l10n),
      if (_split && made != null && made.length > 1)
        Padding(
          padding: const EdgeInsets.only(top: AppSpacing.s),
          child: Text(
            '${l10n.categorySplitCount(made.length)}. '
            '${l10n.categorySplitNames(_nameOf(l10n, made.first))}',
          ),
        ),
    ];
  }

  Widget _how() => CategoryHow(
    format: widget.format,
    teams: widget.teams,
    teamSize: _teamSize,
    length: _length,
    minGroup: _minGroup,
    maxGroup: _maxGroup,
    returnLeg: _returnLeg,
    matMode: _matMode,
    podium: _podium,
    eventPodium: widget.eventPodium,
    testNames: widget.testNames,
    onTeams: (on) => setState(() => _teamSize = on ? 3 : null),
    onGroups: (min, max, leg) => setState(() {
      _minGroup = min;
      _maxGroup = max;
      _returnLeg = leg;
    }),
    onMats: (m) => setState(() => _matMode = m),
    onPodium: (p) => setState(() => _podium = p),
  );

  List<Widget> _levelFields(AppLocalizations l10n) => [
    ChoiceOf<Sex?>(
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
}
