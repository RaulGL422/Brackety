import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/event_settings.dart';

/// Warning reasons as tags, each to remove, and a field that adds one: the event's and a test's.
class ReasonTags extends StatefulWidget {
  const ReasonTags({
    super.key,
    required this.reasons,
    required this.onChanged,
    this.enabled = true,
  });

  final List<String> reasons;
  final ValueChanged<List<String>> onChanged;
  final bool enabled;

  @override
  State<ReasonTags> createState() => _ReasonTagsState();
}

class _ReasonTagsState extends State<ReasonTags> {
  final _new = TextEditingController();

  @override
  void dispose() {
    _new.dispose();
    super.dispose();
  }

  void _add() {
    final reason = _new.text.trim();
    if (reason.isEmpty || widget.reasons.length >= maxWarningReasons) return;
    final exists = widget.reasons.any(
      (r) => r.toLowerCase() == reason.toLowerCase(),
    );
    _new.clear();
    if (!exists) widget.onChanged([...widget.reasons, reason]);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final reasons = widget.reasons;
    final full = reasons.length >= maxWarningReasons;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s,
      children: [
        Wrap(
          spacing: AppSpacing.s,
          runSpacing: AppSpacing.s,
          children: [
            for (final r in reasons)
              InputChip(
                label: Text(r),
                onDeleted: widget.enabled
                    ? () => widget.onChanged([
                        for (final o in reasons)
                          if (o != r) o,
                      ])
                    : null,
                deleteButtonTooltipMessage: l10n.warningReasonsRemove(r),
              ),
          ],
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.s,
          children: [
            Expanded(
              child: TextField(
                controller: _new,
                enabled: widget.enabled && !full,
                maxLength: 60,
                decoration: InputDecoration(
                  labelText: full
                      ? l10n.warningReasonsFull(maxWarningReasons)
                      : l10n.warningReasonsAdd,
                ),
                onSubmitted: (_) => _add(),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.s),
              child: FilledButton.tonal(
                onPressed: widget.enabled && !full ? _add : null,
                child: Text(l10n.warningReasonsAddButton),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
