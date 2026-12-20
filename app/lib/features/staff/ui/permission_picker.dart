import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/my_event.dart';

/// The kinds of helper the club picks from (Raul, 2026-12-14); [custom] shows every box.
enum PermissionPreset {
  admin({
    EventPermission.view,
    EventPermission.groups,
    EventPermission.teams,
    EventPermission.measures,
    EventPermission.phase,
    EventPermission.control,
    EventPermission.reviews,
    EventPermission.participants,
    EventPermission.moveGroups,
    EventPermission.podiums,
  }),
  mat({EventPermission.ownMat}),
  groups({
    EventPermission.view,
    EventPermission.groups,
    EventPermission.teams,
    EventPermission.measures,
  }),
  podiums({EventPermission.view, EventPermission.podiums}),
  control({
    EventPermission.view,
    EventPermission.control,
    EventPermission.reviews,
    EventPermission.moveGroups,
  }),
  entries({EventPermission.participants, EventPermission.measures}),
  view({EventPermission.view}),
  custom({});

  const PermissionPreset(this.permissions);

  final Set<EventPermission> permissions;

  /// The kind these permissions are exactly; none fits: [custom]; nothing chosen yet: null.
  static PermissionPreset? of(Set<EventPermission> chosen) => chosen.isEmpty
      ? null
      : values.firstWhere(
          (p) =>
              p.permissions.length == chosen.length &&
              p.permissions.containsAll(chosen),
          orElse: () => custom,
        );
}

String presetName(AppLocalizations l10n, PermissionPreset p) => switch (p) {
  PermissionPreset.admin => l10n.presetAdmin,
  PermissionPreset.mat => l10n.presetMat,
  PermissionPreset.groups => l10n.presetGroups,
  PermissionPreset.podiums => l10n.presetPodiums,
  PermissionPreset.control => l10n.presetControl,
  PermissionPreset.entries => l10n.presetEntries,
  PermissionPreset.view => l10n.presetView,
  PermissionPreset.custom => l10n.presetCustom,
};

String presetHint(AppLocalizations l10n, PermissionPreset p) => switch (p) {
  PermissionPreset.admin => l10n.presetAdminHint,
  PermissionPreset.mat => l10n.presetMatHint,
  PermissionPreset.groups => l10n.presetGroupsHint,
  PermissionPreset.podiums => l10n.presetPodiumsHint,
  PermissionPreset.control => l10n.presetControlHint,
  PermissionPreset.entries => l10n.presetEntriesHint,
  PermissionPreset.view => l10n.presetViewHint,
  PermissionPreset.custom => l10n.presetCustomHint,
};

String permissionName(AppLocalizations l10n, EventPermission p) => switch (p) {
  EventPermission.view => l10n.permissionView,
  EventPermission.groups => l10n.permissionGroups,
  EventPermission.teams => l10n.permissionTeams,
  EventPermission.measures => l10n.permissionMeasures,
  EventPermission.ownMat => l10n.permissionOwnMat,
  EventPermission.phase => l10n.permissionPhase,
  EventPermission.control => l10n.permissionControl,
  EventPermission.reviews => l10n.permissionReviews,
  EventPermission.participants => l10n.permissionParticipants,
  EventPermission.moveGroups => l10n.permissionMoveGroups,
  EventPermission.personalData => l10n.permissionPersonalData,
  EventPermission.podiums => l10n.permissionPodiums,
};

/// «Tipo de ayudante»: a kind says what they will do; «Personalizado» shows the boxes. Changes [chosen] in place;
/// it starts empty for someone new, so the caller keeps its button off until something is chosen.
class PermissionPicker extends StatefulWidget {
  const PermissionPicker({
    super.key,
    required this.chosen,
    required this.onChanged,
  });

  final Set<EventPermission> chosen;
  final VoidCallback onChanged;

  @override
  State<PermissionPicker> createState() => _PermissionPickerState();
}

class _PermissionPickerState extends State<PermissionPicker> {
  // Kept apart from the boxes: ticking a kind's exact set in «Personalizado» does not hide them.
  late var _preset = PermissionPreset.of(widget.chosen);

