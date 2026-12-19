import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

/// Opens [page] over everything as its own screen; what it pops comes back (Ajustes has no dialogs).
Future<T?> showFullScreen<T>(BuildContext context, Widget page) => Navigator.of(
  context,
).push(MaterialPageRoute<T>(fullscreenDialog: true, builder: (_) => page));

/// A form on its own screen: [title] in the app bar, [content] scrolling at a readable width and
/// [actions] (cancel, save) fixed at the foot.
class FullScreenForm extends StatelessWidget {
  const FullScreenForm({
    super.key,
    required this.title,
    required this.content,
    required this.actions,
  });

  final Widget title;
  final Widget content;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: title),
    body: SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.l),
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.readingMaxWidth),
          child: content,
        ),
      ),
    ),
    bottomNavigationBar: SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.m),
        child: Wrap(
          alignment: WrapAlignment.end,
          spacing: AppSpacing.s,
          runSpacing: AppSpacing.s,
          children: actions,
        ),
      ),
    ),
  );
}
