import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/category_division.dart';
import '../../events/data/division_levels.dart';
import '../../events/data/event_category.dart';
import '../../events/data/event_test.dart';
import '../../events/data/podium_rules.dart';
import '../../events/data/settings_input.dart';
import 'category_cards.dart';
import 'category_division_text.dart';
import 'category_levels_card.dart';
import 'category_page_parts.dart';
import 'level_page.dart';
import 'participant_sheet_parts.dart' show SheetCard;
import 'settings_style.dart';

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
    this.tests = const [],
    this.variants = const [],
    this.onVariant,
    this.eventDate,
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

  /// The event's tests: it picks which it plays, and in what order.
  final List<EventTest> tests;
  final List<EventTest> variants;

  /// Edits the saved category's own variant of a test and returns the tests it now plays; null
  /// if nothing changed. Only for a saved category without divisions.
  final Future<List<String>?> Function(String testId)? onVariant;

  /// For who enters by age.
  final DateTime? eventDate;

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
  late var _minAge = _first?.minAge ?? 8;
  late var _maxAge = _first?.maxAge ?? 10;
  late var _levels = levelsOf(widget.initial);
  late var _teamSize = _first?.teamSize;
  late var _testIds = _first?.testIds ?? const <String>[];

  /// The tests as the server left them after a variant: saved over the leaf's old ones.
  List<String>? _variantIds;
  // A new category: groups of 3 to 5, always, in case some are left over (Raul, 2026-11-30).
  late var _minGroup = _first?.minGroupSize ?? 3;
  late var _maxGroup = _first?.maxGroupSize ?? 5;
  late var _returnLeg = _first?.returnLeg ?? false;
  late var _matMode = _first?.matMode ?? MatMode.own;
  late var _podium = _first?.podium;
  late var _ownFormat = _minGroup != 3 || _maxGroup != 5 || _returnLeg;
  late var _ownMedals = switch (_podium) {
    final p? =>
      p.firsts != widget.eventPodium.firsts ||
          p.seconds != widget.eventPodium.seconds ||
          p.thirds != widget.eventPodium.thirds,
    null => false,
  };
  late var _ownTies = switch (_podium) {
    final p? =>
      p.tie != widget.eventPodium.tie ||
          p.fallback != widget.eventPodium.fallback ||
          !listEquals(p.criteria, widget.eventPodium.criteria),
    null => false,
  };
  late final _length = TextEditingController(
    text: switch (_first?.matchLength) {
      final Duration length => formatMatchLength(length),
      null => '',
    },
  );
  // The pages of «Cómo compite» redraw with what changes in them.
  final _tick = ValueNotifier(0);
  var _nameReady = false;

  @override
  void initState() {
    super.initState();
    _length.addListener(() => _change(() {}));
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
    for (final c in [_name, _length]) {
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

  EventCategory? _saved(List<CategoryDivision> path) =>
      widget.initial.where((c) => listEquals(c.divisions, path)).firstOrNull;

  String _nameOf(AppLocalizations l10n, List<CategoryDivision> path) =>
      path.isEmpty
      ? _name.text.trim()
      : '${_name.text.trim()} ${nameSuffix(l10n, path)}';

  /// Why it cannot be saved as it is: a clash with another category.
  String? _problem(AppLocalizations l10n) {
    // Its field is on another page: said here, or it would be saved as none.
    if (_length.text.trim().isNotEmpty &&
        parseMatchLength(_length.text) == null) {
      return l10n.settingsMatchLengthInvalid;
    }
    for (final path in _made) {
      for (final c in widget.taken) {
        if (categoriesClash(
          (minAge: _minAge, maxAge: _maxAge, divisions: path),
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
    Navigator.of(context).pop([for (final path in _made) _leaf(l10n, path)]);
  }

  /// A way of competing left as the band showed it stays each category's own.
  EventCategory _leaf(AppLocalizations l10n, List<CategoryDivision> path) {
    final saved = _saved(path);
    final first = _first;
    T pick<T>(T mine, T Function(EventCategory) of) =>
        saved == null || first == null || mine != of(first) ? mine : of(saved);
    return EventCategory(
      id: saved?.id,
      name: _nameOf(l10n, path),
      minAge: _minAge,
      maxAge: _maxAge,
      teamSize: pick(_teamSize, (c) => c.teamSize),
      minGroupSize: pick(_minGroup, (c) => c.minGroupSize ?? 3),
      maxGroupSize: pick(_maxGroup, (c) => c.maxGroupSize ?? 5),
      returnLeg: pick(_returnLeg, (c) => c.returnLeg ?? false),
      matchLength: pick(
        _length.text.trim().isEmpty ? null : parseMatchLength(_length.text),
        (c) => c.matchLength,
      ),
      testIds: _testsOf(saved, pick(_testIds, (c) => c.testIds)),
      matMode: pick(_matMode, (c) => c.matMode),
      podium: pick(_ownMedals || _ownTies ? _podium : null, (c) => c.podium),
      divisions: path,
    );
  }

  /// The page's tests for one leaf: each with that leaf's own variant, never another's.
  List<String> _testsOf(EventCategory? leaf, List<String> ids) => [
    for (final id in ids)
      (_variantIds ?? leaf?.testIds)
              ?.where(
                (mine) =>
                    baseTestId(mine, widget.variants) ==
                    baseTestId(id, widget.variants),
              )
              .firstOrNull ??
          baseTestId(id, widget.variants),
  ];

  Future<void> _editVariant(String testId) async {
    final ids = await widget.onVariant!(testId);
    if (ids == null || !mounted) return;
    _change(() {
      _testIds = ids;
      _variantIds = ids;
    });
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
    final added = widget.initial.isEmpty;
    return Form(
      key: _form,
      child: SettingsPage(
        title: added ? l10n.categoryAdd : _name.text.trim(),
        trail: settingsTrail(l10n.clubSettings, [
          l10n.settingsGroupEvent,
          l10n.categoriesTitle,
        ]),
        about: l10n.categoryPageAbout,
        children: [
          CategoryNameCard(controller: _name, onChanged: () => setState(() {})),
          const SizedBox(height: AppSpacing.l),
          CategoryAgesCard(
            min: _minAge,
            max: _maxAge,
            eventDate: widget.eventDate,
            onChanged: (min, max) => setState(() {
              _minAge = min;
              _maxAge = max;
            }),
          ),
          const SizedBox(height: AppSpacing.l),
          CategoryLevelsCard(
            name: _name.text.trim(),
            ages: l10n.categoryAges(_minAge, _maxAge),
            levels: _levels,
            leaves: _made,
            idOf: (path) => _saved(path)?.id,
            enrolled: widget.enrolled,
            onEdit: _editLevel,
          ),
          if (problem != null) ...[
            const SizedBox(height: AppSpacing.m),
            Text(problem, style: TextStyle(color: theme.colorScheme.error)),
          ],
          const SizedBox(height: AppSpacing.l),
          SheetCard(title: l10n.categoryHow, children: [_how()]),
          const SizedBox(height: AppSpacing.l),
          CategoryActions(
            onSave: problem == null ? _submit : null,
            onRemove: widget.onRemove,
          ),
        ],
      ),
    );
  }

  void _change(VoidCallback f) {
    setState(() {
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
    name: _name.text.trim(),
    withoutTests: widget.format,
    teams: widget.teams,
    teamSize: _teamSize,
    length: _length,
    tests: widget.tests,
    variants: widget.variants,
    testIds: _testIds,
    onVariant:
        widget.onVariant != null &&
            widget.initial.length == 1 &&
            _made.length == 1 &&
            _made.single.isEmpty
        ? _editVariant
        : null,
    ownFormat: _ownFormat,
    minGroup: _minGroup,
    maxGroup: _maxGroup,
    returnLeg: _returnLeg,
    matMode: _matMode,
    podium: _podium,
    ownMedals: _ownMedals,
    ownTies: _ownTies,
    eventPodium: widget.eventPodium,
    onTeams: (on) => _change(() => _teamSize = on ? 3 : null),
    onTests: (ids) => _change(() => _testIds = ids),
    onOwnFormat: (own) => _change(() {
      _ownFormat = own;
      if (!own) {
        _minGroup = 3;
        _maxGroup = 5;
        _returnLeg = false;
      }
    }),
    onGroups: (min, max, leg) => _change(() {
      _minGroup = min;
      _maxGroup = max;
      _returnLeg = leg;
    }),
    onMats: (m) => _change(() => _matMode = m),
    onOwnMedals: (own) => _change(() {
      _ownMedals = own;
      _podium ??= widget.eventPodium;
      final event = widget.eventPodium;
      if (!own) {
        _podium = _podium!.copyWith(
          firsts: event.firsts,
          seconds: event.seconds,
          thirds: event.thirds,
        );
      }
    }),
    onOwnTies: (own) => _change(() {
      _ownTies = own;
      _podium ??= widget.eventPodium;
      final event = widget.eventPodium;
      if (!own) {
        _podium = _podium!.copyWith(
          tie: event.tie,
          criteria: event.criteria,
          fallback: event.fallback,
        );
      }
    }),
    onPodium: (p) => _change(() => _podium = p),
    onOpen: _openPart,
  );
}
