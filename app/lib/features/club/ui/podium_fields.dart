import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

import '../../../core/count_stepper.dart';
import '../../../core/medal.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/podium_rules.dart';
import 'choice_tile.dart';
import 'podium_criteria.dart';

/// The medals of each group and what equal wins do: the event's in «Podios y empates», a
/// category's own in its editor. [onChanged] null shows them without letting them change.
class PodiumFields extends StatelessWidget {
  const PodiumFields({
    super.key,
    required this.value,
    required this.onChanged,
    this.framed = true,
  });

  final PodiumRules value;
  final ValueChanged<PodiumRules>? onChanged;

  /// Each block in its own box; false inside a dialog, which is already one.
  final bool framed;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.l,
    children: [
      _Medals(value: value, onChanged: onChanged, framed: framed),
      _Ties(value: value, onChanged: onChanged, framed: framed),
    ],
  );
}

/// Only what equal wins do, for a test's own way (the medals stay the event's).
class TieFields extends StatelessWidget {
  const TieFields({
    super.key,
    required this.value,
    required this.onChanged,
    this.framed = false,
  });

  final PodiumRules value;
  final ValueChanged<PodiumRules>? onChanged;
  final bool framed;

  @override
  Widget build(BuildContext context) =>
      _Ties(value: value, onChanged: onChanged, framed: framed);
}

/// Only the medals, for «Premios».
class MedalFields extends StatelessWidget {
  const MedalFields({super.key, required this.value, required this.onChanged});

  final PodiumRules value;
  final ValueChanged<PodiumRules>? onChanged;

  @override
  Widget build(BuildContext context) =>
      _Medals(value: value, onChanged: onChanged, framed: true);
}

/// How many of each medal: the two usual ways as chips, any other with the steppers; under them,
/// the places each medal takes.
class _Medals extends StatefulWidget {
  const _Medals({
    required this.value,
    required this.onChanged,
    required this.framed,
  });

  final PodiumRules value;
  final ValueChanged<PodiumRules>? onChanged;
  final bool framed;

  @override
  State<_Medals> createState() => _MedalsState();
}

class _MedalsState extends State<_Medals> {
  static const _usual = [(1, 1, 1), (1, 1, 2)];

  var _other = false;

  Widget _stepper(
    AppLocalizations l10n,
    int place,
    String label,
    int count,
    PodiumRules Function(int) next,
  ) {
    final v = widget.value;
    final before = switch (place) {
      1 => 0,
      2 => v.firsts,
      _ => v.firsts + v.seconds,
    };
    return CountStepper(
      leading: PlaceBadge(place: place),
      label: label,
      hint: _places(l10n, medalName(l10n, place), before, count),
      value: count,
      min: place == 1 ? 1 : 0,
      // At most 16 medals in all, as the server allows.
      max: count + PodiumRules.maxMedals - v.medals,
      lessTooltip: l10n.podiumLess(label),
      moreTooltip: l10n.podiumMore(label),
      onChanged: (n) => widget.onChanged?.call(next(n)),
    );
  }

