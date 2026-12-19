import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

import '../../../core/full_screen_form.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/staff_member.dart';
import 'choice_tile.dart';

/// What the club chose for a mat: one of the event's mat managers, nobody ([id] null), or a QR access
/// for someone without an account.
sealed class MatManagerChoice {
  const MatManagerChoice();
}

class MatManagerPicked extends MatManagerChoice {
  const MatManagerPicked(this.id);

  final String? id;
}

class MatManagerByQr extends MatManagerChoice {
  const MatManagerByQr(this.name);

  final String name;
}

/// Who leads mat [mat]: to change it ([adding] false) or for a new mat at the end ([adding] true,
/// where only those without a mat are offered and nobody means «decide later»).
Future<MatManagerChoice?> chooseMatManager(
  BuildContext context, {
  required int mat,
  required bool adding,
  required List<StaffMember> matManagers,
  required List<String?> managersByMat,
}) => showFullScreen<MatManagerChoice>(
  context,
  _MatManagerDialog(
    mat: mat,
    adding: adding,
    matManagers: matManagers,
    managersByMat: managersByMat,
  ),
);

class _MatManagerDialog extends StatefulWidget {
  const _MatManagerDialog({
    required this.mat,
    required this.adding,
    required this.matManagers,
    required this.managersByMat,
  });

  final int mat;
  final bool adding;
  final List<StaffMember> matManagers;
  final List<String?> managersByMat;

  @override
  State<_MatManagerDialog> createState() => _MatManagerDialogState();
}

// The radio's value for «nobody»: a mat manager's id is never empty.
const _nobody = '';

class _MatManagerDialogState extends State<_MatManagerDialog> {
  late final String? _current = widget.adding
      ? null
      : widget.managersByMat.elementAtOrNull(widget.mat - 1);
  late var _picked = _current ?? _firstFree() ?? _nobody;
  final _name = TextEditingController();
  final _form = GlobalKey<FormState>();

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  String? _firstFree() => widget.adding
      ? widget.matManagers
            .where((r) => !widget.managersByMat.contains(r.id))
            .firstOrNull
            ?.id
      : null;

  /// The other mat [id] leads, 1-based; null when none.
  int? _otherMat(String id) {
    for (final (i, r) in widget.managersByMat.indexed) {
      if (r == id && i != widget.mat - 1) return i + 1;
    }
    return null;
  }

  void _createQr() {
    if (_form.currentState?.validate() ?? false) {
      Navigator.pop(context, MatManagerByQr(_name.text.trim()));
    }
  }

  Widget _option(
    String value,
    String title,
    String hint, {
    bool warn = false,
  }) => ChoiceTile<String>(
    value: value,
    title: title,
    hint: hint,
    warn: warn,
    selected: _picked == value,
  );

  /// A mat manager with where they are now: here, on another mat or free.
  Widget _matManager(AppLocalizations l10n, StaffMember r) {
    final name = r.personName ?? r.username;
    if (r.id == _current) return _option(r.id, name, l10n.matManagerHere);
    if (_otherMat(r.id) case final other?) {
      return _option(r.id, name, l10n.matManagerElsewhere(other), warn: true);
    }
    final user = r.personName == null
        ? l10n.matManagerNoName
        : l10n.matManagerUser(r.username);
    return _option(r.id, name, l10n.matManagerFree(user));
  }

  /// A new mat only offers who leads none.
  List<Widget> _options(AppLocalizations l10n) => [
    for (final r in widget.matManagers)
      if (!widget.adding || _otherMat(r.id) == null) _matManager(l10n, r),
    if (widget.adding)
      _option(_nobody, l10n.addMatLater, l10n.addMatLaterHint)
    else
      _option(_nobody, l10n.matManagerNone, l10n.matManagerNoneHint),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return FullScreenForm(
      title: Text(
        widget.adding
            ? l10n.addMatTitle(widget.mat)
            : l10n.matManagerTitle(widget.mat),
      ),
      content: SizedBox(
        width: 520,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.xs,
          children: [
            Text(widget.adding ? l10n.addMatHint : l10n.matManagerHint),
            const SizedBox(height: AppSpacing.s),
            RadioGroup<String>(
              groupValue: _picked,
              onChanged: (v) => setState(() => _picked = v ?? _nobody),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.xs,
                children: _options(l10n),
              ),
            ),
            const SizedBox(height: AppSpacing.s),
            _QrBox(form: _form, name: _name, onCreate: _createQr),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(CoreLocalizations.of(context).cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(
            context,
            MatManagerPicked(_picked == _nobody ? null : _picked),
          ),
          child: Text(
            widget.adding
                ? l10n.addMatTitle(widget.mat)
                : CoreLocalizations.of(context).save,
          ),
        ),
      ],
    );
  }
}

/// «¿No tiene cuenta en Brackety?»: a name, and a QR access for that person on this mat.
class _QrBox extends StatelessWidget {
  const _QrBox({
    required this.form,
    required this.name,
    required this.onCreate,
  });

  final GlobalKey<FormState> form;
  final TextEditingController name;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.m),
      decoration: BoxDecoration(
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(AppRadius.m),
      ),
      child: Form(
        key: form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.s,
          children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.qr_code_2),
              title: Text(
                l10n.matQrTitle,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(l10n.matQrHint),
            ),
            TextFormField(
              controller: name,
              maxLength: 120,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                labelText: l10n.qrAccessName,
                hintText: l10n.matQrNameExample,
                counterText: '',
              ),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? l10n.fieldRequired : null,
              onFieldSubmitted: (_) => onCreate(),
            ),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, AppSizes.touchTarget),
                ),
                icon: const Icon(Icons.qr_code_2),
                label: Text(l10n.matQrCreate),
                onPressed: onCreate,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
