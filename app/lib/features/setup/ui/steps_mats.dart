import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/event_settings.dart';
import '../../events/data/staff_member.dart';
import '../../league/ui/phase_fields.dart';
import '../data/setup_draft.dart';
import 'setup_widgets.dart';

/// The phase before's mats: each one's manager, and who of its team comes
/// along and may run a mat (a QR access or a «this phase only» one does not).
class PreviousMats {
  const PreviousMats(this.managers, this.coming);

  PreviousMats.of(EventSettings? settings)
    : managers = settings?.managersByMat ?? const [],
      coming = [
        for (final m in settings?.matManagers ?? const <StaffMember>[])
          if (!m.thisPhaseOnly) m,
      ];

  final List<String?> managers;
  final List<StaffMember> coming;

  List<String?> of(SetupDraft draft) =>
      draft.managersFor(managers, {for (final m in coming) m.id});
}

/// «Tapices y encargados»: how many mats, and who leads each one.
class MatsStep extends StatelessWidget {
  const MatsStep({
    super.key,
    required this.draft,
    required this.previous,
    required this.changed,
  });

  final SetupDraft draft;
  final PreviousMats previous;
  final VoidCallback changed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final before = previous.managers.length;
    final staff = draft.carries('staff');
    final note = !staff
        ? l10n.setupMatsNoStaff
        : previous.coming.isEmpty
        ? l10n.setupMatsNobodyCan
        : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        StepHeading(
          title: l10n.setupMatsManagersTitle,
          hint: l10n.setupMatsManagersHint,
        ),
        SegmentedButton<bool>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment(
              value: false,
              label: Text(l10n.setupMatsAsBefore(before)),
            ),
            ButtonSegment(value: true, label: Text(l10n.setupMatsOther)),
          ],
          selected: {draft.mats != null},
          onSelectionChanged: (s) {
            draft.mats = s.first ? before : null;
            changed();
          },
        ),
        if (draft.mats != null) ...[
          const SizedBox(height: AppSpacing.m),
          numberStepper(
            context,
            label: l10n.newEventMats,
            value: draft.mats!,
            max: 20,
            onChanged: (v) {
              draft.mats = v;
              changed();
            },
          ),
        ],
        if (note != null) ...[
          const SizedBox(height: AppSpacing.m),
          SetupNotice(text: note),
        ],
        const SizedBox(height: AppSpacing.m),
        _MatList(draft: draft, previous: previous, changed: changed),
      ],
    );
  }
}

class _MatList extends StatelessWidget {
  const _MatList({
    required this.draft,
    required this.previous,
    required this.changed,
  });

  final SetupDraft draft;
  final PreviousMats previous;
  final VoidCallback changed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final managers = previous.of(draft);
    final open = draft.carries('staff') && previous.coming.isNotEmpty;
    String hint(int i) {
      if (i >= previous.managers.length) return l10n.setupMatNew;
      if (!open) return l10n.setupMatAsBefore;
      return managers[i] == previous.managers[i]
          ? l10n.setupMatAsBefore
          : l10n.setupMatChanged;
    }

    void pick(int i, String? id) {
      draft.matManagers = [...managers]..[i] = id;
      changed();
    }

    Widget field(int i, String? id) => _ManagerField(
      mat: i + 1,
      id: id,
      managers: managers,
      coming: previous.coming,
      onChanged: open ? (v) => pick(i, v) : null,
    );

    // On a phone the list goes under its mat, so the name and the hint keep their line.
    final narrow = MediaQuery.sizeOf(context).width < 600;
    return Card(
      margin: EdgeInsets.zero,
      child: Column(
        children: [
          for (final (i, id) in managers.indexed)
            if (narrow)
              ListTile(
                title: Text(l10n.matTitle(i + 1)),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(hint(i)),
                    const SizedBox(height: AppSpacing.s),
                    field(i, id),
                  ],
                ),
              )
            else
              ListTile(
                title: Text(l10n.matTitle(i + 1)),
                subtitle: Text(hint(i)),
                trailing: SizedBox(width: 200, child: field(i, id)),
              ),
        ],
      ),
    );
  }
}

/// Who leads [mat]: nobody or one of [coming]; one already on another mat says
/// which and cannot be picked.
class _ManagerField extends StatelessWidget {
  const _ManagerField({
    required this.mat,
    required this.id,
    required this.managers,
    required this.coming,
    required this.onChanged,
  });

  final int mat;
  final String? id;
  final List<String?> managers;
  final List<StaffMember> coming;
  final ValueChanged<String?>? onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return DropdownButtonFormField<String?>(
      menuMaxHeight: 320,
      key: ValueKey('mat-$mat-$id'),
      initialValue: id,
      isExpanded: true,
      decoration: const InputDecoration(isDense: true),
      onChanged: onChanged,
      items: [
        DropdownMenuItem(value: null, child: Text(l10n.matManagerNone)),
        for (final m in coming)
          DropdownMenuItem(
            value: m.id,
            enabled: m.id == id || !managers.contains(m.id),
            child: Text(
              managers.contains(m.id) && m.id != id
                  ? l10n.setupMatTaken(m.label, managers.indexOf(m.id) + 1)
                  : m.label,
              overflow: TextOverflow.ellipsis,
            ),
          ),
      ],
    );
  }
}