  void _pick(PermissionPreset? p) {
    if (p == null) return;
    setState(() => _preset = p);
    if (p != PermissionPreset.custom) {
      widget.chosen
        ..clear()
        ..addAll(p.permissions);
    }
    widget.onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final preset = _preset;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s,
      children: [
        DropdownButtonFormField<PermissionPreset>(
          initialValue: preset,
          isExpanded: true,
          itemHeight: null,
          decoration: InputDecoration(labelText: l10n.presetLabel),
          hint: Text(l10n.presetChoose),
          selectedItemBuilder: (_) => [
            for (final p in PermissionPreset.values)
              Text(presetName(l10n, p), overflow: TextOverflow.ellipsis),
          ],
          items: [
            for (final p in PermissionPreset.values)
              DropdownMenuItem(
                value: p,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(presetName(l10n, p), style: text.titleSmall),
                      Text(presetHint(l10n, p), style: text.bodySmall),
                    ],
                  ),
                ),
              ),
          ],
          onChanged: _pick,
        ),
        if (preset == null)
          Text(l10n.presetNoneYet, style: text.bodyMedium)
        else if (preset == PermissionPreset.custom)
          PermissionChecklist(
            chosen: widget.chosen,
            onChanged: () => setState(widget.onChanged),
          )
        else
          _Summary(preset: preset),
      ],
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.preset});

  final PermissionPreset preset;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Card.filled(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.xs,
          children: [
            Text(l10n.presetCan, style: text.titleSmall),
            for (final p in EventPermission.values)
              if (preset.permissions.contains(p))
                Text('· ${permissionName(l10n, p)}'),
            Text(l10n.presetSomethingElse, style: text.bodySmall),
          ],
        ),
      ),
    );
  }
}

/// The boxes of «Personalizado», by moment of the day. Moving their groups hangs from running their mat, and
/// seeing comes with the panel, the reviews or the podiums.
class PermissionChecklist extends StatelessWidget {
  const PermissionChecklist({
    super.key,
    required this.chosen,
    required this.onChanged,
    this.flat = false,
  });

  final Set<EventPermission> chosen;
  final VoidCallback onChanged;

  /// One list with rules between, what they may do in bold, without the moments of the day.
  final bool flat;

  static const _seeing = {
    EventPermission.control,
    EventPermission.reviews,
    EventPermission.podiums,
  };

  void _set(EventPermission p, bool on) {
    on ? chosen.add(p) : chosen.remove(p);
    if (!chosen.contains(EventPermission.ownMat)) {
      chosen.remove(EventPermission.moveGroups);
    }
    if (chosen.any(_seeing.contains)) chosen.add(EventPermission.view);
    onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final sections = _sections(l10n);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: flat
          ? [
              for (final s in sections)
                for (final b in s.boxes) ...[const Divider(height: 1), b],
            ]
          : sections,
    );
  }

  List<_Section> _sections(AppLocalizations l10n) {
    final seesByOther = chosen.any(_seeing.contains);
    Widget box(EventPermission p, {bool locked = false, String? note}) =>
        CheckboxListTile(
          contentPadding: p == EventPermission.moveGroups
              ? const EdgeInsets.only(left: AppSpacing.xl)
              : EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          value: chosen.contains(p),
          title: Text(
            permissionName(l10n, p),
            style: flat && chosen.contains(p)
                ? const TextStyle(fontWeight: FontWeight.w700)
                : null,
          ),
          subtitle: note == null ? null : Text(note),
          onChanged: locked ? null : (on) => _set(p, on!),
        );
    return [
      _Section(l10n.permissionsBefore, [
        box(EventPermission.participants),
        box(EventPermission.measures),
        box(EventPermission.groups),
        box(EventPermission.teams),
      ]),
      _Section(l10n.permissionsOnMat, [
        box(EventPermission.ownMat),
        box(
          EventPermission.moveGroups,
          locked: !chosen.contains(EventPermission.ownMat),
          note: chosen.contains(EventPermission.ownMat)
              ? null
              : l10n.permissionMoveGroupsNeedsMat,
        ),
      ]),
      _Section(l10n.permissionsDesk, [
        box(EventPermission.control),
        box(EventPermission.reviews),
        box(EventPermission.phase),
        box(
          EventPermission.view,
          locked: seesByOther,
          note: seesByOther ? l10n.permissionViewIncluded : null,
        ),
      ]),
      _Section(l10n.permissionsEnd, [box(EventPermission.podiums)]),
      _Section(l10n.permissionsSensitive, [
        box(
          EventPermission.personalData,
          note: l10n.permissionPersonalDataNote,
        ),
      ]),
    ];
  }
}

class _Section extends StatelessWidget {
  const _Section(this.name, this.boxes);

  final String name;
  final List<Widget> boxes;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: const EdgeInsets.only(top: AppSpacing.s),
        child: Text(name, style: Theme.of(context).textTheme.titleSmall),
      ),
      ...boxes,
    ],
  );
}
