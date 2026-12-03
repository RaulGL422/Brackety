import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

/// A warning card of things to do, each with its button: «Pendiente de ti» in Directo and «Te falta
/// para el día» in Ajustes.
class PendingCard extends StatelessWidget {
  const PendingCard({super.key, required this.title, required this.items});

  final String title;
  final List<({String title, String hint, String action, VoidCallback go})>
  items;

  @override
  Widget build(BuildContext context) {
    final colors = BracketyColors.of(context);
    final ink = colors.onWarningContainer;
    return Card(
      margin: EdgeInsets.zero,
      color: colors.warningContainer,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.s),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.l,
                vertical: AppSpacing.xs,
              ),
              child: Semantics(
                header: true,
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(color: ink),
                ),
              ),
            ),
            for (final item in items) _PendingRow(item: item, ink: ink),
          ],
        ),
      ),
    );
  }
}

class _PendingRow extends StatelessWidget {
  const _PendingRow({required this.item, required this.ink});

  final ({String title, String hint, String action, VoidCallback go}) item;
  final Color ink;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.l,
        vertical: AppSpacing.xs,
      ),
      // Side by side when it fits; the button under the text when not (phones, big text), both
      // from the left: aligned to the end, the text left a hole before it.
      child: OverflowBar(
        alignment: MainAxisAlignment.spaceBetween,
        spacing: AppSpacing.s,
        overflowSpacing: AppSpacing.xs,
        children: [
          MergeSemantics(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  item.hint,
                  style: theme.textTheme.bodySmall?.copyWith(color: ink),
                ),
              ],
            ),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, AppSizes.touchTarget),
            ),
            onPressed: item.go,
            child: Text(item.action),
          ),
        ],
      ),
    );
  }
}
