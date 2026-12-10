import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/event_test.dart';
import '../../events/data/settings_input.dart';
import '../../match/data/scoring.dart';
import '../../rulebook/rulebook_ui.dart';
import 'action_dialog.dart';
import 'ordered_picker.dart';

/// One test of the event, full screen: name, length (0: no clock), points limit, the actions
/// that score, the tiebreakers and, its own (Raul, 2026-12-10), the least rest, the warnings and
/// a rulebook PDF. [otherNames]: the event's other tests, so names stay unique. Pops the edited
/// test; nothing is saved until the list saves it, but the PDF (of a saved test) goes at once.
class TestPage extends StatefulWidget {
  const TestPage({
    super.key,
    required this.initial,
    required this.otherNames,
    required this.eventId,
    required this.eventRest,
    required this.eventReasons,
  });

  final EventTest initial;
  final List<String> otherNames;
  final String eventId;

  /// What the test follows when it has none of its own.
  final Duration eventRest;
  final List<String> eventReasons;

  @override
  State<TestPage> createState() => _TestPageState();
}

class _TestPageState extends State<TestPage> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.initial.name);
  late final _length = TextEditingController(
    text: _lengthText(widget.initial.matchLength),
  );
  late final _limit = TextEditingController(
    text: widget.initial.pointsLimit == 0
        ? ''
        : '${widget.initial.pointsLimit}',
  );
  late var _actions = widget.initial.actions;
  late var _tiebreaks = widget.initial.tiebreaks;
  late var _pointsAfterTime = widget.initial.pointsAfterTime;
  late final _rest = TextEditingController(
    text: '${widget.initial.minRestSeconds ?? widget.eventRest.inSeconds}',
  );
  late final _warningPoints = TextEditingController(
    text: widget.initial.warningPoints.join(', '),
  );
  late final _disqualifyAt = TextEditingController(
    text: '${widget.initial.warningsToDisqualify}',
  );
  late var _ownReasons = widget.initial.warningReasons != null;
  late final _reasons = TextEditingController(
    text: (widget.initial.warningReasons ?? widget.eventReasons).join('\n'),
  );

  static const _maxActions = 10;

  static String _lengthText(Duration length) => length == Duration.zero
      ? '0'
      : '${length.inMinutes}:${(length.inSeconds % 60).toString().padLeft(2, '0')}';

  @override
  void dispose() {
    _name.dispose();
    _length.dispose();
    _limit.dispose();
    _rest.dispose();
    _warningPoints.dispose();
    _disqualifyAt.dispose();
    _reasons.dispose();
    super.dispose();
  }

  Future<void> _editAction(int? index) async {
    final old = index == null ? null : _actions[index];
    final edited = await editAction(
      context,
      initial: old,
      others: [
        for (final a in _actions)
          if (a != old) a.label,
      ],
    );
    if (edited == null) return;
    setState(() {
      _actions = index == null
          ? [..._actions, edited]
          : [
              for (final (i, a) in _actions.indexed)
                i == index
                    ? edited
                    : old == null
                    ? a
                    : _renamed(a, old.label, edited.label),
            ];
    });
  }

  void _removeAction(int index) {
    final gone = _actions[index].label;
    setState(() {
      _actions = [
        for (final (i, a) in _actions.indexed)
          if (i != index) _renamed(a, gone, null),
      ];
    });
  }

  // The other actions name [from] as [to]; with [to] null, they stop naming it.
  static ScoringAction _renamed(ScoringAction a, String from, String? to) {
    List<String> swap(List<String> labels) => [
      for (final l in labels) ?(l == from ? to : l),
    ];
    return ScoringAction(
      value: a.value,
      label: a.label,
      repeat: a.repeat,
      unlockedBy: swap(a.unlockedBy),
      requires: swap(a.requires),
    );
  }

  Future<void> _pickTiebreaks() async {
    final l10n = AppLocalizations.of(context);
    final picked = await pickInOrder<Tiebreak>(
      context,
      title: l10n.testTiebreaks,
      items: Tiebreak.values,
      selected: _tiebreaks,
      label: (t) => tiebreakName(l10n, t),
    );
    if (picked != null) setState(() => _tiebreaks = picked);
  }

  void _submit() {
    if (!_form.currentState!.validate()) return;
    Navigator.of(context).pop(
      widget.initial.copyWith(
        name: _name.text.trim(),
        matchLength: parseTestLength(_length.text)!,
        pointsLimit: parsePointsLimit(_limit.text, max: 100)!,
        actions: _actions,
        tiebreaks: _tiebreaks,
        pointsAfterTime: _pointsAfterTime,
        minRestSeconds: int.parse(_rest.text.trim()),
        warningPoints: _parsePoints(_warningPoints.text)!,
        warningsToDisqualify: int.parse(_disqualifyAt.text.trim()),
        warningReasons: _ownReasons ? _reasonList(_reasons.text) : null,
      ),
    );
  }

  /// "0, 1, 2": what each warning gives the rival, the last one repeating.
  static List<int>? _parsePoints(String text) {
    final points = [
      for (final p in text.split(','))
        if (p.trim().isNotEmpty) int.tryParse(p.trim()),
    ];
    return points.isEmpty ||
            points.length > 10 ||
            points.any((p) => p == null || p < 0 || p > 20)
        ? null
        : points.cast<int>();
  }

  static List<String> _reasonList(String text) => [
    for (final r in text.split('\n'))
      if (r.trim().isNotEmpty) r.trim(),
  ];

  static String? _intIn(String? v, int max, String error) {
    final n = int.tryParse(v?.trim() ?? '');
    return n == null || n < 0 || n > max ? error : null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.initial.id == null ? l10n.testNewTitle : l10n.testEditTitle,
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.s),
            child: FilledButton(
              onPressed: _submit,
              child: Text(CoreLocalizations.of(context).save),
            ),
          ),
        ],
      ),
      body: Form(
        key: _form,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.l),
              children: [
                ..._ruleFields(l10n),
                const SizedBox(height: AppSpacing.l),
                ..._actionRows(l10n, text),
                const SizedBox(height: AppSpacing.l),
                Text(l10n.testTiebreaks, style: text.titleMedium),
                _tiebreakTile(l10n),
                const SizedBox(height: AppSpacing.l),
                ..._ownFields(l10n, text),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _ruleFields(AppLocalizations l10n) => [
    TextFormField(
      controller: _name,
      decoration: InputDecoration(labelText: l10n.testName),
      maxLength: 60,
      validator: (v) {
        final name = v?.trim() ?? '';
        if (name.isEmpty) return l10n.fieldRequired;
        final lower = name.toLowerCase();
        return widget.otherNames.any((o) => o.toLowerCase() == lower)
            ? l10n.testNameRepeated
            : null;
      },
    ),
    TextFormField(
      controller: _length,
      decoration: InputDecoration(
        labelText: l10n.testLength,
        helperText: l10n.testLengthHint,
        helperMaxLines: 3,
      ),
      keyboardType: TextInputType.datetime,
      validator: (v) =>
          parseTestLength(v ?? '') == null ? l10n.testLengthInvalid : null,
    ),
    const SizedBox(height: AppSpacing.m),
    TextFormField(
      controller: _limit,
      decoration: InputDecoration(
        labelText: l10n.testLimit,
        helperText: l10n.testLimitHint,
        helperMaxLines: 3,
      ),
      keyboardType: TextInputType.number,
      validator: (v) => parsePointsLimit(v ?? '', max: 100) == null
          ? l10n.settingsPointsLimitInvalid
          : null,
    ),
    const SizedBox(height: AppSpacing.s),
    SwitchListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(l10n.testPointsAfterTime),
      value: _pointsAfterTime,
      onChanged: (on) => setState(() => _pointsAfterTime = on),
    ),
  ];

  List<Widget> _ownFields(AppLocalizations l10n, TextTheme text) => [
    Text(l10n.testRestTitle, style: text.titleMedium),
    TextFormField(
      controller: _rest,
      decoration: InputDecoration(
        labelText: l10n.testRest,
        helperText: l10n.testRestHint(widget.eventRest.inSeconds),
        helperMaxLines: 3,
      ),
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator: (v) => _intIn(v, 600, l10n.testRestInvalid),
    ),
    const SizedBox(height: AppSpacing.l),
    Text(l10n.testWarningsTitle, style: text.titleMedium),
    TextFormField(
      controller: _warningPoints,
      decoration: InputDecoration(
        labelText: l10n.testWarningPoints,
        helperText: l10n.testWarningPointsHint,
        helperMaxLines: 3,
      ),
      validator: (v) =>
          _parsePoints(v ?? '') == null ? l10n.testWarningPointsInvalid : null,
    ),
    TextFormField(
      controller: _disqualifyAt,
      decoration: InputDecoration(
        labelText: l10n.testDisqualifyAt,
        helperText: l10n.testDisqualifyAtHint,
        helperMaxLines: 3,
      ),
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator: (v) => _intIn(v, 10, l10n.testDisqualifyAtInvalid),
    ),
    SwitchListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(l10n.testOwnReasons),
      subtitle: Text(
        _ownReasons ? l10n.testOwnReasonsOn : l10n.testOwnReasonsOff,
      ),
      value: _ownReasons,
      onChanged: (on) => setState(() => _ownReasons = on),
    ),
    if (_ownReasons)
      TextFormField(
        controller: _reasons,
        decoration: InputDecoration(
          labelText: l10n.testReasons,
          helperText: l10n.testReasonsHint,
          helperMaxLines: 3,
        ),
        minLines: 3,
        maxLines: 10,
        validator: (v) {
          final reasons = _reasonList(v ?? '');
          return reasons.length > 20 || reasons.any((r) => r.length > 60)
              ? l10n.testReasonsInvalid
              : null;
        },
      )
    else
      Text(widget.eventReasons.join(' · '), style: text.bodySmall),
    const SizedBox(height: AppSpacing.l),
    Text(l10n.testRulebookTitle, style: text.titleMedium),
    if (widget.initial.id case final id?)
      RulebookSection(eventId: widget.eventId, testId: id)
    else
      Text(l10n.testRulebookAfterSave, style: text.bodySmall),
  ];

  List<Widget> _actionRows(AppLocalizations l10n, TextTheme text) => [
    Text(l10n.testActions, style: text.titleMedium),
    Text(l10n.testActionsHint, style: text.bodySmall),
    for (final (i, a) in _actions.indexed)
      _ActionTile(
        action: a,
        onTap: () => _editAction(i),
        onRemove: _actions.length == 1 ? null : () => _removeAction(i),
      ),
    Align(
      alignment: AlignmentDirectional.centerStart,
      child: TextButton.icon(
        icon: const Icon(Icons.add),
        label: Text(l10n.testAddAction),
        onPressed: _actions.length >= _maxActions
            ? null
            : () => _editAction(null),
      ),
    ),
  ];

  Widget _tiebreakTile(AppLocalizations l10n) => ListTile(
    contentPadding: EdgeInsets.zero,
    title: Text(
      _tiebreaks.isEmpty
          ? l10n.testTiebreaksNone
          : [
              for (final (i, t) in _tiebreaks.indexed)
                '${i + 1}. ${tiebreakName(l10n, t)}',
            ].join('\n'),
    ),
    trailing: const Icon(Icons.edit_outlined),
    onTap: _pickTiebreaks,
  );
}

/// "+3 Montada lateral", and how often and after what, when it has limits.
class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.action,
    required this.onTap,
    required this.onRemove,
  });

  final ScoringAction action;
  final VoidCallback onTap;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final limits = [
      if (action.repeat == Repeat.once) l10n.lockOnce,
      if (action.repeat == Repeat.until)
        action.unlockedBy.isEmpty
            ? l10n.repeatUntil
            : l10n.lockUntil(action.unlockedBy.join(', ')),
      if (action.requires.isNotEmpty)
        l10n.lockRequires(action.requires.join(', ')),
    ];
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text('+${action.value} ${action.label}'),
      subtitle: limits.isEmpty ? null : Text(limits.join('\n')),
      onTap: onTap,
      trailing: IconButton(
        tooltip: l10n.actionRemove,
        icon: const Icon(Icons.delete_outline),
        onPressed: onRemove,
      ),
    );
  }
}
