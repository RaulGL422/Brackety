import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/gen/app_localizations.dart';
import '../../../appearance/state/theme_mode_provider.dart';
import 'settings_section.dart';

/// The theme as three tiles, each a small picture of how it looks (Raul's canvas, 2026-11-26).
class AppearanceSection extends ConsumerWidget {
  const AppearanceSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final selected = ref.watch(themeModeProvider);
    return SettingsGroup(
      title: l10n.settingsAppearance,
      children: [
        Row(
          children: [
            for (final (i, mode) in ThemeMode.values.indexed) ...[
              if (i > 0) const SizedBox(width: AppSpacing.s),
              Expanded(
                child: _ThemeTile(
                  mode: mode,
                  selected: mode == selected,
                  onTap: () =>
                      ref.read(themeModeProvider.notifier).select(mode),
                ),
              ),
            ],
          ],
        ),
        SettingsNote(l10n.settingsAppearanceNote),
      ],
    );
  }
}

final _light = lightTheme().colorScheme.surface;
final _dark = darkTheme().colorScheme.surface;

class _ThemeTile extends StatelessWidget {
  const _ThemeTile({
    required this.mode,
    required this.selected,
    required this.onTap,
  });

  final ThemeMode mode;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final name = switch (mode) {
      ThemeMode.system => l10n.themeSystem,
      ThemeMode.light => l10n.themeLight,
      ThemeMode.dark => l10n.themeDark,
    };
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      child: Material(
        color: scheme.surfaceContainerLowest,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.l),
          side: selected
              ? BorderSide(color: scheme.onSurface, width: 2)
              : BorderSide(color: scheme.outlineVariant),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.s),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Swatch(mode),
                const SizedBox(height: AppSpacing.s),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (selected) ...[
                      const Icon(Icons.check, size: 16),
                      const SizedBox(width: AppSpacing.xs),
                    ],
                    Flexible(
                      child: Text(
                        name,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A small picture of the theme; System, which follows the device, is half of each.
class _Swatch extends StatelessWidget {
  const _Swatch(this.mode);

  final ThemeMode mode;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Container(
      height: 56,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.s),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
        color: mode == ThemeMode.dark ? _dark : _light,
        gradient: mode == ThemeMode.system
            ? LinearGradient(
                colors: [_light, _light, _dark, _dark],
                stops: const [0, 0.5, 0.5, 1],
              )
            : null,
      ),
    ),
  );
}
