import 'package:flutter/material.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../state/group_draft.dart';

/// How many the group takes, within the category's sizes (GR-5). A size below who is already
/// picked stays off: they come out first, nobody is dropped unseen. [expanded]: the full width.
class GroupSizePicker extends StatelessWidget {
  const GroupSizePicker({
    super.key,
    required this.group,
    required this.minSize,
    required this.maxSize,
    required this.onChanged,
    this.expanded = false,
  });

  final DraftGroup group;
  final int minSize;
  final int maxSize;
  final void Function(DraftGroup Function(DraftGroup group) change) onChanged;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Semantics(
      label: l10n.draftSize,
      child: SegmentedButton<int>(
        showSelectedIcon: false,
        expandedInsets: expanded ? EdgeInsets.zero : null,
        // On the web the compact density leaves segments 32 high: a size is tapped in a hurry,
        // so the standard 40 with its target padded to 48.
        style: const ButtonStyle(
          visualDensity: VisualDensity.standard,
          tapTargetSize: MaterialTapTargetSize.padded,
        ),
        segments: [
          for (var n = minSize; n <= maxSize; n++)
            ButtonSegment(
              value: n,
              enabled: group.canResize(n),
              // Size and weight only: the colour is the segment's, light on the picked one.
              label: Text(
                '$n',
                style: TextStyle(
                  fontSize: text.titleMedium?.fontSize,
                  fontWeight: FontWeight.w700,
                ),
                semanticsLabel: l10n.draftSizeOf(n),
              ),
            ),
        ],
        selected: {group.size},
        onSelectionChanged: (picked) =>
            onChanged((g) => g.withSize(picked.single)),
      ),
    );
  }
}
