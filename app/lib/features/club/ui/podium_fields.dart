import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

import '../../../core/count_stepper.dart';
import '../../../core/medal.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/podium_rules.dart';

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
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final v = value;
    final change = onChanged;
    Widget stepper(
      int place,
      String label,
      int count,
      PodiumRules Function(int) next,
    ) {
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
        onChanged: (n) => change?.call(next(n)),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.l,
      children: [
        _Panel(
          framed: framed,
          title: l10n.podiumMedalsTitle,
          hint: l10n.podiumMedalsHint,
          children: [
            stepper(
              1,
              l10n.podiumFirstsLabel,
              v.firsts,
              (n) => v.copyWith(firsts: n),
            ),
            const Divider(height: 1),
            stepper(
              2,
              l10n.podiumSecondsLabel,
              v.seconds,
              (n) => v.copyWith(seconds: n),
            ),
            const Divider(height: 1),
            stepper(
              3,
              l10n.podiumThirdsLabel,
              v.thirds,
              (n) => v.copyWith(thirds: n),
            ),
            const SizedBox(height: AppSpacing.s),
            _Example(rules: v),
          ],
        ),
        _Panel(
          framed: framed,
          title: l10n.podiumTieTitle,
          children: [
            RadioGroup<TieRule>(
              groupValue: v.tie,
              onChanged: (t) => change?.call(v.copyWith(tie: t)),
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
                    _TieOption(
                      rule: t,
                      selected: v.tie == t,
                      enabled: change != null,
                      child: t == TieRule.criteria && v.tie == t
                          ? _Criteria(rules: v.sendable, onChanged: change)
                          : null,
                    ),
                ],
              ),
            ),
          ],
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

/// How a group of 4 and one of 3 end with these medals, ties aside.
class _Example extends StatelessWidget {
  const _Example({required this.rules});

  final PodiumRules rules;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    String group(int size) {
      final medals = [
        for (var i = 0; i < size; i++)
          switch (rules.medal(i)) {
            0 => l10n.podiumNoMedal,
            final m => l10n.standingsPlace(m),
          },
      ];
      return l10n.listTwo(medals.sublist(0, size - 1).join(', '), medals.last);
    }

    return Container(
      padding: const EdgeInsets.all(AppSpacing.m),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppRadius.s),
      ),
      child: Text(l10n.podiumExample(group(4), group(3))),
    );
  }
}

class _TieOption extends StatelessWidget {
  const _TieOption({
    required this.rule,
    required this.selected,
    required this.enabled,
    this.child,
  });

  final TieRule rule;
  final bool selected;
  final bool enabled;

  /// Under the chosen option, what it needs: the criteria.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: selected && child != null
            ? scheme.primaryContainer.withValues(alpha: .45)
            : null,
        borderRadius: BorderRadius.circular(AppRadius.m),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RadioListTile<TieRule>(
            value: rule,
            enabled: enabled,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.m),
            ),
            title: Text(
              tieText(l10n, rule),
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: Text(_tieHint(l10n, rule)),
          ),
          if (child case final child?)
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppSpacing.xxl,
                0,
                AppSpacing.m,
                AppSpacing.m,
              ),
              child: child,
            ),
        ],
      ),
    );
  }
}

/// The criteria in order, each to move up or remove, the ones left to add, and what a tie that
/// survives them all does.
class _Criteria extends StatelessWidget {
  const _Criteria({required this.rules, required this.onChanged});

  final PodiumRules rules;
  final ValueChanged<PodiumRules>? onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final list = rules.criteria;
    final change = onChanged;
    void set(List<TieCriterion> criteria) =>
        change?.call(rules.copyWith(criteria: criteria));
    final left = [
      for (final c in TieCriterion.values)
        if (!list.contains(c)) c,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, c) in list.indexed) ...[
          Row(
            children: [
              SizedBox(
                width: 28,
                child: Text(
                  '${i + 1}',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Expanded(child: Text(criterionText(l10n, c))),
              IconButton(
                tooltip: l10n.criterionUp(criterionText(l10n, c)),
                icon: const Icon(Icons.arrow_upward),
                onPressed: change == null || i == 0
                    ? null
                    : () => set(
                        [...list]
                          ..removeAt(i)
                          ..insert(i - 1, c),
                      ),
              ),
              IconButton(
                tooltip: l10n.criterionRemove(criterionText(l10n, c)),
                icon: const Icon(Icons.close),
                onPressed: change == null || list.length == 1
                    ? null
                    : () => set([...list]..removeAt(i)),
              ),
            ],
          ),
          const Divider(height: 1),
        ],
        if (left.isNotEmpty)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: MenuAnchor(
              menuChildren: [
                for (final c in left)
                  MenuItemButton(
                    onPressed: () => set([...list, c]),
                    child: Text(criterionText(l10n, c)),
                  ),
              ],
              builder: (context, menu, _) => TextButton.icon(
                style: TextButton.styleFrom(
                  minimumSize: const Size(0, AppSizes.touchTarget),
                ),
                icon: const Icon(Icons.add),
                label: Text(l10n.criterionAdd),
                onPressed: change == null
                    ? null
                    : () => menu.isOpen ? menu.close() : menu.open(),
              ),
            ),
          ),
        const SizedBox(height: AppSpacing.s),
        DropdownButtonFormField<TieRule>(
          initialValue: rules.fallback ?? TieRule.club,
          isExpanded: true,
          decoration: InputDecoration(labelText: l10n.tieStillTied),
          items: [
            for (final t in [TieRule.club, TieRule.match, TieRule.share])
              DropdownMenuItem(value: t, child: Text(tieText(l10n, t))),
          ],
          onChanged: change == null
              ? null
              : (t) => change(rules.copyWith(fallback: t)),
        ),
      ],
    );
  }
}
