import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../core/settings_style.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/participant.dart';

/// A club's name and short name, on a page of its own; [onRemove] for one already there.
class ClubForm extends StatefulWidget {
  const ClubForm({
    super.key,
    this.initial,
    required this.saving,
    required this.onSave,
    required this.onCancel,
    this.onRemove,
  });

  final Organization? initial;
  final bool saving;
  final ValueChanged<Organization> onSave;
  final VoidCallback onCancel;
  final VoidCallback? onRemove;

  @override
  State<ClubForm> createState() => _ClubFormState();
}

class _ClubFormState extends State<ClubForm> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.initial?.name);
  late final _shortName = TextEditingController(
    text: widget.initial?.shortName,
  );

  @override
  void dispose() {
    _name.dispose();
    _shortName.dispose();
    super.dispose();
  }

  void _done() {
    if (!_form.currentState!.validate()) return;
    final shortName = _shortName.text.trim();
    widget.onSave(
      Organization(
        id: widget.initial?.id,
        name: _name.text.trim(),
        shortName: shortName.isEmpty ? null : shortName,
      ),
    );
  }

  Widget _buttons(AppLocalizations l10n, CoreLocalizations core) => Wrap(
    spacing: AppSpacing.s,
    runSpacing: AppSpacing.s,
    children: [
      FilledButton(
        onPressed: widget.saving ? null : _done,
        child: Text(widget.initial == null ? l10n.clubsSaveNew : core.save),
      ),
      OutlinedButton(onPressed: widget.onCancel, child: Text(core.cancel)),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final core = CoreLocalizations.of(context);
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s,
        children: [
          Text(
            widget.initial == null
                ? l10n.organizationAdd
                : l10n.organizationEdit,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          LabeledField(
            label: l10n.organizationName,
            child: TextFormField(
              controller: _name,
              autofocus: widget.initial == null,
              decoration: const InputDecoration(counterText: ''),
              maxLength: 120,
              textCapitalization: TextCapitalization.words,
              validator: (v) =>
                  v == null || v.trim().isEmpty ? l10n.fieldRequired : null,
            ),
          ),
          LabeledField(
            label: l10n.organizationShortName,
            child: TextFormField(
              controller: _shortName,
              decoration: const InputDecoration(counterText: ''),
              maxLength: 20,
              onFieldSubmitted: (_) => _done(),
            ),
          ),
          _buttons(l10n, core),
          if (widget.onRemove != null) ...[
            const Divider(height: AppSpacing.xxl),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                style: TextButton.styleFrom(
                  foregroundColor: Theme.of(context).colorScheme.error,
                ),
                icon: const Icon(Icons.delete_outline),
                label: Text(l10n.organizationRemove),
                onPressed: widget.saving ? null : widget.onRemove,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
