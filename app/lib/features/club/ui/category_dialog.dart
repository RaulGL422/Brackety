import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/more_options.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/category_division.dart';
import '../../events/data/event_category.dart';
import '../../events/data/podium_rules.dart';
import '../../events/data/settings_input.dart';
import 'category_groups_field.dart';
import 'division_fields.dart';
import 'podium_fields.dart';

class CategoryDialog extends StatefulWidget {
  const CategoryDialog({
    super.key,
    this.initial,
    required this.teams,
    required this.eventPodium,
    this.format = true,
    this.taken = const [],
  });

  final EventCategory? initial;

  /// The event's other categories: a clash with one shows as it is typed.
  final List<EventCategory> taken;

  /// How it competes: only in an event without tests; with them it is each test's.
  final bool format;
  final bool teams;
  final PodiumRules eventPodium;

  @override
  State<CategoryDialog> createState() => _CategoryDialogState();
}

class _CategoryDialogState extends State<CategoryDialog> {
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
  late var _measure = widget.initial?.division?.measure;
  late final _over = TextEditingController(
    text: widget.initial?.division?.over?.toString(),
  );
  late final _upTo = TextEditingController(
    text: widget.initial?.division?.upTo?.toString(),
  );
  late final _length = TextEditingController(
    text: switch (widget.initial?.matchLength) {
      final Duration length => formatMatchLength(length),
      null => '',
    },
  );

  @override
  void dispose() {
    _name.dispose();
    _min.dispose();
    _max.dispose();
    _length.dispose();
    _over.dispose();
    _upTo.dispose();
    super.dispose();
  }

  CategoryDivision? get _division => classOf(_measure, _over.text, _upTo.text);

  /// Why it cannot be saved as it is: its class or a clash with another category.
  String? _problem(AppLocalizations l10n) {
    if (_measure != null) {
      final d = _division;
      if (d == null) return l10n.divisionNoLimits;
      if (d.empty) return l10n.divisionEmptyClass;
    }
    final min = int.tryParse(_min.text);
    final max = int.tryParse(_max.text);
    if (min == null || max == null) return null;
    final self = (minAge: min, maxAge: max, division: _division);
    for (final c in widget.taken) {
      if (categoriesClash(self, (
        minAge: c.minAge,
        maxAge: c.maxAge,
        division: c.division,
      ))) {
        return l10n.categoryClash(c.name);
      }
    }
    return null;
  }

  void _submit() {
    if (!_form.currentState!.validate()) return;
    if (_problem(AppLocalizations.of(context)) != null) return;
    Navigator.of(context).pop(
      EventCategory(
        id: widget.initial?.id,
        name: _name.text.trim(),
        minAge: int.parse(_min.text),
        maxAge: int.parse(_max.text),
        teamSize: _teamSize,
        minGroupSize: _minGroup,
        maxGroupSize: _maxGroup,
        returnLeg: _returnLeg,
        matchLength: _length.text.trim().isEmpty
            ? null
            : parseMatchLength(_length.text),
        testIds: widget.initial?.testIds ?? const [],
        matMode: _matMode,
        podium: _podium,
        division: _division,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    String? required(String? v) =>
        v == null || v.trim().isEmpty ? l10n.fieldRequired : null;
    String? age(String? v) {
      final n = int.tryParse(v ?? '');
      return n == null || n > 120 ? l10n.fieldRequired : null;
    }

    final problem = _problem(l10n);

    return AlertDialog(
      scrollable: true,
      actionsOverflowDirection: VerticalDirection.up,
      actionsOverflowButtonSpacing: 8,
      title: Text(
        widget.initial == null ? l10n.categoryAdd : l10n.categoryEdit,
      ),
      // Wide enough for the age labels; narrower screens shrink it to fit.
      content: SizedBox(
        width: 520,
        child: Form(
          key: _form,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _name,
                  // No counter: it would sit on the age labels just below.
                  decoration: InputDecoration(
                    labelText: l10n.categoryNameLabel,
                    counterText: '',
                  ),
                  maxLength: 40,
                  validator: required,
                ),
                const SizedBox(height: AppSpacing.m),
                Row(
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
                    const SizedBox(width: AppSpacing.m),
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
                DivisionMeasureChoice(
                  value: _measure,
                  onChanged: (m) => setState(() => _measure = m),
                ),
                if (_measure case final measure?) ...[
                  const SizedBox(height: AppSpacing.m),
                  ClassLimitsFields(
                    over: _over,
                    upTo: _upTo,
                    unit: measure == DivisionMeasure.weight ? 'kg' : 'cm',
                    onChanged: () => setState(() {}),
                  ),
                ],
                if (problem != null) ...[
                  const SizedBox(height: AppSpacing.m),
                  Text(
                    problem,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.l),
                MoreOptions(
                  title: l10n.testMoreOptions,
                  summary: widget.format
                      ? l10n.categoryMoreFormat
                      : l10n.categoryMorePodium,
                  initiallyExpanded: _podium != null,
                  children: [
                    if (widget.format) ...[
                      TextFormField(
                        controller: _length,
                        decoration: InputDecoration(
                          labelText: l10n.categoryMatchLength,
                          helperText: l10n.categoryMatchLengthHint,
                          helperMaxLines: 3,
                        ),
                        keyboardType: TextInputType.datetime,
                        validator: (v) =>
                            v == null ||
                                v.trim().isEmpty ||
                                parseMatchLength(v) != null
                            ? null
                            : l10n.settingsMatchLengthInvalid,
                      ),
                      // A team category stays editable as one even if the option went off.
                      if (widget.teams || _teamSize != null)
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(l10n.categoryByTeams),
                          value: _teamSize != null,
                          onChanged: (on) =>
                              setState(() => _teamSize = on ? 3 : null),
                        ),
                      // Teams are always of 2 or 3 (Raul, 2026-11-13): nothing to choose.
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
                      // No option to turn on any more: without tests the category says it here.
                      ...[
                        const Divider(height: AppSpacing.xl),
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
                    ],
                    const Divider(height: AppSpacing.xl),
                    _Choice<bool>(
                      label: l10n.categoryPodium,
                      value: _podium != null,
                      options: {
                        false: l10n.categoryPodiumEvent,
                        true: l10n.categoryPodiumOwn,
                      },
                      onChanged: (own) => setState(
                        () => _podium = own ? widget.eventPodium : null,
                      ),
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
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(CoreLocalizations.of(context).cancel),
        ),
        FilledButton(
          onPressed: problem == null ? _submit : null,
          child: Text(l10n.ok),
        ),
      ],
    );
  }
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
