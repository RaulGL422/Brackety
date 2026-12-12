import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../club/ui/podium_fields.dart';
import '../../events/data/podium_rules.dart';
import '../data/setup_draft.dart';

/// «Medallas y empates»: the event's, and the categories with medals of their own. The same
/// fields as Ajustes → Podios. Returns whether anything changed.
Future<bool> showPodiumSheet(BuildContext context, SetupDraft draft) async {
  final result = await Navigator.of(context).push<_Podiums>(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) => _PodiumSheet(
        podium: draft.podium,
        own: {...draft.categoryPodiums},
        categories: [for (final c in draft.categories) c.name],
      ),
    ),
  );
  if (result == null) return false;
  draft
    ..podium = result.podium
    ..categoryPodiums = result.own;
  return true;
}

typedef _Podiums = ({PodiumRules podium, Map<String, PodiumRules> own});

class _PodiumSheet extends StatefulWidget {
  const _PodiumSheet({
    required this.podium,
    required this.own,
    required this.categories,
  });

  final PodiumRules podium;
  final Map<String, PodiumRules> own;
  final List<String> categories;

  @override
  State<_PodiumSheet> createState() => _PodiumSheetState();
}

class _PodiumSheetState extends State<_PodiumSheet> {
  late var _podium = widget.podium;
  late final _own = widget.own;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.setupMedals),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(
              context,
            ).pop<_Podiums>((podium: _podium, own: _own)),
            child: Text(l10n.setupDone),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.readingMaxWidth),
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.l),
            children: [
              PodiumFields(
                value: _podium,
                onChanged: (v) => setState(() => _podium = v),
              ),
              if (widget.categories.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.xl),
                Semantics(
                  header: true,
                  child: Text(
                    l10n.setupMedalsByCategory,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                Text(l10n.setupMedalsByCategoryHint),
                for (final c in widget.categories) ...[
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(c),
                    subtitle: Text(
                      _own.containsKey(c)
                          ? podiumSummary(l10n, _own[c]!)
                          : l10n.setupMedalsAsEvent,
                    ),
                    value: _own.containsKey(c),
                    onChanged: (on) => setState(
                      () => on ? _own[c] = _podium : _own.remove(c),
                    ),
                  ),
                  if (_own.containsKey(c))
                    PodiumFields(
                      value: _own[c]!,
                      framed: false,
                      onChanged: (v) => setState(() => _own[c] = v),
                    ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}
