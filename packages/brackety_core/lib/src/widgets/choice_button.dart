import 'package:flutter/material.dart';

/// One of a few options shown at once, as a full-size button; the chosen one is filled in ink.
class ChoiceButton extends StatelessWidget {
  const ChoiceButton({
    super.key,
    required this.label,
    required this.selected,
    required this.onPressed,
  });

  final String label;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return MergeSemantics(
      child: Semantics(
        inMutuallyExclusiveGroup: true,
        selected: selected,
        child: OutlinedButton(
          style: OutlinedButton.styleFrom(
            backgroundColor: selected
                ? scheme.primary
                : scheme.surfaceContainerLowest,
            foregroundColor: selected ? scheme.onPrimary : scheme.onSurface,
            side: BorderSide(color: selected ? scheme.primary : scheme.outline),
          ),
          onPressed: onPressed,
          child: Text(label, textAlign: TextAlign.center),
        ),
      ),
    );
  }
}
