import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/category_division.dart';
import '../../events/data/division_levels.dart';
import '../../events/data/event_category.dart';
import '../../events/data/podium_rules.dart';
import '../../events/data/settings_input.dart';
import 'category_division_text.dart';
import 'category_levels_card.dart';
import 'category_page_parts.dart';
import 'level_page.dart';
import 'participant_sheet_parts.dart' show SheetCard;

/// One band of categories as a page (docs/producto/ajustes-rediseno.md, sesión 2): the name and
/// ages, the levels it is divided in (each making its categories) and how it competes. [initial]
/// holds the categories of the band saved today, empty for a new one. Pops the categories to save:
/// those that stay keep their id and their own way of competing unless it was changed here.
class CategoryPage extends StatefulWidget {
  const CategoryPage({
    super.key,
    this.initial = const [],
    required this.teams,
    required this.eventPodium,
    this.format = true,
    this.taken = const [],
    this.testNames = const [],
    this.enrolled = const {},
    this.onRemove,
  });

  final List<EventCategory> initial;

  /// The event's other categories: a clash with one shows as it is typed.
  final List<EventCategory> taken;

  /// How it competes: only in an event without tests; with them it is each test's.
  final bool format;
  final bool teams;
  final PodiumRules eventPodium;

  /// The names of the tests it plays, in order.
  final List<String> testNames;

  /// Who is enrolled in each saved category, by id.
  final Map<String, int> enrolled;

  /// Removes the whole band from its page; null when it is new or the only one.
  final Future<bool> Function()? onRemove;

  @override
  State<CategoryPage> createState() => _CategoryPageState();
}

class _CategoryPageState extends State<CategoryPage> {
  final _form = GlobalKey<FormState>();
  EventCategory? get _first => widget.initial.firstOrNull;
  late final _name = TextEditingController(text: _first?.name);
  late final _min = TextEditingController(text: _first?.minAge.toString());
  late final _max = TextEditingController(text: _first?.maxAge.toString());
  late var _levels = levelsOf(widget.initial);
  late var _teamSize = _first?.teamSize;
  // A new category: groups of 3 to 5, always, in case some are left over (Raul, 2026-11-30).
  late var _minGroup = _first?.minGroupSize ?? 3;
  late var _maxGroup = _first?.maxGroupSize ?? 5;
  late var _returnLeg = _first?.returnLeg ?? false;
  late var _matMode = _first?.matMode ?? MatMode.own;
  late var _podium = _first?.podium;
  late final _length = TextEditingController(
    text: switch (_first?.matchLength) {
      final Duration length => formatMatchLength(length),
      null => '',
    },
  );
  var _howChanged = false;
  // The pages of «Cómo compite» redraw with what changes in them.
  final _tick = ValueNotifier(0);
  var _nameReady = false;

  @override
  void initState() {
    super.initState();
    _length.addListener(() => _howChanged = true);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // A band's name is saved with its levels on the end: the page edits the name alone.
    final first = _first;
    if (_nameReady || first == null) return;
    _nameReady = true;
    _name.text = baseNameOf(AppLocalizations.of(context), first);
  }

  @override
  void dispose() {
    for (final c in [_name, _min, _max, _length]) {
      c.dispose();
    }
    _tick.dispose();
    super.dispose();
  }

  List<DivisionLevel> get _active => [
    for (final l in _levels)
      if (!l.empty) l,
  ];

  List<List<CategoryDivision>> get _made => leavesOf(_active);

  EventCategory? _saved(List<CategoryDivision> path) => widget.initial
      .where((c) => _sameDivisions(c.divisions, path))
      .firstOrNull;

  static bool _sameDivisions(
    List<CategoryDivision> a,
    List<CategoryDivision> b,
  ) =>
      a.length == b.length &&
      [for (var i = 0; i < a.length; i++) a[i] == b[i]].every((e) => e);

  String _nameOf(AppLocalizations l10n, List<CategoryDivision> path) =>
      path.isEmpty
      ? _name.text.trim()
      : '${_name.text.trim()} ${divisionsText(l10n, path)}';

