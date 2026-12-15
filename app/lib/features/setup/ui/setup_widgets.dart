import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

/// A step's title and what it is for, as in the canvas.
class StepHeading extends StatelessWidget {
  const StepHeading({super.key, required this.title, this.hint});

  final String title;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.l),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(title, style: theme.textTheme.headlineSmall),
          ),
          if (hint != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              hint!,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// A line that says what is missing ([problem]) or what to know.
class SetupNotice extends StatelessWidget {
  const SetupNotice({
    super.key,
    required this.text,
    this.problem = false,
    this.onTap,
  });

  final String text;
  final bool problem;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.s),
      color: problem ? scheme.errorContainer : scheme.surfaceContainerHigh,
      child: ListTile(
        leading: Icon(
          problem ? Icons.error_outline : Icons.info_outline,
          color: problem ? scheme.onErrorContainer : null,
        ),
        title: Text(
          text,
          style: TextStyle(color: problem ? scheme.onErrorContainer : null),
        ),
        trailing: onTap == null ? null : const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
