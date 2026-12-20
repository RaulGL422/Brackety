import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

import '../../../core/full_screen_form.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/event_test.dart';
import '../../events/data/settings_input.dart';
import '../../match/data/scoring.dart';
import 'action_dialog.dart';

/// A category a test can name: its key ([TestPlay.category]) and what the club reads.
typedef TestCategory = ({String key, String label});

/// «Categorías que la juegan»: each one on or off, and its variant (Raul, 2026-12-12: its own
/// format, time, limit and actions).
class TestPlaysSection extends StatelessWidget {
  const TestPlaysSection({
    super.key,
    required this.categories,
    required this.plays,
    required this.baseActions,
    required this.onChanged,
  });

  final List<TestCategory> categories;
  final List<TestPlay> plays;
  final List<ScoringAction> baseActions;
  final ValueChanged<List<TestPlay>> onChanged;

  String _summary(AppLocalizations l10n, TestPlay p) => [
    if (p.teamSize == 1) l10n.categoryIndividual,
    if (p.teamSize != null && p.teamSize! > 1) l10n.testTeamsOf(p.teamSize!),
    if (p.matchLength != null) formatTestLength(l10n, p.matchLength!),
    if (p.pointsLimit != null)
      p.pointsLimit == 0
          ? l10n.testNoLimit
          : l10n.testSummaryLimit(p.pointsLimit!),
    if (p.actions != null) l10n.testSummaryActions(p.actions!.length),
  ].join(' · ');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final byKey = {for (final p in plays) p.category: p};
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            l10n.testPlaysTitle,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        if (categories.isEmpty) Text(l10n.testPlaysNoCategories),
        for (final c in categories)
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            value: byKey.containsKey(c.key),
            title: Text(c.label),
            subtitle: switch (byKey[c.key]) {
              final p? when p.teamSize != null || p.isVariant => Text(
                l10n.testVariantOf(_summary(l10n, p)),
              ),
              _ => null,
            },
            secondary: byKey.containsKey(c.key)
                ? TextButton(
                    onPressed: () async {
                      final edited = await editVariant(
                        context,
                        label: c.label,
                        play: byKey[c.key]!,
                        baseActions: baseActions,
                      );
                      if (edited != null) {
                        onChanged([
                          for (final p in plays)
                            p.category == c.key ? edited : p,
                        ]);
                      }
                    },
                    child: Text(l10n.testVariant),
                  )
                : null,
            onChanged: (on) => onChanged(
              on!
                  ? [...plays, TestPlay(category: c.key)]
                  : [
                      for (final p in plays)
                        if (p.category != c.key) p,
                    ],
            ),
          ),
      ],
    );
  }
}

/// What a category changes of a test, for [label]; null if left as it was.
Future<TestPlay?> editVariant(
  BuildContext context, {
  required String label,
  required TestPlay play,
  required List<ScoringAction> baseActions,
}) => showFullScreen<TestPlay>(
  context,
  _VariantDialog(label: label, play: play, baseActions: baseActions),
);

/// "1:30", or «Sin reloj» for no clock.
String formatTestLength(AppLocalizations l10n, Duration d) => d == Duration.zero
    ? l10n.clockUntimed
    : '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';

class _VariantDialog extends StatefulWidget {
  const _VariantDialog({
    required this.label,
    required this.play,
    required this.baseActions,
  });

  final String label;
  final TestPlay play;
  final List<ScoringAction> baseActions;

  @override
  State<_VariantDialog> createState() => _VariantDialogState();
}

class _VariantDialogState extends State<_VariantDialog> {
  final _form = GlobalKey<FormState>();
  late int? _team = widget.play.teamSize;
  late final _length = TextEditingController(
    text: widget.play.matchLength == null
        ? ''
        : widget.play.matchLength == Duration.zero
        ? '0'
        : '${widget.play.matchLength!.inMinutes}:${(widget.play.matchLength!.inSeconds % 60).toString().padLeft(2, '0')}',
  );
  late final _limit = TextEditingController(
    text: widget.play.pointsLimit?.toString() ?? '',
  );
  late List<ScoringAction>? _actions = widget.play.actions;

  @override
  void dispose() {
    _length.dispose();
    _limit.dispose();
    super.dispose();
  }

  Future<void> _addAction() async {
    final added = await editAction(
      context,
      others: [for (final a in _actions!) a.label],
    );
    if (added != null) setState(() => _actions = [..._actions!, added]);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final core = CoreLocalizations.of(context);
    final own = _actions;
    return FullScreenForm(
      title: Text(l10n.testVariantTitle(widget.label)),
      content: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DropdownButtonFormField<int?>(
              initialValue: _team,
              decoration: InputDecoration(labelText: l10n.testFormatTitle),
              items: [
                DropdownMenuItem(value: null, child: Text(l10n.testAsTheTest)),
                DropdownMenuItem(
                  value: 1,
                  child: Text(l10n.categoryIndividual),
                ),
                for (final n in [2, 3, 4, 5])
                  DropdownMenuItem(value: n, child: Text(l10n.testTeamsOf(n))),
              ],
              onChanged: (v) => setState(() => _team = v),
            ),
            ..._rules(l10n),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.testVariantOwnActions),
              value: own != null,
              onChanged: (on) => setState(
                () => _actions = on ? [...widget.baseActions] : null,
              ),
            ),
            if (own != null) ..._ownActions(l10n, own),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(core.cancel),
        ),
        FilledButton(onPressed: () => _done(own), child: Text(core.save)),
      ],
    );
  }

  List<Widget> _ownActions(AppLocalizations l10n, List<ScoringAction> own) => [
    for (final a in {...widget.baseActions, ...own})
      CheckboxListTile(
        contentPadding: EdgeInsets.zero,
        dense: true,
        value: own.any((x) => x.label == a.label),
        title: Text('${a.value > 0 ? '+' : ''}${a.value} ${a.label}'),
        onChanged: (on) => setState(
          () => _actions = on!
              ? [...own, a]
              : [
                  for (final x in own)
                    if (x.label != a.label) x,
                ],
        ),
      ),
    Align(
      alignment: AlignmentDirectional.centerStart,
      child: TextButton.icon(
        onPressed: _addAction,
        icon: const Icon(Icons.add),
        label: Text(l10n.testAddAction),
      ),
    ),
  ];

  void _done(List<ScoringAction>? own) {
    if (!_form.currentState!.validate()) return;
    Navigator.of(context).pop(
      TestPlay(
        category: widget.play.category,
        teamSize: _team,
        matchLength: _length.text.trim().isEmpty
            ? null
            : parseTestLength(_length.text),
        pointsLimit: _limit.text.trim().isEmpty
            ? null
            : parsePointsLimit(_limit.text, max: 100),
        actions: own == null || own.isEmpty ? null : own,
      ),
    );
  }

  List<Widget> _rules(AppLocalizations l10n) => [
    TextFormField(
      controller: _length,
      decoration: InputDecoration(
        labelText: l10n.testLength,
        helperText: l10n.testVariantEmptyHint,
      ),
      validator: (v) => (v ?? '').trim().isEmpty || parseTestLength(v!) != null
          ? null
          : l10n.testLengthInvalid,
    ),
    TextFormField(
      controller: _limit,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        labelText: l10n.testLimit,
        helperText: l10n.testVariantEmptyHint,
      ),
      validator: (v) =>
          (v ?? '').trim().isEmpty || parsePointsLimit(v!, max: 100) != null
          ? null
          : l10n.settingsPointsLimitInvalid,
    ),
  ];
}
