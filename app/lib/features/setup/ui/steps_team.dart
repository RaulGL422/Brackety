import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../staff/ui/permission_picker.dart';
import '../../staff/ui/person_sheet.dart';
import '../data/setup_draft.dart';
import 'setup_widgets.dart';

/// «Equipo»: who helps, by email or by QR, each with what they may do. Nobody has a role: they
/// are all helpers with their permissions (Raul, 2026-12-12).
class TeamStep extends StatelessWidget {
  const TeamStep({super.key, required this.draft, required this.changed});

  final SetupDraft draft;
  final VoidCallback changed;

  Future<void> _add(BuildContext context, {required bool qr}) async {
    final person = await showPersonSheet(
      context,
      league: draft.mode == SetupMode.league,
      qr: qr,
    );
    if (person == null) return;
    draft.staff = [
      ...draft.staff,
      SetupPerson(
        email: person.email,
        name: person.name,
        qr: person.qr,
        permissions: person.permissions,
        thisPhaseOnly: person.thisPhaseOnly,
      ),
    ];
    changed();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        StepHeading(title: l10n.setupTeamTitle, hint: l10n.setupTeamHint),
        if (draft.staff.isEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.l),
            child: Text(l10n.setupTeamEmpty),
          ),
        for (final (i, p) in draft.staff.indexed)
          Card(
            margin: const EdgeInsets.only(bottom: AppSpacing.s),
            child: ListTile(
              leading: Icon(p.qr ? Icons.qr_code : Icons.mail_outline),
              title: Text(p.label),
              subtitle: Text(
                [
                  if (p.qr)
                    l10n.setupTeamQrLater
                  else
                    l10n.setupTeamInviteLater,
                  if (!p.qr && p.thisPhaseOnly) l10n.personThisPhase,
                  [for (final x in p.permissions) permissionName(l10n, x)]
                      .join(', '),
                ].join(' · '),
              ),
              trailing: IconButton(
                tooltip: l10n.setupRemovePerson(p.label),
                icon: const Icon(Icons.close),
                onPressed: () {
                  draft.staff = [...draft.staff]..removeAt(i);
                  changed();
                },
              ),
            ),
          ),
        const SizedBox(height: AppSpacing.s),
        Wrap(
          spacing: AppSpacing.s,
          runSpacing: AppSpacing.s,
          children: [
            OutlinedButton.icon(
              onPressed: () => _add(context, qr: false),
              icon: const Icon(Icons.mail_outline),
              label: Text(l10n.personByEmail),
            ),
            OutlinedButton.icon(
              onPressed: () => _add(context, qr: true),
              icon: const Icon(Icons.qr_code),
              label: Text(l10n.setupCreateQr),
            ),
          ],
        ),
      ],
    );
  }
}
