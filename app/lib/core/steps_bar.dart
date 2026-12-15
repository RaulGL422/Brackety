import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

import '../l10n/gen/app_localizations.dart';

/// The steps of a flow as a line at the top: where the person is and what follows.
class StepsBar extends StatelessWidget {
  const StepsBar({
    super.key,
    required this.names,
    required this.current,
    this.onBack,
  });

  final List<String> names;
  final int current;

  /// Back to an earlier step by tapping it; null where it cannot go back.
  final ValueChanged<int>? onBack;

  @override
  Widget build(BuildContext context) {
    // A narrow phone names only the step it is on; the others keep their number.
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.l,
        AppSpacing.l,
        AppSpacing.l,
        0,
      ),
      child: LayoutBuilder(
        builder: (context, box) => Row(
          children: [
            for (var i = 0; i < names.length; i++) ...[
              if (i > 0)
                const Expanded(
                  child: Divider(indent: AppSpacing.s, endIndent: AppSpacing.s),
                ),
              _Step(
                index: i,
                names: names,
                on: i == current,
                compact: box.maxWidth < 560,
                onTap: i < current && onBack != null ? () => onBack!(i) : null,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({
    required this.index,
    required this.names,
    required this.on,
    required this.compact,
    this.onTap,
  });

  final int index;
  final List<String> names;
  final bool on;
  final bool compact;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final content = Row(
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.s,
      children: [
        CircleAvatar(
          radius: 14,
          backgroundColor: on
              ? theme.colorScheme.primary
              : theme.colorScheme.surfaceContainerHighest,
          foregroundColor: on
              ? theme.colorScheme.onPrimary
              : theme.colorScheme.onSurfaceVariant,
          child: Text(
            '${index + 1}',
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
        if (on || !compact)
          Text(
            names[index],
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: on ? FontWeight.w700 : FontWeight.w500,
              color: on ? null : theme.colorScheme.onSurfaceVariant,
            ),
          ),
      ],
    );
    return Semantics(
      selected: on,
      label: AppLocalizations.of(context)
          .importStepOf(index + 1, names.length, names[index]),
      excludeSemantics: true,
      child: onTap == null
          ? content
          : InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(AppRadius.s),
              child: content,
            ),
    );
  }
}
