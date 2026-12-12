import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

import '../../../core/count_stepper.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/event_test.dart';
import '../../events/data/settings_input.dart';
import '../../match/data/scoring.dart';
import 'action_dialog.dart';

/// A category a test can name: its key ([TestPlay.category]) and what the club reads.
typedef TestCategory = ({String key, String label});

/// «Cómo se compite» (docs/producto/asistente-eventos.md): alone or in teams, group sizes, a
/// return leg, a mat per group or the free mats, and whether helpers may fill with wildcards.
class TestFormatSection extends StatelessWidget {
  const TestFormatSection({
    super.key,
    required this.format,
    required this.onChanged,
    this.wildcards,
    this.onWildcards,
  });

  final TestFormat format;
  final ValueChanged<TestFormat> onChanged;

  /// Event-wide: shown with the format, the only place it is set.
  final bool? wildcards;
  final ValueChanged<bool>? onWildcards;

  Widget _stepper(
    AppLocalizations l10n,
    String label,
    int value,
    int min,
    int max,
    ValueChanged<int> onChanged,
  ) => CountStepper(
    label: label,
    value: value,
    min: min,
    max: max,
    lessTooltip: l10n.categoryGroupLess(label),
    moreTooltip: l10n.categoryGroupMore(label),
    onChanged: onChanged,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final f = format;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s,
      children: [
        Semantics(
          header: true,
          child: Text(
            l10n.testFormatTitle,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        SegmentedButton<bool>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment(value: false, label: Text(l10n.categoryIndividual)),
            ButtonSegment(value: true, label: Text(l10n.testFormatTeams)),
          ],
          selected: {f.teamSize != null},
          onSelectionChanged: (s) =>
              onChanged(f.copyWith(teamSize: () => s.first ? 3 : null)),
        ),
        if (f.teamSize != null)
          _stepper(l10n, l10n.testTeamSize, f.teamSize!, 2, 5, (v) {
            onChanged(f.copyWith(teamSize: () => v));
          }),
        _stepper(l10n, l10n.testGroupsFrom, f.minGroupSize, 2, 8, (v) {
          onChanged(
            f.copyWith(
              minGroupSize: v,
              maxGroupSize: v > f.maxGroupSize ? v : null,
            ),
          );
        }),
        _stepper(l10n, l10n.testGroupsTo, f.maxGroupSize, 2, 8, (v) {
          onChanged(
            f.copyWith(
              maxGroupSize: v,
              minGroupSize: v < f.minGroupSize ? v : null,
            ),
          );
        }),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.categoryReturnLeg),
          subtitle: Text(l10n.testReturnLegHint),
          value: f.returnLeg,
          onChanged: (v) => onChanged(f.copyWith(returnLeg: v)),
        ),
        Text(l10n.testMatsTitle, style: Theme.of(context).textTheme.labelLarge),
        SegmentedButton<bool>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment(value: false, label: Text(l10n.testMatsOwn)),
            ButtonSegment(value: true, label: Text(l10n.testMatsShared)),
          ],
          selected: {f.sharedMats},
          onSelectionChanged: (s) => onChanged(f.copyWith(sharedMats: s.first)),
        ),
        if (wildcards != null)
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.testWildcards),
            subtitle: Text(l10n.testWildcardsHint),
            value: wildcards!,
            onChanged: onWildcards,
          ),
      ],
    );
  }
}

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
                      final edited = await showDialog<TestPlay>(
                        context: context,
                        builder: (_) => _VariantDialog(
                          label: c.label,
                          play: byKey[c.key]!,
                          baseActions: baseActions,
                        ),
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
    return AlertDialog(
      title: Text(l10n.testVariantTitle(widget.label)),
      scrollable: true,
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
            TextFormField(
              controller: _length,
              decoration: InputDecoration(
                labelText: l10n.testLength,
                helperText: l10n.testVariantEmptyHint,
              ),
              validator: (v) =>
                  (v ?? '').trim().isEmpty || parseTestLength(v!) != null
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
                  (v ?? '').trim().isEmpty ||
                      parsePointsLimit(v!, max: 100) != null
                  ? null
                  : l10n.settingsPointsLimitInvalid,
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.testVariantOwnActions),
              value: own != null,
              onChanged: (on) => setState(
                () => _actions = on ? [...widget.baseActions] : null,
              ),
            ),
            if (own != null) ...[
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
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(core.cancel),
        ),
        FilledButton(
          onPressed: () {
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
          },
          child: Text(core.save),
        ),
      ],
    );
  }
}
