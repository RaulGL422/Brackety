import 'package:brackety_core/brackety_core.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/dashed_box.dart';
import '../../core/error_codes.dart';
import '../../core/settings_style.dart';
import '../../core/sheet_card.dart';
import '../../l10n/gen/app_localizations.dart';
import '../staff/ui/permission_picker.dart';
import 'documents.dart';

/// A document, full screen: its name, description, who sees it and, a new one, its PDF.
class DocumentPage extends ConsumerStatefulWidget {
  const DocumentPage({super.key, required this.eventId, this.document});

  final String eventId;

  /// Null to add one.
  final EventDocument? document;

  @override
  ConsumerState<DocumentPage> createState() => _DocumentPageState();
}

class _DocumentPageState extends ConsumerState<DocumentPage> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.document?.name);
  late final _description = TextEditingController(
    text: widget.document?.description,
  );
  late var _audience = widget.document?.audience ?? <PermissionPreset>{};
  PickedFile? _file;
  var _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final adding = widget.document == null;
    return Form(
      key: _form,
      child: SettingsPage(
        title: adding ? l10n.documentNew : l10n.documentEdit,
        trail: settingsTrail(l10n.clubSettings, [
          l10n.settingsGroupEvent,
          l10n.documentsTrail,
        ]),
        about: l10n.documentPageAbout,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.l,
            children: [
              if (adding) _fileCard(l10n),
              SheetCard(
                title: l10n.documentNameCard,
                children: _textFields(l10n),
              ),
              _audienceCard(l10n),
              _buttons(l10n, adding),
            ],
          ),
        ],
      ),
    );
  }

  Widget _fileCard(AppLocalizations l10n) => SheetCard(
    title: l10n.documentFileCard,
    children: [
      DashedBox(
        child: Wrap(
          spacing: AppSpacing.m,
          runSpacing: AppSpacing.s,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(_file?.name ?? l10n.documentFileHint),
            OutlinedButton(
              onPressed: _busy ? null : _pick,
              child: Text(
                _file == null
                    ? l10n.documentChooseFile
                    : l10n.documentChangeFile,
              ),
            ),
          ],
        ),
      ),
    ],
  );

  List<Widget> _textFields(AppLocalizations l10n) => [
    LabeledField(
      label: l10n.documentName,
      child: TextFormField(
        controller: _name,
        maxLength: 120,
        decoration: InputDecoration(
          counterText: '',
          helperText: l10n.documentNameHint,
          helperMaxLines: 2,
        ),
        validator: (v) =>
            v == null || v.trim().isEmpty ? l10n.documentNameRequired : null,
      ),
    ),
    LabeledField(
      label: l10n.documentDescription,
      child: TextFormField(
        controller: _description,
        maxLength: 300,
        maxLines: 3,
        decoration: InputDecoration(
          counterText: '',
          helperText: l10n.documentDescriptionHint,
        ),
      ),
    ),
  ];

  Widget _audienceCard(AppLocalizations l10n) => SheetCard(
    title: l10n.documentWho,
    children: [
      Text(l10n.documentWhoHint),
      _audienceBox(l10n.documentAll, _audience.isEmpty, (_) => _audience = {}),
      const Divider(height: 1),
      LayoutBuilder(
        builder: (context, box) => Wrap(
          spacing: AppSpacing.l,
          children: [
            for (final kind in documentKinds.keys)
              SizedBox(
                width: box.maxWidth < 520
                    ? box.maxWidth
                    : (box.maxWidth - AppSpacing.l) / 2,
                child: _audienceBox(
                  presetName(l10n, kind),
                  _audience.contains(kind),
                  (on) => _audience = on
                      ? {..._audience, kind}
                      : ({..._audience}..remove(kind)),
                  hint: presetHint(l10n, kind),
                ),
              ),
          ],
        ),
      ),
    ],
  );

  Widget _audienceBox(
    String label,
    bool value,
    ValueChanged<bool> set, {
    String? hint,
  }) => CheckboxListTile(
    contentPadding: EdgeInsets.zero,
    controlAffinity: ListTileControlAffinity.leading,
    title: Text(label),
    subtitle: hint == null ? null : Text(hint),
    value: value,
    onChanged: (on) => setState(() => set(on!)),
  );

  Widget _buttons(AppLocalizations l10n, bool adding) => Wrap(
    spacing: AppSpacing.m,
    runSpacing: AppSpacing.m,
    children: [
      FilledButton(
        onPressed: _busy ? null : _save,
        child: Text(l10n.documentSave),
      ),
      OutlinedButton(
        onPressed: () => Navigator.of(context).pop(),
        child: Text(CoreLocalizations.of(context).cancel),
      ),
      if (!adding)
        OutlinedButton(
          onPressed: _busy ? null : _remove,
          child: Text(l10n.rulebookRemove),
        ),
    ],
  );

  Future<void> _pick() async {
    final l10n = AppLocalizations.of(context);
    try {
      final picked = await ref.read(pickFilesProvider)(
        accept: 'application/pdf,.pdf',
        multiple: false,
      );
      if (picked.isNotEmpty) setState(() => _file = picked.single);
    } on UnsupportedError {
      if (mounted) {
        Toasts.of(context).show(l10n.fileUploadWebOnly, kind: ToastKind.error);
      }
    }
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final l10n = AppLocalizations.of(context);
    final toasts = Toasts.of(context);
    final repo = ref.read(documentsRepositoryProvider);
    final old = widget.document;
    if (old == null && _file == null) {
      toasts.show(l10n.documentFileRequired, kind: ToastKind.error);
      return;
    }
    await _run(() async {
      if (old == null) {
        await repo.add(
          widget.eventId,
          name: _name.text.trim(),
          description: _description.text.trim(),
          audience: _audience,
          fileName: _file!.name,
          bytes: _file!.bytes,
        );
      } else {
        await repo.edit(
          widget.eventId,
          old.id,
          name: _name.text.trim(),
          description: _description.text.trim(),
          audience: _audience,
        );
      }
      toasts.show(l10n.documentSaved, kind: ToastKind.success);
    });
  }

  Future<void> _remove() => _run(
    () => ref
        .read(documentsRepositoryProvider)
        .delete(widget.eventId, widget.document!.id),
  );

  Future<void> _run(Future<void> Function() action) async {
    final l10n = AppLocalizations.of(context);
    final toasts = Toasts.of(context);
    final navigator = Navigator.of(context);
    setState(() => _busy = true);
    try {
      await action();
      ref.invalidate(documentsProvider(widget.eventId));
      navigator.pop();
    } catch (e) {
      toasts.show(
        e is DioException && e.response?.statusCode == 400
            ? errorMessage(l10n, e, l10n.documentUploadError)
            : l10n.documentFailed,
        kind: ToastKind.error,
      );
      if (mounted) setState(() => _busy = false);
    }
  }
}