  /// Why it cannot be saved as it is: a clash with another category.
  String? _problem(AppLocalizations l10n) {
    final min = int.tryParse(_min.text);
    final max = int.tryParse(_max.text);
    if (min == null || max == null) return null;
    for (final path in _made) {
      for (final c in widget.taken) {
        if (categoriesClash(
          (minAge: min, maxAge: max, divisions: path),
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
    T pick<T>(T mine, EventCategory? from, T Function(EventCategory) of) =>
        _howChanged || from == null ? mine : of(from);
    Navigator.of(context).pop([
      for (final path in _made)
        () {
          final saved = _saved(path);
          final from = saved ?? _first;
          return EventCategory(
            id: saved?.id,
            name: _nameOf(l10n, path),
            minAge: int.parse(_min.text),
            maxAge: int.parse(_max.text),
            teamSize: pick(_teamSize, from, (c) => c.teamSize),
            minGroupSize: pick(
              _minGroup,
              from,
              (c) => c.minGroupSize ?? _minGroup,
            ),
            maxGroupSize: pick(
              _maxGroup,
              from,
              (c) => c.maxGroupSize ?? _maxGroup,
            ),
            returnLeg: pick(_returnLeg, from, (c) => c.returnLeg ?? _returnLeg),
            matchLength: pick(
              _length.text.trim().isEmpty
                  ? null
                  : parseMatchLength(_length.text),
              from,
              (c) => c.matchLength,
            ),
            testIds: saved?.testIds ?? from?.testIds ?? const [],
            matMode: pick(_matMode, from, (c) => c.matMode),
            podium: pick(_podium, from, (c) => c.podium),
            divisions: path,
          );
        }(),
    ]);
  }

  Future<void> _editLevel(int? index) async {
    final taken = {
      for (final (i, l) in _levels.indexed)
        if (i != index) l.measure,
    };
    final free = DivisionMeasure.values.where((m) => !taken.contains(m));
    if (free.isEmpty) return;
    final initial = index == null ? DivisionLevel(free.first) : _levels[index];
    final at = index ?? _levels.length;
    final sexAbove = _levels
        .take(at)
        .any((l) => l.measure == DivisionMeasure.sex);
    final edited = await Navigator.of(context).push<DivisionLevel>(
      MaterialPageRoute(
        builder: (_) => LevelPage(
          initial: initial,
          taken: taken,
          sexAbove: sexAbove,
          onRemove: index == null
              ? null
              : () => setState(() => _levels = [..._levels]..removeAt(index)),
        ),
      ),
    );
    if (edited == null || !mounted) return;
    setState(() {
      _levels = index == null
          ? [..._levels, edited]
          : ([..._levels]..[index] = edited);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final problem = _problem(l10n);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.initial.isEmpty ? l10n.categoryAdd : l10n.categoryEdit,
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
                _nameCard(l10n),
                const SizedBox(height: AppSpacing.l),
                SheetCard(
                  title: l10n.categoryAgesTitle,
                  children: [_ageFields(l10n)],
                ),
                const SizedBox(height: AppSpacing.l),
                CategoryLevelsCard(
                  name: _name.text.trim(),
                  levels: _levels,
                  leaves: _made,
                  idOf: (path) => _saved(path)?.id,
                  enrolled: widget.enrolled,
                  onEdit: _editLevel,
                ),
                if (problem != null) ...[
                  const SizedBox(height: AppSpacing.m),
                  Text(
                    problem,
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                ],
                const SizedBox(height: AppSpacing.l),
                SheetCard(title: l10n.categoryHow, children: [_how()]),
                ..._actions(l10n, problem == null),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _nameCard(AppLocalizations l10n) => SheetCard(
    children: [
      TextFormField(
        controller: _name,
        // No counter: it would sit on the age labels just below.
        decoration: InputDecoration(
          labelText: l10n.categoryNameLabel,
          counterText: '',
        ),
        maxLength: 40,
        validator: (v) =>
            v == null || v.trim().isEmpty ? l10n.fieldRequired : null,
        onChanged: (_) => setState(() {}),
      ),
    ],
  );

  List<Widget> _actions(AppLocalizations l10n, bool valid) => [
    const SizedBox(height: AppSpacing.l),
    FilledButton(
      onPressed: valid ? _submit : null,
      child: Text(CoreLocalizations.of(context).save),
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
  ];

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

  void _change(VoidCallback f) {
    setState(() {
      _howChanged = true;
      f();
    });
    _tick.value++;
  }

  void _openPart(HowPart part) => Navigator.of(context).push<void>(
    MaterialPageRoute(
      builder: (_) => HowPartPage(part: part, tick: _tick, how: _how),
    ),
  );

  CategoryHow _how() => CategoryHow(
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
    onTeams: (on) => _change(() => _teamSize = on ? 3 : null),
    onGroups: (min, max, leg) => _change(() {
      _minGroup = min;
      _maxGroup = max;
      _returnLeg = leg;
    }),
    onMats: (m) => _change(() => _matMode = m),
    onPodium: (p) => _change(() => _podium = p),
    onOpen: _openPart,
  );
}
