import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

/// How sending went, over the form: it stays there, unlike a toast, while the person decides.
class ReportNotice extends StatelessWidget {
  const ReportNotice({
    super.key,
    required this.title,
    required this.text,
    required this.failed,
  });

  final String title;
  final String text;
  final bool failed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = failed
        ? theme.colorScheme.error
        : BracketyColors.of(context).success;
    return Semantics(
      container: true,
      liveRegion: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(AppRadius.m),
          border: Border.all(color: color),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.l),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.m,
            children: [
              Icon(
                failed ? Icons.warning_amber : Icons.check,
                color: color,
                size: 22,
              ),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: '$title ',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      TextSpan(text: text),
                    ],
                  ),
                  style: theme.textTheme.bodyMedium,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
