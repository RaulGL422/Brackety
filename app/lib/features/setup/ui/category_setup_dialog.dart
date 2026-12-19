import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../club/ui/division_fields.dart';
import '../../events/data/category_division.dart';
import '../data/setup_draft.dart';

/// Name, ages and, if any, the weight or height classes it is split in (one category each).
/// «Hasta» empty is «y más». A clash with another category shows as it is typed.
class CategorySetupDialog extends StatefulWidget {
  const CategorySetupDialog({
    super.key,
    required this.initial,
    required this.taken,
  });

  final SetupCategory? initial;
  final List<SetupCategory> taken;

  @override
  State<CategorySetupDialog> createState() => _CategorySetupDialogState();
}

class _CategorySetupDialogState extends State<CategorySetupDialog> {
  late final _name = TextEditingController(text: widget.initial?.name);
  late final _min = TextEditingController(
    text: widget.initial == null ? '' : '${widget.initial!.minAge}',
  );
  late final _max = TextEditingController(
    text: widget.initial == null || widget.initial!.maxAge >= 120
        ? ''
        : '${widget.initial!.maxAge}',
  );
  late var _measure = widget.initial?.division?.measure;
  final _limits = TextEditingController();
  late final _over = TextEditingController(
    text: widget.initial?.division?.over?.toString(),
  );
  late final _upTo = TextEditingController(
    text: widget.initial?.division?.upTo?.toString(),
  );

  /// A new one may be split in several classes at once; an existing one is one class.
  bool get _several => widget.initial == null;

  @override
  void dispose() {
    for (final c in [_name, _min, _max, _limits, _over, _upTo]) {
      c.dispose();
    }
    super.dispose();
  }

  static int? _age(String v) => switch (int.tryParse(v.trim())) {
    final n? when n >= 0 && n <= 120 => n,
    _ => null,
  };

  static String _short(SetupCategory c) => [
    c.maxAge >= 120 ? '${c.minAge}+' : '${c.minAge}–${c.maxAge}',
    ?c.division?.label,
  ].join(' ');

  /// What «Guardar» would make, or why it cannot yet.
  ({List<SetupCategory> made, String? problem}) _result(AppLocalizations l10n) {
    const none = <SetupCategory>[];
    final name = _name.text.trim();
    final min = _age(_min.text);
    final max = _max.text.trim().isEmpty ? 120 : _age(_max.text);
    if (name.isEmpty || _min.text.trim().isEmpty) {
      return (made: none, problem: null);
    }
    if (min == null || max == null) {
      return (made: none, problem: l10n.setupAgesInvalid);
    }
    if (min > max) return (made: none, problem: l10n.errorCategoryAgesInverted);
    final List<CategoryDivision?> classes;
    if (_measure == null) {
      classes = [null];
    } else if (_several) {
      final parts = _limits.text
          .split(RegExp(r'[,;\s]+'))
          .where((p) => p.isNotEmpty);
      final limits = [for (final p in parts) int.tryParse(p)];
      if (limits.any((l) => l == null || l < 1 || l > 300)) {
        return (made: none, problem: l10n.divisionLimitsInvalid);
      }
      if (limits.isEmpty) return (made: none, problem: l10n.divisionNoLimits);
      classes = CategoryDivision.fromLimits(_measure!, limits.cast<int>());
    } else {
      final one = classOf(_measure, _over.text, _upTo.text);
      if (one == null) return (made: none, problem: l10n.divisionNoLimits);
      if (one.empty) return (made: none, problem: l10n.divisionEmptyClass);
      classes = [one];
    }
    final made = [
      for (final d in classes)
        SetupCategory(
          name: d == null || !_several ? name : '$name ${d.label}',
          minAge: min,
          maxAge: max,
          division: d,
        ),
    ];
    ({int minAge, int maxAge, List<CategoryDivision> divisions}) key(
      SetupCategory c,
    ) => (minAge: c.minAge, maxAge: c.maxAge, divisions: [?c.division]);
    for (final m in made) {
      for (final c in widget.taken) {
        if (c.name.toLowerCase() == m.name.toLowerCase()) {
          return (made: none, problem: l10n.setupCategoryNameTaken);
        }
        if (categoriesClash(key(m), key(c))) {
          return (made: none, problem: l10n.categoryClash(c.name));
        }
      }
    }
    return (made: made, problem: null);
  }

