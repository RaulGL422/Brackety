import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

import '../l10n/gen/app_localizations.dart';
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

/// A page with its title in the top bar, for a [body] that brings none (those shared with the admin).
class BarPage extends StatelessWidget {
  const BarPage({
    super.key,
    required this.title,
    required this.fallback,
    required this.body,
  });

  final String title;
  final String fallback;
  final Widget body;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      leading: UpButton(
        label: AppLocalizations.of(context).back,
        isPlace: false,
        fallback: fallback,
      ),
      leadingWidth: UpButton.leadingWidth(context),
      title: Text(title),
    ),
    body: body,
  );
}
