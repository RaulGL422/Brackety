import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/category_division.dart';
import '../../events/data/division_levels.dart';
import '../../events/data/sex.dart';
import 'participant_sheet_parts.dart' show SheetCard;

/// One level of a category's divisions (docs/producto/ajustes-rediseno.md, sesión 2): what it
/// splits by and, for weight and height, the brackets. Pops the level; [onRemove] drops it.
class LevelPage extends StatefulWidget {
  const LevelPage({
    super.key,
    required this.initial,
    required this.taken,
    required this.sexAbove,
    this.onRemove,
  });

  final DivisionLevel initial;

  /// The measures the other levels already use.
  final Set<DivisionMeasure> taken;

  /// A sex level sits above this one, so each sex can have its own brackets.
  final bool sexAbove;
  final VoidCallback? onRemove;

  @override
  State<LevelPage> createState() => _LevelPageState();
}

class _LevelPageState extends State<LevelPage> {
  late var _measure = widget.initial.measure;
  late var _perSex = widget.initial.perSex && widget.sexAbove;
  late final _shared = _fieldsOf(widget.initial.shared);
  late final _sexes = {
    for (final s in Sex.values)
      s: _fieldsOf(widget.initial.bySex[s] ?? const []),
  };

  static List<TextEditingController> _fieldsOf(List<int> limits) => [
    for (final l in limits) TextEditingController(text: '$l'),
  ];

  @override
  void dispose() {
    for (final c in [..._shared, ..._sexes.values.expand((l) => l)]) {
      c.dispose();
    }
    super.dispose();
  }

  /// Null when a field is not a whole number from 1 to 300.
  List<int>? _limits(List<TextEditingController> fields) {
    final out = <int>{};
    for (final f in fields) {
      final text = f.text.trim();
      if (text.isEmpty) continue;
      final n = int.tryParse(text);
      if (n == null || n < 1 || n > 300) return null;
      out.add(n);
    }
    return out.toList()..sort();
  }

  DivisionLevel? get _level {
    if (_measure == DivisionMeasure.sex) {
      return const DivisionLevel(DivisionMeasure.sex);
    }
    if (_perSex) {
      final bySex = {for (final s in Sex.values) s: _limits(_sexes[s]!)};
      if (bySex.values.any((l) => l == null)) return null;
      return DivisionLevel(
        _measure,
        bySex: {for (final e in bySex.entries) e.key: e.value!},
      );
    }
    final limits = _limits(_shared);
    return limits == null ? null : DivisionLevel(_measure, shared: limits);
  }

  void _setPerSex(bool on) {
    // Each sex starts from the shared brackets, and back again.
    setState(() {
      if (on) {
        for (final s in Sex.values) {
          for (final c in _sexes[s]!) {
            c.dispose();
          }
          _sexes[s] = _fieldsOf(_limits(_shared) ?? const []);
        }
      } else {
        final first = _limits(_sexes[Sex.male]!) ?? const [];
        for (final c in _shared) {
          c.dispose();
        }
        _shared
          ..clear()
          ..addAll(_fieldsOf(first));
      }
      _perSex = on;
    });
  }

  String _sexName(AppLocalizations l10n, Sex s) =>
      s == Sex.female ? l10n.sexFemale : l10n.sexMale;

  Widget _measureCard(AppLocalizations l10n, ThemeData theme) => SheetCard(
    title: l10n.levelSplitBy,
    children: [
      Wrap(
        spacing: AppSpacing.s,
        runSpacing: AppSpacing.s,
        children: [
          for (final (m, label) in [
            (DivisionMeasure.sex, l10n.levelSexChip),
            (DivisionMeasure.weight, l10n.levelWeightChip),
            (DivisionMeasure.height, l10n.levelHeightChip),
          ])
            ChoiceChip(
              label: Text(label),
              selected: _measure == m,
              onSelected:
                  m != widget.initial.measure && widget.taken.contains(m)
                  ? null
                  : (_) => setState(() => _measure = m),
            ),
        ],
      ),
      if (_measure != DivisionMeasure.sex)
        Text(
          _measure == DivisionMeasure.weight
              ? l10n.levelWeightNote
              : l10n.levelHeightNote,
          style: theme.textTheme.bodySmall,
        ),
    ],
  );

  Widget _bracketsCard(
    AppLocalizations l10n,
    ThemeData theme,
    DivisionLevel? level,
  ) {
    final weight = _measure == DivisionMeasure.weight;
    final unit = weight ? 'kg' : 'cm';
    return SheetCard(
      title: weight ? l10n.levelBracketsWeight : l10n.levelBracketsHeight,
      children: [
        if (widget.sexAbove)
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: Text(l10n.levelSameBrackets),
            value: !_perSex,
            onChanged: (same) => _setPerSex(!(same ?? true)),
          ),
        if (_perSex)
          for (final s in Sex.values)
            _Brackets(
              title: _sexName(l10n, s),
              fields: _sexes[s]!,
              unit: unit,
              onChanged: () => setState(() {}),
            )
        else
          _Brackets(
            fields: _shared,
            unit: unit,
            onChanged: () => setState(() {}),
          ),
        Text(
          level == null ? l10n.levelInvalid : l10n.levelBracketsNote,
          style: theme.textTheme.bodySmall?.copyWith(
            color: level == null ? theme.colorScheme.error : null,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final level = _level;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.levelSplitBy)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.l),
            children: [
              _measureCard(l10n, theme),
              if (_measure != DivisionMeasure.sex) ...[
                const SizedBox(height: AppSpacing.l),
                _bracketsCard(l10n, theme, level),
              ],
              const SizedBox(height: AppSpacing.l),
              FilledButton(
                onPressed: level == null
                    ? null
                    : () => Navigator.of(context).pop(level),
                child: Text(CoreLocalizations.of(context).save),
              ),
              if (widget.onRemove case final remove?) ...[
                const SizedBox(height: AppSpacing.m),
                OutlinedButton(
                  onPressed: () {
                    remove();
                    Navigator.of(context).pop();
                  },
                  child: Text(l10n.levelRemove),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// The limits of one group of brackets, «Hasta 30», «Hasta 40», and the last «Más de 40».
class _Brackets extends StatelessWidget {
  const _Brackets({
    this.title,
    required this.fields,
    required this.unit,
    required this.onChanged,
  });

  final String? title;
  final List<TextEditingController> fields;
  final String unit;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final last = fields.isEmpty ? null : fields.last.text.trim();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s,
      children: [
        if (title != null)
          Text(title!, style: Theme.of(context).textTheme.titleSmall),
        for (final (i, f) in fields.indexed)
          Row(
            spacing: AppSpacing.m,
            children: [
              SizedBox(width: 64, child: Text(l10n.divisionUpTo)),
              Expanded(
                child: TextFormField(
                  controller: f,
                  decoration: InputDecoration(suffixText: unit),
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  onChanged: (_) => onChanged(),
                ),
              ),
              IconButton(
                tooltip: l10n.rulebookRemove,
                icon: const Icon(Icons.close),
                onPressed: () {
                  fields.removeAt(i).dispose();
                  onChanged();
                },
              ),
            ],
          ),
        if (last != null && last.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(left: 4),
            child: Text('${l10n.divisionOver} $last $unit'),
          ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: OutlinedButton.icon(
            icon: const Icon(Icons.add),
            label: Text(l10n.levelBracketAdd),
            onPressed: () {
              fields.add(TextEditingController());
              onChanged();
            },
          ),
        ),
      ],
    );
  }
}
