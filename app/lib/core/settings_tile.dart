import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

import '../l10n/gen/app_localizations.dart';

/// The heading of a group of settings pages, in an index.
class SettingsGroupHeading extends StatelessWidget {
  const SettingsGroupHeading(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: AppSpacing.s,
      ),
      child: Semantics(
        header: true,
        child: Text(
          text,
          style: theme.textTheme.titleSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

/// A page of the index: its icon in a square, its name and what it holds now. Selected (wide
/// windows), an action-coloured bar on its edge as well as the fill.
class SettingsTile extends StatelessWidget {
  const SettingsTile({
    super.key,
    this.icon,
    required this.title,
    required this.hint,
    required this.selected,
    required this.onTap,
  });

  final IconData? icon;
  final String title;
  final String hint;
  final bool selected;

  /// Null: it only says what it holds.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = BracketyColors.of(context);
    return Material(
      color: selected ? colors.actionContainer : Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Semantics(
          selected: selected,
          button: onTap != null,
          child: Container(
            constraints: const BoxConstraints(minHeight: 64),
            decoration: BoxDecoration(
              border: BorderDirectional(
                start: BorderSide(
                  color: selected ? colors.action : Colors.transparent,
                  width: 4,
                ),
              ),
            ),
            padding: const EdgeInsetsDirectional.fromSTEB(
              AppSpacing.m,
              AppSpacing.m,
              AppSpacing.m,
              AppSpacing.m,
            ),
            child: Row(
              children: [
                if (icon != null) ...[
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: selected
                          ? colors.action
                          : scheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(AppRadius.l),
                    ),
                    child: Icon(
                      icon,
                      size: 22,
                      color: selected ? colors.onAction : scheme.onSurface,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.m),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: selected ? colors.onActionContainer : null,
                        ),
                      ),
                      Text(
                        hint,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: selected
                              ? colors.onActionContainer
                              : scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                if (onTap != null)
                  Icon(
                    Icons.chevron_right,
                    color: selected
                        ? colors.onActionContainer
                        : scheme.onSurfaceVariant,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// «Volver al índice» over a settings page on a narrow window.
class SettingsBackToIndex extends StatelessWidget {
  const SettingsBackToIndex({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: AppSpacing.s, top: AppSpacing.xs),
    child: Align(
      alignment: AlignmentDirectional.centerStart,
      child: TextButton.icon(
        style: TextButton.styleFrom(
          minimumSize: const Size(0, AppSizes.touchTarget),
        ),
        icon: const Icon(Icons.arrow_back),
        label: Text(AppLocalizations.of(context).settingsBackToIndex),
        onPressed: onPressed,
      ),
    ),
  );
}
