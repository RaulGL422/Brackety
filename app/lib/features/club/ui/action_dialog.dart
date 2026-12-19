import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/full_screen_form.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../match/data/scoring.dart';

/// One action of a test: its points, what it is, how often it scores and what it needs first.
/// [others]: the labels of the test's other actions, which it can name. The action, or null.
Future<ScoringAction?> editAction(
  BuildContext context, {
  ScoringAction? initial,
  required List<String> others,
}) => showFullScreen<ScoringAction>(
  context,
  _ActionDialog(initial: initial, others: others),
);

class _ActionDialog extends StatefulWidget {
  const _ActionDialog({this.initial, required this.others});

  final ScoringAction? initial;
  final List<String> others;

  @override
  State<_ActionDialog> createState() => _ActionDialogState();
}

class _ActionDialogState extends State<_ActionDialog> {
  final _form = GlobalKey<FormState>();
  late final _value = TextEditingController(
    text: '${widget.initial?.value ?? 1}',
  );
  late final _label = TextEditingController(text: widget.initial?.label);
  late var _repeat = widget.initial?.repeat ?? Repeat.free;
  late final _unlockedBy = {...?widget.initial?.unlockedBy};
  late final _requires = {...?widget.initial?.requires};

  @override
  void dispose() {
    _value.dispose();
    _label.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_form.currentState!.validate()) return;
    // Only names that still exist, in the test's order.
    List<String> kept(Set<String> chosen) => [
      for (final o in widget.others)
        if (chosen.contains(o)) o,
    ];
    Navigator.of(context).pop(
      ScoringAction(
        value: int.parse(_value.text),
        label: _label.text.trim(),
        repeat: _repeat,
        unlockedBy: _repeat == Repeat.until ? kept(_unlockedBy) : const [],
        requires: kept(_requires),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final core = CoreLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return FullScreenForm(
      title: Text(widget.initial == null ? l10n.actionNew : l10n.actionEdit),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _form,
          child: ListView(
            shrinkWrap: true,
            children: [
              ..._textFields(l10n),
              DropdownButtonFormField<Repeat>(
                menuMaxHeight: 320,
                initialValue: _repeat,
                isExpanded: true,
                decoration: InputDecoration(labelText: l10n.actionRepeat),
                items: [
                  for (final r in Repeat.values)
                    DropdownMenuItem(
                      value: r,
                      child: Text(repeatName(l10n, r)),
                    ),
                ],
                onChanged: (r) => setState(() => _repeat = r ?? Repeat.free),
              ),
              if (widget.others.isNotEmpty) ...[
                if (_repeat == Repeat.until) ...[
                  const SizedBox(height: AppSpacing.m),
                  Text(l10n.actionUnlockedBy, style: text.labelLarge),
                  _chips(_unlockedBy),
                ],
                const SizedBox(height: AppSpacing.m),
                Text(l10n.actionRequires, style: text.labelLarge),
                _chips(_requires),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(core.cancel),
        ),
        FilledButton(onPressed: _submit, child: Text(core.save)),
      ],
    );
  }

  Widget _chips(Set<String> chosen) => Wrap(
    spacing: AppSpacing.s,
    runSpacing: AppSpacing.xs,
    children: [
      for (final o in widget.others)
        FilterChip(
          label: Text(o),
          selected: chosen.contains(o),
          onSelected: (on) =>
              setState(() => on ? chosen.add(o) : chosen.remove(o)),
        ),
    ],
  );

  List<Widget> _textFields(AppLocalizations l10n) => [
    TextFormField(
      controller: _value,
      decoration: InputDecoration(labelText: l10n.actionValue),
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator: (v) => switch (int.tryParse(v ?? '')) {
        final n? when n >= 1 && n <= 20 => null,
        _ => l10n.actionValueInvalid,
      },
    ),
    const SizedBox(height: AppSpacing.m),
    TextFormField(
      controller: _label,
      decoration: InputDecoration(labelText: l10n.actionLabel),
      maxLength: 60,
      validator: (v) {
        final label = v?.trim() ?? '';
        if (label.isEmpty) return l10n.fieldRequired;
        return widget.others.contains(label) ? l10n.actionLabelRepeated : null;
      },
    ),
    const SizedBox(height: AppSpacing.s),
  ];
}

String repeatName(AppLocalizations l10n, Repeat repeat) => switch (repeat) {
  Repeat.free => l10n.repeatFree,
  Repeat.once => l10n.repeatOnce,
  Repeat.until => l10n.repeatUntil,
};

String tiebreakName(AppLocalizations l10n, Tiebreak tiebreak) =>
    switch (tiebreak) {
      Tiebreak.bestAction => l10n.tiebreakBestAction,
      Tiebreak.fewerWarnings => l10n.tiebreakFewerWarnings,
      Tiebreak.lastToScore => l10n.tiebreakLastToScore,
      Tiebreak.extraTime => l10n.tiebreakExtraTime,
      Tiebreak.matManager => l10n.tiebreakMatManager,
    };
