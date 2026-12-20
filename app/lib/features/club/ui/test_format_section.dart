import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

import '../../../core/count_stepper.dart';
import '../../../core/settings_style.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/event_test.dart';
import 'choice_tile.dart';

/// «Cómo se compite» (docs/producto/asistente-eventos.md): alone or in teams. With [groups], what
/// most leave as it is: group sizes, a return leg, a mat per group or the free mats.
class TestFormatSection extends StatelessWidget {
  const TestFormatSection({
    super.key,
    required this.format,
    required this.onChanged,
    this.groups = false,
  });

  final TestFormat format;
  final ValueChanged<TestFormat> onChanged;
  final bool groups;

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

  static Widget _twoWays(
    bool value,
    String off,
    String on,
    ValueChanged<bool> onChanged,
  ) => SegmentedButton<bool>(
    showSelectedIcon: false,
    segments: [
      ButtonSegment(value: false, label: Text(off)),
      ButtonSegment(value: true, label: Text(on)),
    ],
    selected: {value},
    onSelectionChanged: (s) => onChanged(s.first),
  );

  /// Group sizes, a return leg and the mats: what most leave as it is.
  Widget _groups(BuildContext context, AppLocalizations l10n, TestFormat f) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s,
      children: [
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
        _twoWays(
          f.sharedMats,
          l10n.testMatsOwn,
          l10n.testMatsShared,
          (on) => onChanged(f.copyWith(sharedMats: on)),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final f = format;
    if (groups) return _groups(context, l10n, f);
    final teams = f.teamSize != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s,
      children: [
        TwoChoices(
          first: l10n.categoryIndividual,
          firstHint: l10n.testIndividualHint,
          other: l10n.testFormatTeams,
          otherHint: l10n.testTeamsHint,
          second: teams,
          onChanged: (on) =>
              onChanged(f.copyWith(teamSize: () => on ? 3 : null)),
        ),
        Opacity(
          opacity: teams ? 1 : .55,
          child: PillStepper(
            label: l10n.testTeamSize,
            value: f.teamSize ?? 3,
            text: '${f.teamSize ?? 3}',
            min: teams ? 2 : f.teamSize ?? 3,
            max: teams ? 5 : f.teamSize ?? 3,
            lessTooltip: l10n.categoryGroupLess(l10n.testTeamSize),
            moreTooltip: l10n.categoryGroupMore(l10n.testTeamSize),
            onChanged: (v) => onChanged(f.copyWith(teamSize: () => v)),
          ),
        ),
        if (!teams)
          Text(
            l10n.testTeamsOnly,
            style: Theme.of(context).textTheme.bodySmall,
          ),
      ],
    );
  }
}