  Widget _ages(AppLocalizations l10n, ValueChanged<String> changed) {
    final numbers = [FilteringTextInputFormatter.digitsOnly];
    final years = l10n.categoryAgeSuffix;
    return Row(
      spacing: AppSpacing.m,
      children: [
        Expanded(
          child: TextField(
            controller: _min,
            keyboardType: TextInputType.number,
            inputFormatters: numbers,
            decoration: InputDecoration(
              labelText: l10n.categoryMinAge,
              suffixText: years,
            ),
            onChanged: changed,
          ),
        ),
        Expanded(
          child: TextField(
            controller: _max,
            keyboardType: TextInputType.number,
            inputFormatters: numbers,
            decoration: InputDecoration(
              labelText: l10n.categoryMaxAge,
              hintText: l10n.categoryNoTop,
              suffixText: years,
            ),
            onChanged: changed,
          ),
        ),
      ],
    );
  }

  Widget _classes(
    AppLocalizations l10n,
    DivisionMeasure measure,
    ValueChanged<String> changed,
  ) => _several
      ? TextField(
          controller: _limits,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: l10n.divisionLimits(
              measure == DivisionMeasure.weight ? 'kg' : 'cm',
            ),
            helperText: l10n.divisionLimitsHint,
          ),
          onChanged: changed,
        )
      : ClassLimitsFields(
          over: _over,
          upTo: _upTo,
          unit: measure == DivisionMeasure.weight ? 'kg' : 'cm',
          onChanged: () => setState(() {}),
        );

  /// The ages already used, so a clash is seen before it is typed.
  Widget _taken(AppLocalizations l10n, ThemeData theme) => Text(
    l10n.categoryAgesTaken(widget.taken.map(_short).join(' · ')),
    style: theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    ),
  );

  List<Widget> _actions(AppLocalizations l10n, List<SetupCategory> made) {
    final core = CoreLocalizations.of(context);
    return [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: Text(core.cancel),
      ),
      FilledButton(
        onPressed: made.isEmpty ? null : () => Navigator.of(context).pop(made),
        child: Text(
          made.length > 1 ? l10n.categoryAddSeveral(made.length) : core.save,
        ),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final (:made, :problem) = _result(l10n);
    void changed(String _) => setState(() {});
    return AlertDialog(
      scrollable: true,
      title: Text(
        widget.initial == null ? l10n.categoryAdd : l10n.categoryEdit,
      ),
      // Room for the ages side by side and the classes; a phone shrinks it to fit.
      content: SizedBox(
        width: 560,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _name,
              autofocus: true,
              maxLength: 40,
              decoration: InputDecoration(
                labelText: l10n.categoryNameLabel,
                counterText: '',
              ),
              onChanged: changed,
            ),
            const SizedBox(height: AppSpacing.l),
            _ages(l10n, changed),
            if (widget.taken.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.s),
              _taken(l10n, theme),
            ],
            const SizedBox(height: AppSpacing.xl),
            DivisionMeasureChoice(
              value: _measure,
              onChanged: (m) => setState(() => _measure = m),
            ),
            if (_measure case final measure?) ...[
              const SizedBox(height: AppSpacing.l),
              _classes(l10n, measure, changed),
            ],
            if (made.length > 1) ...[
              const SizedBox(height: AppSpacing.m),
              Wrap(
                spacing: AppSpacing.s,
                runSpacing: AppSpacing.s,
                children: [for (final m in made) Chip(label: Text(m.name))],
              ),
            ],
            if (problem != null) ...[
              const SizedBox(height: AppSpacing.m),
              _Problem(problem),
            ],
          ],
        ),
      ),
      actions: _actions(l10n, made),
    );
  }
}

/// Why it cannot be saved yet, in the error colour.
class _Problem extends StatelessWidget {
  const _Problem(this.problem);

  final String problem;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.s,
      children: [
        Icon(Icons.error_outline, size: 20, color: theme.colorScheme.error),
        Expanded(
          child: Text(
            problem,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
        ),
      ],
    );
  }
}
