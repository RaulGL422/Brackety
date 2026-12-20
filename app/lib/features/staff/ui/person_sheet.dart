import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

import '../../../core/settings_style.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/my_event.dart';
import 'permission_picker.dart';

/// Someone for the team, as the sheet returns them: by [email] or by QR with [name].
typedef PersonChoice = ({
  String? email,
  String? name,
  bool qr,
  Set<EventPermission> permissions,
  bool thisPhaseOnly,
});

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
  // Nothing chosen until the club picks a kind (Raul, 2026-12-14).
  final _permissions = <EventPermission>{};

  @override
  void dispose() {
    _email.dispose();
    _name.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_form.currentState!.validate()) return;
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
    final text = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(_qr ? l10n.personQrTitle : l10n.personInviteTitle),
        actions: [
          FilledButton(
            onPressed: _permissions.isEmpty ? null : _submit,
            child: Text(_qr ? l10n.personCreateQr : l10n.personSendInvite),
          ),
          const SizedBox(width: AppSpacing.s),
        ],
      ),
      body: Form(
        key: _form,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppSizes.readingMaxWidth,
            ),
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.l),
              children: [
                if (widget.qr == null) ...[
                  _how(l10n),
                  const SizedBox(height: AppSpacing.l),
                ],
                Text(
                  _qr ? l10n.personQrHint : l10n.personEmailHint,
                  style: text.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.m),
                ..._who(l10n),
                if (widget.league && !_qr) ...[
                  const SizedBox(height: AppSpacing.m),
                  Text(l10n.personScope, style: text.titleMedium),
                  PhaseScopeField(
                    value: _thisPhaseOnly,
                    onChanged: (v) => setState(() => _thisPhaseOnly = v),
                  ),
                ],
                const SizedBox(height: AppSpacing.l),
                Text(l10n.personWhatTheyDo, style: text.titleMedium),
                const SizedBox(height: AppSpacing.m),
                PermissionPicker(
                  chosen: _permissions,
                  onChanged: () => setState(() {}),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _who(AppLocalizations l10n) => [
    if (!_qr) PersonEmailField(controller: _email),
    TextFormField(
      controller: _name,
      maxLength: 80,
      decoration: InputDecoration(
        labelText: l10n.personName,
        helperText: _qr ? null : l10n.setupOptional,
      ),
      validator: (v) =>
          _qr && (v?.trim().isEmpty ?? true) ? l10n.fieldRequired : null,
    ),
  ];

  Widget _how(AppLocalizations l10n) => SegmentedButton<bool>(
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
  );
}

/// In a league: whether a helper comes back in the next phases or helps only in this one.
class PhaseScopeField extends StatelessWidget {
  const PhaseScopeField({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SegmentedButton<bool>(
      showSelectedIcon: false,
      segments: [
        ButtonSegment(value: false, label: Text(l10n.personAllPhases)),
        ButtonSegment(value: true, label: Text(l10n.personThisPhase)),
      ],
      selected: {value},
      onSelectionChanged: (s) => onChanged(s.first),
    );
  }
}

/// The email of someone invited: checked before anything is sent.
class PersonEmailField extends StatelessWidget {
  const PersonEmailField({super.key, required this.controller});

  final TextEditingController controller;

  static final _shape = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return LabeledField(
      label: l10n.personEmail,
      child: TextFormField(
        controller: controller,
        keyboardType: TextInputType.emailAddress,
        autofillHints: const [AutofillHints.email],
        decoration: const InputDecoration(),
        validator: (v) =>
            _shape.hasMatch(v?.trim() ?? '') ? null : l10n.personEmailInvalid,
      ),
    );
  }
}
