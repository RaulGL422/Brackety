import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

/// What most people leave as it is, folded under one line that says what is inside, so a form
/// shows first only what has to be filled (Raul, 2026-12-14).
class MoreOptions extends StatelessWidget {
  const MoreOptions({
    super.key,
    required this.title,
    required this.summary,
    required this.children,
    this.initiallyExpanded = false,
  });

  final String title;

  /// What is inside, so nobody has to open it to know.
  final String summary;
  final List<Widget> children;
  final bool initiallyExpanded;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.l),
      side: BorderSide(color: scheme.outlineVariant),
    );
    return ExpansionTile(
      initiallyExpanded: initiallyExpanded,
      // Its fields keep what was typed, and are checked, while folded.
      maintainState: true,
      shape: shape,
      collapsedShape: shape,
      tilePadding: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
      childrenPadding: const EdgeInsets.fromLTRB(
        AppSpacing.m,
        0,
        AppSpacing.m,
        AppSpacing.m,
      ),
      expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
      title: Text(title),
      subtitle: Text(summary),
      children: children,
    );
  }
}
