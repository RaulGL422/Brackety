import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/my_event.dart';
import 'staff_section.dart';

/// Someone for the team, as the sheet returns them: by [email] or by QR with [name].
typedef PersonChoice = ({
  String? email,
  String? name,
  bool qr,
  Set<EventPermission> permissions,
  bool thisPhaseOnly,
});

/// Ready-made sets of permissions; the boxes below change any of them.
enum PermissionPreset {
  groups({
    EventPermission.view,
    EventPermission.groups,
    EventPermission.teams,
    EventPermission.measures,
  }),
  mat({EventPermission.ownMat}),
  podiums({EventPermission.view, EventPermission.podiums}),
  control({
    EventPermission.view,
    EventPermission.control,
    EventPermission.reviews,
    EventPermission.moveGroups,
  }),
  entries({EventPermission.participants, EventPermission.measures}),
  view({EventPermission.view});

  const PermissionPreset(this.permissions);

  final Set<EventPermission> permissions;
}

String presetName(AppLocalizations l10n, PermissionPreset p) => switch (p) {
  PermissionPreset.groups => l10n.presetGroups,
  PermissionPreset.mat => l10n.presetMat,
  PermissionPreset.podiums => l10n.presetPodiums,
  PermissionPreset.control => l10n.presetControl,
  PermissionPreset.entries => l10n.presetEntries,
  PermissionPreset.view => l10n.presetView,
};

/// «Invitar» or «Crear acceso por QR» (Raul, 2026-12-12: no role, everyone is a helper; what
/// they do is their permissions). [league]: offer «Solo esta fase». [qr] set fixes the way in.
Future<PersonChoice?> showPersonSheet(
  BuildContext context, {
  required bool league,
  bool? qr,
}) => Navigator.of(context).push<PersonChoice>(
  MaterialPageRoute(
    fullscreenDialog: true,
    builder: (_) => _PersonSheet(league: league, qr: qr),
  ),
);

class _PersonSheet extends StatefulWidget {
  const _PersonSheet({required this.league, this.qr});

  final bool league;
  final bool? qr;

  @override
  State<_PersonSheet> createState() => _PersonSheetState();
}

class _PersonSheetState extends State<_PersonSheet> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _name = TextEditingController();
  late var _qr = widget.qr ?? false;
  var _thisPhaseOnly = false;
  var _permissions = {...PermissionPreset.groups.permissions};

  static final _emailShape = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  @override
  void dispose() {
    _email.dispose();
    _name.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_form.currentState!.validate()) return;
    final l10n = AppLocalizations.of(context);
    if (_permissions.isEmpty) {
      Toasts.of(context).show(l10n.personNoPermissions, kind: ToastKind.error);
      return;
    }
    Navigator.of(context).pop<PersonChoice>((
      email: _qr ? null : _email.text.trim(),
      name: _name.text.trim().isEmpty ? null : _name.text.trim(),
      qr: _qr,
      permissions: _permissions,
      thisPhaseOnly: _qr || _thisPhaseOnly,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(_qr ? l10n.personQrTitle : l10n.personInviteTitle),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.s),
            child: FilledButton(
              onPressed: _submit,
              child: Text(_qr ? l10n.personCreateQr : l10n.personSendInvite),
            ),
          ),
        ],
      ),
      body: Form(
        key: _form,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.l),
              children: [
                if (widget.qr == null) ...[
                  SegmentedButton<bool>(
                    showSelectedIcon: false,
                    segments: [
                      ButtonSegment(
                        value: false,
                        icon: const Icon(Icons.mail_outline),
                        label: Text(l10n.personByEmail),
                      ),
                      ButtonSegment(
                        value: true,
                        icon: const Icon(Icons.qr_code),
                        label: Text(l10n.personByQr),
                      ),
                    ],
                    selected: {_qr},
                    onSelectionChanged: (s) => setState(() => _qr = s.first),
                  ),
                  const SizedBox(height: AppSpacing.l),
                ],
                Text(
                  _qr ? l10n.personQrHint : l10n.personEmailHint,
                  style: text.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.m),
                if (!_qr)
                  TextFormField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    autofillHints: const [AutofillHints.email],
                    decoration: InputDecoration(labelText: l10n.personEmail),
                    validator: (v) => _emailShape.hasMatch(v?.trim() ?? '')
                        ? null
                        : l10n.personEmailInvalid,
                  ),
                TextFormField(
                  controller: _name,
                  maxLength: 80,
                  decoration: InputDecoration(
                    labelText: l10n.personName,
                    helperText: _qr ? null : l10n.setupOptional,
                  ),
                  validator: (v) => _qr && (v?.trim().isEmpty ?? true)
                      ? l10n.fieldRequired
                      : null,
                ),
                if (widget.league && !_qr) ...[
                  const SizedBox(height: AppSpacing.m),
                  Text(l10n.personScope, style: text.titleMedium),
                  SegmentedButton<bool>(
                    showSelectedIcon: false,
                    segments: [
                      ButtonSegment(
                        value: false,
                        label: Text(l10n.personAllPhases),
                      ),
                      ButtonSegment(
                        value: true,
                        label: Text(l10n.personThisPhase),
                      ),
                    ],
                    selected: {_thisPhaseOnly},
                    onSelectionChanged: (s) =>
                        setState(() => _thisPhaseOnly = s.first),
                  ),
                ],
                const SizedBox(height: AppSpacing.l),
                Text(l10n.personWhatTheyDo, style: text.titleMedium),
                const SizedBox(height: AppSpacing.s),
                Wrap(
                  spacing: AppSpacing.s,
                  runSpacing: AppSpacing.s,
                  children: [
                    for (final p in PermissionPreset.values)
                      ChoiceChip(
                        label: Text(presetName(l10n, p)),
                        selected:
                            _permissions.length == p.permissions.length &&
                            _permissions.containsAll(p.permissions),
                        onSelected: (_) =>
                            setState(() => _permissions = {...p.permissions}),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.s),
                for (final p in EventPermission.values)
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    value: _permissions.contains(p),
                    title: Text(permissionName(l10n, p)),
                    onChanged: (on) => setState(
                      () => on! ? _permissions.add(p) : _permissions.remove(p),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
