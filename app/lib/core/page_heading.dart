import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

import 'up_button.dart';

/// The big title of a page without a top bar.
class PageHeading extends StatelessWidget {
  const PageHeading(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(text, style: Theme.of(context).textTheme.displaySmall),
  );
}

/// «‹ Mis eventos»: back where the page came from, else to [fallback].
class PageBack extends StatelessWidget {
  const PageBack({super.key, required this.label, required this.fallback});

  final String label;
  final String fallback;

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: TextButton.icon(
      style: TextButton.styleFrom(
        foregroundColor: Theme.of(context).colorScheme.onSurface,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      ),
      icon: const Icon(Icons.chevron_left),
      label: Text(label),
      onPressed: () => UpButton.go(context, fallback),
    ),
  );
}
