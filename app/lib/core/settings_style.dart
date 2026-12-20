import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

/// The approved look of Ajustes and its pages: cards of radius 16 and pill buttons.
class SettingsStyle extends StatelessWidget {
  const SettingsStyle({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const pill = WidgetStatePropertyAll<OutlinedBorder>(StadiumBorder());
    ButtonStyle pilled(ButtonStyle? style) =>
        (style ?? const ButtonStyle()).copyWith(shape: pill);
    return Theme(
      data: theme.copyWith(
        cardTheme: theme.cardTheme.copyWith(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: theme.colorScheme.outlineVariant),
          ),
        ),
        chipTheme: theme.chipTheme.copyWith(shape: const StadiumBorder()),
        filledButtonTheme: FilledButtonThemeData(
          style: pilled(theme.filledButtonTheme.style),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: pilled(theme.outlinedButtonTheme.style).copyWith(
            side: WidgetStatePropertyAll(
              BorderSide(color: theme.colorScheme.outline),
            ),
            foregroundColor: WidgetStatePropertyAll(
              BracketyColors.of(context).action,
            ),
          ),
        ),
      ),
      child: child,
    );
  }
}

/// A page's name and, under it, where it is: «Ajustes › El evento».
class SettingsBarTitle extends StatelessWidget {
  const SettingsBarTitle({super.key, required this.title, this.trail});

  final String title;
  final String? trail;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(title, overflow: TextOverflow.ellipsis),
        if (trail case final trail?)
          Text(
            trail,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
      ],
    );
  }
}

/// «Ajustes › a › b».
String settingsTrail(String settings, Iterable<String> steps) =>
    [settings, ...steps].join(' › ');

/// «label» over a pill «− value +».
class PillStepper extends StatelessWidget {
  const PillStepper({
    super.key,
    required this.label,
    required this.value,
    required this.text,
    required this.min,
    required this.max,
    required this.lessTooltip,
    required this.moreTooltip,
    required this.onChanged,
  });

  final String label;
  final int value;

  /// [value] as read, such as «8 años».
  final String text;
  final int min;
  final int max;
  final String lessTooltip;
  final String moreTooltip;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = BracketyColors.of(context).action;
    Widget button(String tooltip, IconData icon, int by, bool enabled) =>
        IconButton(
          tooltip: tooltip,
          icon: Icon(icon),
          color: color,
          constraints: const BoxConstraints.tightFor(width: 48, height: 48),
          onPressed: enabled ? () => onChanged(value + by) : null,
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.xs,
      children: [
        Text(
          label,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        DecoratedBox(
          decoration: ShapeDecoration(
            shape: StadiumBorder(
              side: BorderSide(color: theme.colorScheme.outline),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              button(lessTooltip, Icons.remove, -1, value > min),
              Flexible(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 64),
                  child: Text(
                    text,
                    textAlign: TextAlign.center,
                    semanticsLabel: '$label $text',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              button(moreTooltip, Icons.add, 1, value < max),
            ],
          ),
        ),
      ],
    );
  }
}

/// A full-page part of Ajustes: its name, where it is, a line on what it is for, and [children].
class SettingsPage extends StatelessWidget {
  const SettingsPage({
    super.key,
    required this.title,
    required this.trail,
    this.about,
    required this.children,
  });

  final String title;
  final String trail;
  final String? about;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SettingsStyle(
      child: Scaffold(
        appBar: AppBar(
          title: SettingsBarTitle(title: title, trail: trail),
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.l),
              children: [
                if (about case final about?) ...[
                  Text(
                    about,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.l),
                ],
                ...children,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A field with its name above it, in bold, as the design; the two are read as one.
class LabeledField extends StatelessWidget {
  const LabeledField({super.key, required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.xs,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.labelLarge
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        child,
      ],
    ),
  );
}
