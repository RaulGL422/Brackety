import 'package:flutter/material.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../data/debug_api.dart';

// shortcut: groups by scenario name; a new scenario lands in «Otros» until it is added here.
const _competition = {
  'trofeo-navidad',
  'trofeo-navidad-grupos',
  'yoseikan-f1',
  'grappling',
};
const _accounts = {
  'accounts',
  'google',
  'unverified',
  'account-settings',
  'superadmin',
};

Set<String>? _groupOf(Scenario s) => _competition.contains(s.name)
    ? _competition
    : _accounts.contains(s.name)
    ? _accounts
    : null;

/// Scenarios folded by category: competition open, the rest closed.
class ScenarioGroups extends StatelessWidget {
  const ScenarioGroups({
    super.key,
    required this.scenarios,
    required this.onLoad,
  });

  final List<Scenario> scenarios;
  final void Function(Scenario) onLoad;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        for (final (group, title) in [
          (_competition, l10n.debugGroupCompetition),
          (_accounts, l10n.debugGroupAccounts),
          (null, l10n.debugGroupOther),
        ])
          if (scenarios.where((s) => _groupOf(s) == group) case final inGroup
              when inGroup.isNotEmpty)
            ExpansionTile(
              title: Text('$title (${inGroup.length})'),
              initiallyExpanded: group == _competition,
              tilePadding: EdgeInsets.zero,
              children: [
                for (final s in inGroup)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(s.name),
                    subtitle: Text(s.description),
                    trailing: FilledButton.tonal(
                      onPressed: () => onLoad(s),
                      child: Text(l10n.debugLoad),
                    ),
                  ),
              ],
            ),
      ],
    );
  }
}
