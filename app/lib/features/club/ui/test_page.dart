import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/settings_style.dart';
import '../../../core/sheet_card.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/event_test.dart';
import '../../events/data/settings_input.dart';
import '../../match/data/scoring.dart';
import '../../rulebook/rulebook_ui.dart';
import 'action_dialog.dart';
import 'ordered_picker.dart';
import 'test_action_tile.dart';
import 'test_format_section.dart';
import 'test_plays_section.dart';
import 'test_reason_fields.dart';
import 'test_tiebreaks_card.dart';
import 'warning_ladder.dart';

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
    this.categories,
    this.onRemove,
    this.choosePlays = false,
  });

  /// The wizard: which categories play it and their groups are said here. In Ajustes they are
  /// said in each category.
  final bool choosePlays;

  /// Removes the test (asks first); true when it did. Null for a new one.
  final Future<bool> Function()? onRemove;

  final EventTest initial;
  final List<String> otherNames;
  final String eventId;

  /// What the test follows when it has none of its own.
  final Duration eventRest;
  final List<String> eventReasons;

  /// The categories it can be played by: with them, «Cómo se compite» and «Categorías que la
  /// juegan» (docs/producto/asistente-eventos.md); null on a server without them.
  final List<TestCategory>? categories;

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
  late var _ladder = WarningLadder.fromRules(
    widget.initial.warningPoints,
    widget.initial.warningsToDisqualify,
  );
  late var _tie = widget.initial.tieRules;
  late var _ownReasons = widget.initial.warningReasons != null;
  late var _format = widget.initial.format ?? const TestFormat();
  late var _plays = widget.initial.plays ?? const <TestPlay>[];
  late var _reasons = widget.initial.warningReasons ?? widget.eventReasons;
  late var _generalReasons = widget.initial.includeGeneralReasons;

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
                    : a.naming(old.label, edited.label),
            ];
    });
  }

  void _removeAction(int index) {
    final gone = _actions[index].label;
    setState(() {
      _actions = [
        for (final (i, a) in _actions.indexed)
          if (i != index) a.naming(gone, null),
      ];
    });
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
    final edited = widget.initial.copyWith(
      name: _name.text.trim(),
      matchLength: parseTestLength(_length.text)!,
      pointsLimit: parsePointsLimit(_limit.text, max: 100)!,
      actions: _actions,
      tiebreaks: _tiebreaks,
      pointsAfterTime: _pointsAfterTime,
      minRestSeconds: int.parse(_rest.text.trim()),
      warningPoints: _ladder.$1,
      warningsToDisqualify: _ladder.$2 ? _ladder.$1.length : 0,
      warningReasons: _ownReasons ? _reasons : null,
      includeGeneralReasons: _ownReasons && _generalReasons,
      tieRules: _tie,
    );
    Navigator.of(context).pop(
      widget.categories == null ? edited : edited.withPlays(_format, _plays),
    );
  }

  static String? _intIn(String? v, int max, String error) {
    final n = int.tryParse(v?.trim() ?? '');
    return n == null || n < 0 || n > max ? error : null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final added = widget.initial.name.isEmpty;
    return Form(
      key: _form,
      child: SettingsPage(
        title: added ? l10n.testNewTitle : widget.initial.name,
        trail: settingsTrail(l10n.clubSettings, [
          l10n.settingsGroupCompetition,
          l10n.testsTitle,
        ]),
        about: l10n.testPageAbout,
        children: [
          for (final card in _cards(l10n, text)) ...[
            card,
            const SizedBox(height: AppSpacing.l),
          ],
          if (!widget.choosePlays) ...[
            Text(l10n.testPlaysElsewhere, style: text.bodySmall),
            const SizedBox(height: AppSpacing.l),
          ],
          Wrap(
            spacing: AppSpacing.m,
            runSpacing: AppSpacing.m,
            children: [
              FilledButton(
                onPressed: _submit,
                child: Text(CoreLocalizations.of(context).save),
              ),
              if (widget.onRemove case final remove?)
                OutlinedButton(
                  onPressed: () async {
                    final navigator = Navigator.of(context);
                    if (await remove() && mounted) navigator.pop();
                  },
                  child: Text(l10n.testRemove),
                ),
            ],
          ),
        ],
      ),
    );
  }

  /// Every part of the test in its own card, as designed (no folded options).
  List<Widget> _cards(AppLocalizations l10n, TextTheme text) {
    final categories = widget.categories;
    return [
      SheetCard(children: [_nameField(l10n)]),
      if (categories != null) _formatCard(l10n),
      _timeCard(l10n),
      SheetCard(title: l10n.testRestTitle, children: [_restField(l10n)]),
      _actionsCard(l10n, text),
      _warningsCard(l10n),
      TestTiebreaksCard(
        tiebreaks: _tiebreaks,
        tie: _tie,
        onPick: _pickTiebreaks,
        onTie: (t) => setState(() => _tie = t),
      ),
      if (categories != null && widget.choosePlays) ...[
        _formatCard(l10n, groups: true),
        SheetCard(
          children: [
            TestPlaysSection(
              categories: categories,
              plays: _plays,
              baseActions: _actions,
              onChanged: (p) => setState(() => _plays = p),
            ),
          ],
        ),
      ],
      SheetCard(
        title: l10n.testRulebookTitle,
        children: [
          if (widget.initial.id case final id?)
            RulebookSection(eventId: widget.eventId, testId: id, row: true)
          else
            Text(l10n.testRulebookAfterSave, style: text.bodySmall),
        ],
      ),
    ];
  }

  Widget _formatCard(AppLocalizations l10n, {bool groups = false}) => SheetCard(
    title: groups ? null : l10n.testFormatTitle,
    children: [
      TestFormatSection(
        format: _format,
        groups: groups,
        onChanged: (f) => setState(() => _format = f),
      ),
    ],
  );

  Widget _timeCard(AppLocalizations l10n) => SheetCard(
    title: l10n.testTimeTitle,
    children: [
      _lengthField(l10n),
      _limitField(l10n),
      CheckboxListTile(
        contentPadding: EdgeInsets.zero,
        controlAffinity: ListTileControlAffinity.leading,
        title: Text(l10n.testPointsAfterTime),
        value: _pointsAfterTime,
        onChanged: (on) => setState(() => _pointsAfterTime = on!),
      ),
    ],
  );

  Widget _actionsCard(AppLocalizations l10n, TextTheme text) => SheetCard(
    title: l10n.testActions,
    children: [
      Text(l10n.testActionsHint, style: text.bodySmall),
      for (final (i, a) in _actions.indexed) ...[
        const Divider(height: 1),
        TestActionTile(
          action: a,
          onTap: () => _editAction(i),
          onRemove: _actions.length == 1 ? null : () => _removeAction(i),
        ),
      ],
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: OutlinedButton(
          onPressed: _actions.length >= _maxActions
              ? null
              : () => _editAction(null),
          child: Text(l10n.testAddAction),
        ),
      ),
    ],
  );

  Widget _warningsCard(AppLocalizations l10n) => SheetCard(
    title: l10n.testWarningsTitle,
    children: [
      Text(l10n.testWarningsAbout),
      WarningLadder(
        points: _ladder.$1,
        lastDisqualifies: _ladder.$2,
        onChanged: (points, last) => setState(() => _ladder = (points, last)),
      ),
      const Divider(height: 1),
      TestReasonFields(
        own: _ownReasons,
        reasons: _reasons,
        general: _generalReasons,
        eventReasons: widget.eventReasons,
        onOwn: (on) => setState(() => _ownReasons = on),
        onReasons: (r) => setState(() => _reasons = r),
        onGeneral: (on) => setState(() => _generalReasons = on),
      ),
    ],
  );

  Widget _nameField(AppLocalizations l10n) => LabeledField(
    label: l10n.testName,
    child: TextFormField(
      controller: _name,
      decoration: const InputDecoration(counterText: ''),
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
  );

  Widget _lengthField(AppLocalizations l10n) => LabeledField(
    label: l10n.testLength,
    child: TextFormField(
      controller: _length,
      decoration: InputDecoration(
        helperText: l10n.testLengthHint,
        helperMaxLines: 3,
      ),
      keyboardType: TextInputType.datetime,
      validator: (v) =>
          parseTestLength(v ?? '') == null ? l10n.testLengthInvalid : null,
    ),
  );

  Widget _limitField(AppLocalizations l10n) => LabeledField(
    label: l10n.testLimit,
    child: TextFormField(
      controller: _limit,
      decoration: InputDecoration(
        helperText: l10n.testLimitHint,
        helperMaxLines: 3,
      ),
      keyboardType: TextInputType.number,
      validator: (v) => parsePointsLimit(v ?? '', max: 100) == null
          ? l10n.settingsPointsLimitInvalid
          : null,
    ),
  );

  Widget _restField(AppLocalizations l10n) => LabeledField(
    label: l10n.testRest,
    child: TextFormField(
      controller: _rest,
      decoration: InputDecoration(
        helperText: l10n.testRestHint(widget.eventRest.inSeconds),
        helperMaxLines: 3,
      ),
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator: (v) => _intIn(v, 600, l10n.testRestInvalid),
    ),
  );
}
