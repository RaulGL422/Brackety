import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

/// A titled card of a sheet or a settings page.
class SheetCard extends StatelessWidget {
  const SheetCard({super.key, this.title, required this.children});

  final String? title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Card.outlined(
    margin: EdgeInsets.zero,
    // It holds several controls: each is read on its own.
    semanticContainer: false,
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.l),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s,
        children: [
          if (title case final title?)
            Semantics(
              header: true,
              child: Text(title, style: Theme.of(context).textTheme.titleLarge),
            ),
          ...children,
        ],
      ),
    ),
  );
}
