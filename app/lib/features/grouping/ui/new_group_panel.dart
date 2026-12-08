import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../events/state/club_providers.dart';
import '../state/group_draft.dart';
import 'draft_slots.dart';
import 'mat_list.dart';

/// The group of participants being built. On a phone a tray under the list ([open] set): folded it
/// is only the slots, a quick look at who is in; its options (how many, wildcards, the mat) unfold.
/// On a wide screen ([open] null) everything shows, beside the list.
class NewGroupPanel extends ConsumerWidget {
  const NewGroupPanel({
    super.key,
    required this.eventId,
    required this.group,
    required this.matId,
    required this.busy,
    required this.wildcards,
    required this.onChanged,
    required this.onMatChanged,
    required this.onCreate,
    required this.labelOf,
    this.open,
    this.onToggle,
    this.minSize = 4,
    this.maxSize = 4,
  });

  final String eventId;
  final DraftGroup group;

  /// Null = automatic.
  final String? matId;
  final bool busy;

  /// Whether the event uses wildcards: off, the helper never sees them.
  final bool wildcards;

  /// Null: always unfolded, with no way to fold it.
  final bool? open;
  final VoidCallback? onToggle;

  /// The category's group sizes (GR-5): with a range the helper picks the size.
  final int minSize;
  final int maxSize;

  /// Applies a change to the group as it is when the tap lands, not as it was when built.
  final void Function(DraftGroup Function(DraftGroup group) change) onChanged;
  final ValueChanged<String?> onMatChanged;
  final VoidCallback onCreate;
  final String Function(String id) labelOf;

  bool get _foldable => open != null;
  bool get _unfolded => open ?? true;
  int get _missing => group.size - group.members.length - group.ghosts.length;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final picked = group.members.isNotEmpty || group.ghosts.isNotEmpty;
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.m,
      children: [
        _header(l10n, text, scheme),
        if (_unfolded && minSize < maxSize)
          _Labelled(label: l10n.draftHowMany, child: _sizes(l10n, text)),
        if (_unfolded && wildcards) _wildcards(l10n),
        DraftSlots(
          group: group,
          labelOf: labelOf,
          onChanged: onChanged,
          slotMin: _foldable ? 72 : 110,
        ),
        if (_unfolded)
          _Labelled(
            label: l10n.matPickerLabel,
            child: MatList(
              eventId: eventId,
              matId: matId,
              onChanged: onMatChanged,
            ),
          ),
        // Folded, the button waits for a first pick: the tray stays a short strip under the list.
        if (!_foldable || picked)
          FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(AppSizes.buttonHeight),
            ),
            onPressed: group.isComplete && !busy ? onCreate : null,
            child: Text(_createLabel(l10n, ref), textAlign: TextAlign.center),
          ),
      ],
    );
    if (!_foldable) {
      return Padding(
        padding: const EdgeInsets.all(AppSpacing.l),
        child: content,
      );
    }
    return Material(
      color: scheme.surfaceContainerLowest,
      elevation: 6,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppRadius.l),
        ),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      child: SafeArea(
        top: false,
        // Large text or the options open on a phone: the tray scrolls rather than hiding the list.
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.7,
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.l,
              AppSpacing.xs,
              AppSpacing.l,
              AppSpacing.l,
            ),
            child: content,
          ),
        ),
      ),
    );
  }

  Widget _header(AppLocalizations l10n, TextTheme text, ColorScheme scheme) {
    final status =
        '${l10n.draftOfSize(group.size)} · ${_missing == 0 ? l10n.draftReady : l10n.draftMissing(_missing)}';
    final title = Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: l10n.draftTitle,
            style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          TextSpan(
            text: '  $status',
            style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
    if (!_foldable) return title;
    return Row(
      children: [
        Expanded(child: title),
        // Folded it says what it opens; open, the arrow alone folds it back.
        if (open!)
          IconButton(
            onPressed: onToggle,
            tooltip: l10n.draftFold,
            icon: const Icon(Icons.expand_more),
          )
        else
          TextButton.icon(
            onPressed: onToggle,
            iconAlignment: IconAlignment.end,
            icon: const Icon(Icons.expand_less),
            label: Text(
              l10n.draftOptions,
              semanticsLabel: l10n.draftOptionsOpen,
            ),
          ),
      ],
    );
  }

  // A size below who is already picked stays off: they come out first, nobody is dropped unseen.
  Widget _sizes(AppLocalizations l10n, TextTheme text) => SegmentedButton<int>(
    showSelectedIcon: false,
    expandedInsets: EdgeInsets.zero,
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
    onSelectionChanged: (picked) => onChanged((g) => g.withSize(picked.single)),
  );

  Widget _wildcards(AppLocalizations l10n) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.s,
    children: [
      CheckboxListTile(
        value: group.ghostMode,
        // With every slot picked there is no room for a wildcard: turning it on would make the
        // last one the wildcard, and off again would drop them.
        onChanged: group.canToggleGhost
            ? (on) => onChanged((g) => g.setGhostMode(on ?? false))
            : null,
        title: Text(l10n.draftGhost),
        subtitle: Text(l10n.draftGhostHint),
        controlAffinity: ListTileControlAffinity.leading,
        contentPadding: EdgeInsets.zero,
      ),
      if (group.ghostMode)
        _Labelled(
          label: l10n.draftAddAs,
          child: SegmentedButton<bool>(
            showSelectedIcon: false,
            expandedInsets: EdgeInsets.zero,
            segments: [
              ButtonSegment(value: false, label: Text(l10n.draftAddAsReal)),
              ButtonSegment(value: true, label: Text(l10n.draftAddAsGhost)),
            ],
            selected: {group.addsAsGhost},
            onSelectionChanged: group.roleForced
                ? null
                : (picked) => onChanged((g) => g.withPickGhost(picked.single)),
          ),
        ),
    ],
  );

  String _createLabel(AppLocalizations l10n, WidgetRef ref) {
    if (!group.isComplete) {
      // In wildcard mode a full group still needs one real and one wildcard: the plain label.
      return _missing > 0
          ? l10n.createGroupMissing(_missing)
          : l10n.createGroup(1);
    }
    final mats = ref.watch(matsOverviewProvider(eventId)).value ?? const [];
    final mat = mats.where((m) => m.id == matId).firstOrNull;
    return mat == null
        ? l10n.createGroupAuto
        : l10n.createGroupOnMat(mat.number);
  }
}

/// A small label over a control, as in the settings forms.
class _Labelled extends StatelessWidget {
  const _Labelled({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.xs,
      children: [
        Text(
          label,
          style: text.labelLarge?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w700,
          ),
        ),
        child,
      ],
    );
  }
}
