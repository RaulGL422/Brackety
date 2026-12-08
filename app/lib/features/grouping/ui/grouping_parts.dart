import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

import '../../../l10n/gen/app_localizations.dart';

/// On a phone, who still has no group and the groups made are two tabs: one list at a time.
class GroupingTabs extends StatelessWidget {
  const GroupingTabs({
    super.key,
    required this.showDone,
    required this.free,
    required this.done,
    required this.onChanged,
  });

  final bool showDone;
  final int free;
  final int done;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Theme.of(context).colorScheme.outlineVariant,
          ),
        ),
      ),
      child: Row(
        children: [
          _Tab(
            label: l10n.groupingTabFree,
            count: free,
            on: !showDone,
            onTap: () => onChanged(false),
          ),
          _Tab(
            label: l10n.groupingTabDone,
            count: done,
            on: showDone,
            onTap: () => onChanged(true),
          ),
        ],
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.label,
    required this.count,
    required this.on,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final color = on ? scheme.onSurface : scheme.onSurfaceVariant;
    return Expanded(
      child: Semantics(
        selected: on,
        button: true,
        label: '$label, $count',
        excludeSemantics: true,
        child: InkWell(
          onTap: onTap,
          child: Container(
            height: 52,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: on ? scheme.onSurface : Colors.transparent,
                  width: 3,
                ),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: AppSpacing.s,
              children: [
                Flexible(
                  child: Text(
                    label,
                    overflow: TextOverflow.ellipsis,
                    style: text.titleSmall?.copyWith(
                      color: color,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Container(
                  constraints: const BoxConstraints(minWidth: 24),
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  decoration: BoxDecoration(
                    border: Border.all(color: color, width: 1.5),
                    borderRadius: BorderRadius.circular(AppRadius.s),
                  ),
                  child: Text(
                    '$count',
                    textAlign: TextAlign.center,
                    style: text.labelMedium?.copyWith(color: color),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// «Por edad» beside the title: on, it is filled and ticked; off, only outlined.
class ByAgeButton extends StatelessWidget {
  const ByAgeButton({super.key, required this.on, required this.onChanged});

  final bool on;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final label = Text(l10n.groupingByAge, semanticsLabel: l10n.splitByAge);
    return Semantics(
      toggled: on,
      child: on
          ? FilledButton.icon(
              // Ink, not the action colour: it is a state, like a ticked box.
              style: FilledButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.onSurface,
                foregroundColor: Theme.of(context).colorScheme.surface,
              ),
              onPressed: () => onChanged(false),
              icon: const Icon(Icons.check, size: 18),
              label: label,
            )
          : OutlinedButton(onPressed: () => onChanged(true), child: label),
    );
  }
}

/// On a wide screen, beside the list: the new group always unfolded, then the groups made.
class GroupingSide extends StatelessWidget {
  const GroupingSide({
    super.key,
    required this.panel,
    required this.done,
    required this.doneCount,
  });

  final Widget? panel;
  final Widget done;
  final int doneCount;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surfaceContainerLowest,
      shape: Border(left: BorderSide(color: scheme.outlineVariant)),
      child: ListView(
        children: [
          ?panel,
          if (panel != null) const Divider(),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.l),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.s,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    '${l10n.groupingTabDone} · $doneCount',
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                ),
                done,
              ],
            ),
          ),
        ],
      ),
    );
  }
}
