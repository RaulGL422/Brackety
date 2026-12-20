import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

/// One option of a [RadioGroup] with its hint, shaded when chosen; under it, [child]: what the
/// choice still needs. [warn]: the hint is a warning.
class ChoiceTile<T> extends StatelessWidget {
  const ChoiceTile({
    super.key,
    required this.value,
    required this.title,
    required this.hint,
    required this.selected,
    this.enabled = true,
    this.warn = false,
    this.child,
  });

  final T value;
  final String title;
  final String hint;
  final bool selected;
  final bool enabled;
  final bool warn;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.xl),
      side: selected
          ? BorderSide(color: BracketyColors.of(context).action, width: 2)
          : BorderSide(color: scheme.outline),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Material(
        color: selected
            ? BracketyColors.of(context).actionContainer
            : Colors.transparent,
        shape: shape,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            RadioListTile<T>(
              value: value,
              enabled: enabled,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.m),
              ),
              title: Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(
                hint,
                style: warn
                    ? TextStyle(
                        color: BracketyColors.of(context).onWarningContainer,
                      )
                    : null,
              ),
            ),
            if (child case final child?)
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  AppSpacing.xxl,
                  0,
                  AppSpacing.m,
                  AppSpacing.m,
                ),
                child: child,
              ),
          ],
        ),
      ),
    );
  }
}
