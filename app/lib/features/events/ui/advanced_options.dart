import 'package:flutter/material.dart';

import '../../../l10n/gen/app_localizations.dart';

/// What few events need, folded away (docs/producto/montar-evento.md): the same block when the
/// event is created and in its settings. [extra]: what a league adds below.
class AdvancedOptions extends StatelessWidget {
  const AdvancedOptions({
    super.key,
    required this.multipleTests,
    required this.teamCategories,
    required this.wildcards,
    required this.onChanged,
    this.sharedMats,
    this.extra = const [],
    this.initiallyExpanded = false,
  });

  final bool multipleTests;
  final bool teamCategories;
  final bool wildcards;

  /// «Elegir por categoría cómo van a los tapices»: only in the event's settings, null hides it.
  final bool? sharedMats;

  /// With the value that changed; null while saving.
  final void Function({
    bool? multipleTests,
    bool? teamCategories,
    bool? wildcards,
    bool? sharedMats,
  })?
  onChanged;
  final List<Widget> extra;
  final bool initiallyExpanded;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final change = onChanged;
    return ExpansionTile(
      tilePadding: EdgeInsets.zero,
      childrenPadding: EdgeInsets.zero,
      initiallyExpanded: initiallyExpanded,
      shape: const Border(),
      collapsedShape: const Border(),
      title: Text(l10n.advancedOptions),
      subtitle: Text(l10n.advancedOptionsSummary),
      children: [
        _Option(
          value: multipleTests,
          title: l10n.optionMultipleTests,
          hint: l10n.optionMultipleTestsHint,
          onChanged: change == null ? null : (v) => change(multipleTests: v),
        ),
        _Option(
          value: teamCategories,
          title: l10n.optionTeamCategories,
          hint: l10n.optionTeamCategoriesHint,
          onChanged: change == null ? null : (v) => change(teamCategories: v),
        ),
        _Option(
          value: wildcards,
          title: l10n.optionWildcards,
          hint: l10n.optionWildcardsHint,
          onChanged: change == null ? null : (v) => change(wildcards: v),
        ),
        if (sharedMats case final shared?)
          _Option(
            value: shared,
            title: l10n.optionSharedMats,
            hint: l10n.optionSharedMatsHint,
            onChanged: change == null ? null : (v) => change(sharedMats: v),
          ),
        ...extra,
      ],
    );
  }
}

class _Option extends StatelessWidget {
  const _Option({
    required this.value,
    required this.title,
    required this.hint,
    required this.onChanged,
  });

  final bool value;
  final String title;
  final String hint;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) => CheckboxListTile(
    value: value,
    onChanged: onChanged == null ? null : (v) => onChanged!(v ?? false),
    title: Text(title),
    subtitle: Text(hint),
    controlAffinity: ListTileControlAffinity.leading,
    contentPadding: EdgeInsets.zero,
  );
}