  Widget _chips(AppLocalizations l10n, bool custom) {
    final v = widget.value;
    final current = (v.firsts, v.seconds, v.thirds);
    return Wrap(
      spacing: AppSpacing.s,
      runSpacing: AppSpacing.s,
      children: [
        for (final (firsts, seconds, thirds) in _usual)
          ChoiceChip(
            label: Text(l10n.podiumPreset(firsts, seconds, thirds)),
            selected: !custom && current == (firsts, seconds, thirds),
            onSelected: widget.onChanged == null
                ? null
                : (_) {
                    setState(() => _other = false);
                    widget.onChanged!(
                      v.copyWith(
                        firsts: firsts,
                        seconds: seconds,
                        thirds: thirds,
                      ),
                    );
                  },
          ),
        ChoiceChip(
          label: Text(l10n.podiumOther),
          selected: custom,
          onSelected: widget.onChanged == null
              ? null
              : (_) => setState(() => _other = true),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final v = widget.value;
    final current = (v.firsts, v.seconds, v.thirds);
    final custom = _other || !_usual.contains(current);
    return _Panel(
      framed: widget.framed,
      title: l10n.podiumMedalsTitle,
      hint: l10n.podiumMedalsHint,
      children: [
        _chips(l10n, custom),
        if (custom) ...[
          _stepper(
            l10n,
            1,
            l10n.podiumFirstsLabel,
            v.firsts,
            (n) => v.copyWith(firsts: n),
          ),
          const Divider(height: 1),
          _stepper(
            l10n,
            2,
            l10n.podiumSecondsLabel,
            v.seconds,
            (n) => v.copyWith(seconds: n),
          ),
          const Divider(height: 1),
          _stepper(
            l10n,
            3,
            l10n.podiumThirdsLabel,
            v.thirds,
            (n) => v.copyWith(thirds: n),
          ),
        ] else ...[
          const SizedBox(height: AppSpacing.s),
          for (final (place, before, count) in [
            (1, 0, v.firsts),
            (2, v.firsts, v.seconds),
            (3, v.firsts + v.seconds, v.thirds),
          ])
            Row(
              spacing: AppSpacing.s,
              children: [
                PlaceBadge(place: place),
                Expanded(
                  child: Text(
                    _places(l10n, medalName(l10n, place), before, count),
                  ),
                ),
              ],
            ),
        ],
      ],
    );
  }
}

/// What equal wins do, the criteria under their option.
class _Ties extends StatelessWidget {
  const _Ties({
    required this.value,
    required this.onChanged,
    required this.framed,
  });

  final PodiumRules value;
  final ValueChanged<PodiumRules>? onChanged;
  final bool framed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final v = value;
    return _Panel(
      framed: framed,
      title: l10n.podiumTieTitle,
      children: [
        RadioGroup<TieRule>(
          groupValue: v.tie,
          onChanged: (t) => onChanged?.call(v.copyWith(tie: t)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.xs,
            children: [
              for (final t in [
                TieRule.share,
                TieRule.criteria,
                TieRule.match,
                TieRule.club,
              ])
                ChoiceTile<TieRule>(
                  value: t,
                  title: tieText(l10n, t),
                  hint: _tieHint(l10n, t),
                  selected: v.tie == t,
                  enabled: onChanged != null,
                  child: t == TieRule.criteria && v.tie == t
                      ? TieCriteria(rules: v.sendable, onChanged: onChanged)
                      : null,
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// «Bronce: el 3.º y el 4.º de la clasificación» for [count] medals after [before] places.
String _places(AppLocalizations l10n, String metal, int before, int count) {
  if (count == 0) return l10n.podiumNobody(metal);
  final from = before + 1;
  final to = before + count;
  final places = switch (count) {
    1 => l10n.podiumPlaceThe(from),
    2 => l10n.listTwo(l10n.podiumPlaceThe(from), l10n.podiumPlaceThe(to)),
    _ => l10n.podiumPlaceRange(from, to),
  };
  return l10n.podiumPlaces(metal, places);
}

String tieText(AppLocalizations l10n, TieRule t) => switch (t) {
  TieRule.share => l10n.tieShare,
  TieRule.criteria => l10n.tieCriteria,
  TieRule.match => l10n.tieMatch,
  TieRule.club => l10n.tieClub,
};

String _tieHint(AppLocalizations l10n, TieRule t) => switch (t) {
  TieRule.share => l10n.tieShareHint,
  TieRule.criteria => l10n.tieCriteriaHint,
  TieRule.match => l10n.tieMatchHint,
  TieRule.club => l10n.tieClubHint,
};

String criterionText(AppLocalizations l10n, TieCriterion c) => switch (c) {
  TieCriterion.headToHead => l10n.criterionHeadToHead,
  TieCriterion.points => l10n.criterionPoints,
  TieCriterion.pointDiff => l10n.criterionPointDiff,
  TieCriterion.fewerWarnings => l10n.criterionFewerWarnings,
};

/// «1 primero, 1 segundo y 2 terceros».
String podiumSummary(AppLocalizations l10n, PodiumRules p) => l10n.listTwo(
  '${l10n.podiumFirsts(p.firsts)}, ${l10n.podiumSeconds(p.seconds)}',
  l10n.podiumThirds(p.thirds),
);

/// A white box with its title, as the other settings pages.
class _Panel extends StatelessWidget {
  const _Panel({
    required this.framed,
    required this.title,
    this.hint,
    required this.children,
  });

  final bool framed;
  final String title;
  final String? hint;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        if (hint case final hint?) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            hint,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.s),
        ...children,
      ],
    );
    if (!framed) return content;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.l),
        child: content,
      ),
    );
  }
}
