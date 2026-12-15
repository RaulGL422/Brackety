import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/mat_overview.dart';
import '../../events/state/club_providers.dart';

/// Where the next group goes, as a list with each mat's load: "Automatic" (the mat free first,
/// chosen by the server) or any mat in use, with or without a mat manager yet. A disabled mat is
/// listed, struck through, and cannot be picked.
class MatList extends ConsumerWidget {
  const MatList({
    super.key,
    required this.eventId,
    required this.matId,
    required this.onChanged,
  });

  final String eventId;

  /// Null = automatic.
  final String? matId;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final mats = ref.watch(matsOverviewProvider(eventId)).value ?? const [];
    // A mat that disappeared (removed by the club) falls back to automatic.
    final value = mats.any((m) => m.id == matId) ? matId : null;
    return Semantics(
      label: l10n.matPickerLabel,
      container: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border.all(color: scheme.outlineVariant),
          borderRadius: BorderRadius.circular(AppRadius.m),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.m),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _MatRow(
                title: l10n.matAuto,
                detail: l10n.matAutoOption,
                selected: value == null,
                onTap: () => onChanged(null),
              ),
              for (final m in mats)
                _MatRow(
                  title: l10n.matTitle(m.number),
                  detail: _detail(l10n, m),
                  load: m.disabledAt == null ? m.pendingMatches : null,
                  selected: m.id == value,
                  onTap: m.disabledAt == null ? () => onChanged(m.id) : null,
                  divided: true,
                ),
            ],
          ),
        ),
      ),
    );
  }

  String _detail(AppLocalizations l10n, MatOverview mat) =>
      mat.disabledAt != null
      ? l10n.matNoGroups
      : l10n.matManagerGroups(
          mat.matManager ?? l10n.matNoMatManager,
          mat.groups,
        );
}

class _MatRow extends StatelessWidget {
  const _MatRow({
    required this.title,
    required this.detail,
    required this.selected,
    required this.onTap,
    this.load,
    this.divided = false,
  });

  final String title;
  final String detail;

  /// Matches still to fight on it; null for automatic and a disabled mat.
  final int? load;
  final bool selected;

  /// Null for a disabled mat.
  final VoidCallback? onTap;
  final bool divided;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final colors = BracketyColors.of(context);
    final off = onTap == null;
    final ink = off
        ? scheme.onSurfaceVariant
        : selected
        ? colors.onActionContainer
        : scheme.onSurface;
    final sub = selected ? colors.onActionContainer : scheme.onSurfaceVariant;
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      enabled: !off,
      button: true,
      child: Material(
        color: selected ? colors.actionContainer : Colors.transparent,
        shape: divided
            ? Border(top: BorderSide(color: scheme.outlineVariant))
            : null,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.m,
                vertical: AppSpacing.xs,
              ),
              child: Row(
                spacing: AppSpacing.m,
                children: [
                  _Radio(selected: selected, off: off, color: ink),
                  Expanded(
                    child: _TwoLines(
                      top: title,
                      bottom: detail,
                      ink: ink,
                      sub: sub,
                      struck: off,
                    ),
                  ),
                  if (load != null)
                    _TwoLines(
                      top: '$load',
                      bottom: l10n.matLoad,
                      ink: ink,
                      sub: sub,
                      end: true,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Radio extends StatelessWidget {
  const _Radio({
    required this.selected,
    required this.off,
    required this.color,
  });

  final bool selected;
  final bool off;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: 22,
    height: 22,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      border: Border.all(
        color: off
            ? Theme.of(context).colorScheme.outlineVariant
            : selected
            ? color
            : Theme.of(context).colorScheme.outline,
        width: selected ? 7 : 2,
      ),
    ),
  );
}

/// A bold line over a small one: a mat and its mat manager, or its load and what it counts.
class _TwoLines extends StatelessWidget {
  const _TwoLines({
    required this.top,
    required this.bottom,
    required this.ink,
    required this.sub,
    this.struck = false,
    this.end = false,
  });

  final String top;
  final String bottom;
  final Color ink;
  final Color sub;
  final bool struck;
  final bool end;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: end
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        Text(
          top,
          style: text.titleSmall?.copyWith(
            color: ink,
            fontWeight: FontWeight.w800,
            decoration: struck ? TextDecoration.lineThrough : null,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        Text(
          bottom,
          style: (end ? text.labelSmall : text.bodySmall)?.copyWith(color: sub),
        ),
      ],
    );
  }
}
