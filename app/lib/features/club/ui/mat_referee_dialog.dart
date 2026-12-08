import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/staff_member.dart';

/// What the club chose for a mat: one of the event's referees, nobody ([id] null), or a QR access
/// for someone without an account.
sealed class RefereeChoice {
  const RefereeChoice();
}

class RefereePicked extends RefereeChoice {
  const RefereePicked(this.id);

  final String? id;
}

class RefereeByQr extends RefereeChoice {
  const RefereeByQr(this.name);

  final String name;
}

/// Who leads mat [mat]: to change it ([adding] false) or for a new mat at the end ([adding] true,
/// where only those without a mat are offered and nobody means «decide later»).
Future<RefereeChoice?> chooseMatReferee(
  BuildContext context, {
  required int mat,
  required bool adding,
  required List<StaffMember> referees,
  required List<String?> matReferees,
}) => showDialog<RefereeChoice>(
  context: context,
  builder: (_) => _RefereeDialog(
    mat: mat,
    adding: adding,
    referees: referees,
    matReferees: matReferees,
  ),
);

class _RefereeDialog extends StatefulWidget {
  const _RefereeDialog({
    required this.mat,
    required this.adding,
    required this.referees,
    required this.matReferees,
  });

  final int mat;
  final bool adding;
  final List<StaffMember> referees;
  final List<String?> matReferees;

  @override
  State<_RefereeDialog> createState() => _RefereeDialogState();
}

// The radio's value for «nobody»: a referee's id is never empty.
const _nobody = '';

class _RefereeDialogState extends State<_RefereeDialog> {
  late final String? _current = widget.adding
      ? null
      : widget.matReferees.elementAtOrNull(widget.mat - 1);
  late var _picked = _current ?? _firstFree() ?? _nobody;
  final _name = TextEditingController();
  final _form = GlobalKey<FormState>();

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  String? _firstFree() => widget.adding
      ? widget.referees
            .where((r) => !widget.matReferees.contains(r.id))
            .firstOrNull
            ?.id
      : null;

  /// The other mat [id] leads, 1-based; null when none.
  int? _otherMat(String id) {
    for (final (i, r) in widget.matReferees.indexed) {
      if (r == id && i != widget.mat - 1) return i + 1;
    }
    return null;
  }

  void _createQr() {
    if (_form.currentState?.validate() ?? false) {
      Navigator.pop(context, RefereeByQr(_name.text.trim()));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final shown = [
      for (final r in widget.referees)
        if (!widget.adding || _otherMat(r.id) == null) r,
    ];
    String user(StaffMember r) => r.personName == null
        ? l10n.matRefereeNoName
        : l10n.matRefereeUser(r.username);
    Widget option(
      String value,
      String title,
      String hint, {
      bool warn = false,
    }) {
      final selected = _picked == value;
      return Container(
        decoration: BoxDecoration(
          color: selected
              ? theme.colorScheme.primaryContainer.withValues(alpha: .45)
              : null,
          borderRadius: BorderRadius.circular(AppRadius.m),
        ),
        child: RadioListTile<String>(
          value: value,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.m),
          ),
          title: Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          subtitle: Text(
            hint,
            style: warn
                ? TextStyle(
                    color: BracketyColors.of(context).onWarningContainer,
                  )
                : null,
          ),
        ),
      );
    }

    return AlertDialog(
      scrollable: true,
      title: Text(
        widget.adding
            ? l10n.addMatTitle(widget.mat)
            : l10n.matRefereeTitle(widget.mat),
      ),
      content: SizedBox(
        width: 520,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.xs,
          children: [
            Text(widget.adding ? l10n.addMatHint : l10n.matRefereeHint),
            const SizedBox(height: AppSpacing.s),
            RadioGroup<String>(
              groupValue: _picked,
              onChanged: (v) => setState(() => _picked = v ?? _nobody),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.xs,
                children: [
                  for (final r in shown)
                    if (r.id == _current)
                      option(
                        r.id,
                        r.personName ?? r.username,
                        l10n.matRefereeHere,
                      )
                    else if (_otherMat(r.id) case final other?)
                      option(
                        r.id,
                        r.personName ?? r.username,
                        l10n.matRefereeElsewhere(other),
                        warn: true,
                      )
                    else
                      option(
                        r.id,
                        r.personName ?? r.username,
                        l10n.matRefereeFree(user(r)),
                      ),
                  if (widget.adding)
                    option(_nobody, l10n.addMatLater, l10n.addMatLaterHint)
                  else
                    option(
                      _nobody,
                      l10n.matRefereeNone,
                      l10n.matRefereeNoneHint,
                    ),
                ],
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
            RefereePicked(_picked == _nobody ? null : _picked),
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
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.m),
      decoration: BoxDecoration(
        border: Border.all(color: theme.colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(AppRadius.m),
      ),
      child: Form(
        key: form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.s,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.s,
              children: [
                const Icon(Icons.qr_code_2),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.matQrTitle,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(l10n.matQrHint, style: theme.textTheme.bodySmall),
                    ],
                  ),
                ),
              ],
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
