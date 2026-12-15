import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

/// A side panel's heading, ruled off from what scrolls below: its title, its actions and the
/// button that closes it.
class PanelHeader extends StatelessWidget {
  const PanelHeader({
    super.key,
    required this.title,
    required this.close,
    this.actions = const [],
  });

  final String title;
  final Widget close;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpacing.l,
          AppSpacing.s,
          AppSpacing.s,
          AppSpacing.s,
        ),
        child: Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
            ),
            ...actions,
            close,
          ],
        ),
      ),
      const Divider(height: 1),
    ],
  );
}
