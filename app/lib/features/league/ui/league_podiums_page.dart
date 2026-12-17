import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/count_stepper.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../data/league_models.dart';
import 'league_actions.dart';

/// «Podios y clasificación» in the league's settings: the podium of every category, those
/// categories with their own, and whether there are also standings of every category together.
class LeaguePodiumsPage extends ConsumerStatefulWidget {
  const LeaguePodiumsPage({
    super.key,
    required this.eventId,
    required this.league,
  });

  final String eventId;
  final League league;

  @override
  ConsumerState<LeaguePodiumsPage> createState() => _LeaguePodiumsPageState();
}

class _LeaguePodiumsPageState extends ConsumerState<LeaguePodiumsPage> {
  late var _podium = widget.league.podium;
  late var _global = widget.league.globalStandings;

  /// Category name → its own podium; categories left out use [_podium].
  late final _own = {
    for (final c in widget.league.categoryPodiums) c.categoryName: c.podium,
  };
  var _saving = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.leaguePodium, style: text.titleSmall),
        Text(l10n.leaguePodiumHint, style: text.bodySmall),
        const SizedBox(height: AppSpacing.s),
        _PodiumPicker(
          podium: _podium,
          onChanged: (p) => setState(() => _podium = p),
        ),
        const SizedBox(height: AppSpacing.m),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.leagueGlobalStandings),
          subtitle: Text(l10n.leagueGlobalStandingsHint),
          value: _global,
          onChanged: (v) => setState(() => _global = v),
        ),
        if (widget.league.categoryNames.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.l),
          Text(l10n.leagueCategoryPodiums, style: text.titleSmall),
          Text(l10n.leagueCategoryPodiumsHint, style: text.bodySmall),
          for (final category in widget.league.categoryNames)
            _CategoryPodium(
              category: category,
              general: _podium,
              own: _own[category],
              onChanged: (p) => setState(
                () => p == null ? _own.remove(category) : _own[category] = p,
              ),
            ),
        ],
        LeagueSaveButton(saving: _saving, onPressed: _save),
      ],
    );
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    await changeLeague(
      context,
      ref,
      widget.eventId,
      (r) => r.save(
        widget.eventId,
        name: widget.league.name,
        podium: _podium,
        globalStandings: _global,
        categoryPodiums: [
          for (final MapEntry(:key, :value) in _own.entries)
            CategoryPodium(categoryName: key, podium: value),
        ],
      ),
    );
    if (mounted) setState(() => _saving = false);
  }
}

/// The usual podiums, one tap each: 1 gold, 1 silver and 1 bronze, or 1·1·2 (two bronzes, as in
/// martial arts).
const _presets = [
  Podium(firsts: 1, seconds: 1, thirds: 1),
  Podium(firsts: 1, seconds: 1, thirds: 2),
];

bool _same(Podium a, Podium b) =>
    a.firsts == b.firsts && a.seconds == b.seconds && a.thirds == b.thirds;

String _short(Podium p) => '${p.firsts}·${p.seconds}·${p.thirds}';

/// The usual podiums as chips, or "Other" with a counter per metal.
class _PodiumPicker extends StatefulWidget {
  const _PodiumPicker({
    super.key,
    required this.podium,
    required this.onChanged,
  });

  final Podium podium;
  final ValueChanged<Podium> onChanged;

  @override
  State<_PodiumPicker> createState() => _PodiumPickerState();
}

class _PodiumPickerState extends State<_PodiumPicker> {
  late var _other = !_presets.any((p) => _same(p, widget.podium));

  // 0 to 10 of one metal; [podium] builds the podium with the new count.
  Widget _medal(
    AppLocalizations l10n,
    String metal,
    int value,
    Podium Function(int) podium,
  ) => CountStepper(
    label: metal,
    value: value,
    min: 0,
    max: 10,
    lessTooltip: l10n.podiumLess(metal),
    moreTooltip: l10n.podiumMore(metal),
    onChanged: (v) => widget.onChanged(podium(v)),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final podium = widget.podium;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: AppSpacing.s,
          runSpacing: AppSpacing.s,
          children: [
            for (final preset in _presets)
              ChoiceChip(
                label: Text(
                  l10n.podiumPreset(
                    preset.firsts,
                    preset.seconds,
                    preset.thirds,
                  ),
                ),
                selected: !_other && _same(preset, podium),
                onSelected: (_) {
                  setState(() => _other = false);
                  widget.onChanged(preset);
                },
              ),
            ChoiceChip(
              label: Text(l10n.podiumOther),
              selected: _other,
              onSelected: (_) => setState(() => _other = true),
            ),
          ],
        ),
        if (_other) ...[
          const SizedBox(height: AppSpacing.s),
          _medal(l10n, l10n.medalGold, podium.firsts, (v) {
            return Podium(
              firsts: v,
              seconds: podium.seconds,
              thirds: podium.thirds,
            );
          }),
          _medal(l10n, l10n.medalSilver, podium.seconds, (v) {
            return Podium(
              firsts: podium.firsts,
              seconds: v,
              thirds: podium.thirds,
            );
          }),
          _medal(l10n, l10n.medalBronze, podium.thirds, (v) {
            return Podium(
              firsts: podium.firsts,
              seconds: podium.seconds,
              thirds: v,
            );
          }),
        ],
      ],
    );
  }
}

/// One category: the general podium (most of them) or its own, said at a glance.
class _CategoryPodium extends StatelessWidget {
  const _CategoryPodium({
    required this.category,
    required this.general,
    required this.own,
    required this.onChanged,
  });

  final String category;
  final Podium general;
  final Podium? own;

  /// Null: back to the general one.
  final ValueChanged<Podium?> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final own = this.own;
    // Name over the choice: side by side they did not fit a phone.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppSpacing.s),
        Text(category, style: Theme.of(context).textTheme.titleSmall),
        DropdownButton<bool>(
          isExpanded: true,
          value: own != null,
          items: [
            DropdownMenuItem(
              value: false,
              child: Text(l10n.podiumAsGeneral(_short(general))),
            ),
            DropdownMenuItem(value: true, child: Text(l10n.podiumOwn)),
          ],
          onChanged: (custom) => onChanged(custom! ? general : null),
        ),
        if (own != null)
          Padding(
            padding: const EdgeInsets.only(
              left: AppSpacing.l,
              bottom: AppSpacing.s,
            ),
            child: _PodiumPicker(
              key: ValueKey(category),
              podium: own,
              onChanged: onChanged,
            ),
          ),
      ],
    );
  }
}
