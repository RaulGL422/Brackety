import 'package:brackety_core/brackety_core.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/error_codes.dart';
import '../../l10n/gen/app_localizations.dart';
import '../events/data/my_event.dart';
import 'documents.dart';
import 'rulebook_ui.dart';
import 'rulebook_viewer.dart';

String _audienceText(AppLocalizations l10n, Set<EventRole> audience) =>
    audience.isEmpty
    ? l10n.documentAll
    : audience.map((r) => _roleName(l10n, r)).join(' · ');

String _roleName(AppLocalizations l10n, EventRole r) =>
    r == EventRole.matManager ? l10n.roleMatManager : l10n.roleGrouper;

void openDocument(
  BuildContext context,
  WidgetRef ref,
  String eventId,
  EventDocument doc,
) {
  final key = (eventId: eventId, id: doc.id);
  if (ref.read(documentPdfProvider(key)).hasError) {
    ref.invalidate(documentPdfProvider(key));
  }
  showRulebook(context, (
    title: doc.name,
    pdf: documentPdfProvider(key),
    key: '$eventId/doc/${doc.id}',
  ));
}

/// The staff's «Documentos» on the mat: the rulebooks first, then the documents of interest meant
/// for them. Without documents, the rulebooks open at once.
Future<void> openStaffDocuments(
  BuildContext context,
  WidgetRef ref,
  String eventId, {
  String? currentTest,
}) async {
  final docs = ref.read(documentsProvider(eventId)).value ?? const [];
  if (docs.isEmpty) {
    return openRulebooks(context, ref, eventId, currentTest: currentTest);
  }
  final l10n = AppLocalizations.of(context);
  final rulebooks = hasRulebooks(ref, eventId);
  final picked = await showModalBottomSheet<Object>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (sheet) => SafeArea(
      child: ListView(
        shrinkWrap: true,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.l),
            child: Text(
              l10n.documentsTitle,
              style: Theme.of(sheet).textTheme.titleLarge,
            ),
          ),
          if (rulebooks)
            ListTile(
              leading: const Icon(Icons.menu_book_outlined),
              title: Text(l10n.eventTabRulebook),
              onTap: () => Navigator.of(sheet).pop(true),
            ),
          for (final d in docs)
            ListTile(
              leading: const Icon(Icons.description_outlined),
              title: Text(d.name),
              subtitle: d.description.isEmpty ? null : Text(d.description),
              onTap: () => Navigator.of(sheet).pop(d),
            ),
        ],
      ),
    ),
  );
  if (!context.mounted) return;
  if (picked is EventDocument) {
    openDocument(context, ref, eventId, picked);
    return;
  }
  if (picked == true) {
    await openRulebooks(context, ref, eventId, currentTest: currentTest);
  }
}

/// The staff's way into the rulebooks and documents, on any of their screens. With documents it
/// says «Documentos»; with only rulebooks, the rulebook; with neither, nothing.
class DocumentsButton extends ConsumerWidget {
  const DocumentsButton({
    super.key,
    required this.eventId,
    this.color,
    this.test,
  });

  final String eventId;
  final Color? color;

  /// On the scoreboard, the match's test: its own rulebook opens at once.
  final String? test;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final documents =
        ref.watch(documentsProvider(eventId)).value?.isNotEmpty ?? false;
    if (!hasRulebooks(ref, eventId) && !documents) {
      return const SizedBox.shrink();
    }
    final l10n = AppLocalizations.of(context);
    return IconButton(
      icon: const Icon(Icons.menu_book_outlined),
      color: color,
      tooltip: documents ? l10n.eventTabDocuments : l10n.rulebookOpen,
      onPressed: () => documents
          ? openStaffDocuments(context, ref, eventId, currentTest: test)
          : openTestRulebook(context, ref, eventId, test),
    );
  }
}

/// In Ajustes › Reglamento y documentos: the documents of interest, who sees each, add and edit.
class DocumentsSection extends ConsumerWidget {
  const DocumentsSection({super.key, required this.eventId});

  final String eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final docs = ref.watch(documentsProvider(eventId));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(l10n.documentsTitle, style: text.titleMedium),
        ),
        Text(l10n.documentsHint, style: text.bodySmall),
        const SizedBox(height: AppSpacing.s),
        AsyncView(
          value: docs,
          onRetry: () => ref.invalidate(documentsProvider(eventId)),
          data: (list) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (list.isEmpty) Text(l10n.documentsNone),
              for (final d in list)
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.description_outlined),
                    title: Text(d.name),
                    subtitle: Text(
                      [
                        if (d.description.isNotEmpty) d.description,
                        _audienceText(l10n, d.audience),
                      ].join('\n'),
                    ),
                    isThreeLine: d.description.isNotEmpty,
                    onTap: () => openDocument(context, ref, eventId, d),
                    trailing: IconButton(
                      icon: const Icon(Icons.edit_outlined),
                      tooltip: l10n.documentEdit,
                      onPressed: () => _open(context, d),
                    ),
                  ),
                ),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  icon: const Icon(Icons.add),
                  label: Text(l10n.documentAdd),
                  onPressed: () => _open(context, null),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _open(BuildContext context, EventDocument? doc) =>
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => DocumentPage(eventId: eventId, document: doc),
        ),
      );
}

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
  late var _audience = widget.document?.audience ?? <EventRole>{};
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
    return Scaffold(
      appBar: AppBar(
        title: Text(adding ? l10n.documentAdd : l10n.documentEdit),
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.l),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppSizes.readingMaxWidth,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppSpacing.m,
                  children: [
                    ..._textFields(l10n),
                    Text(
                      l10n.documentWho,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    _audienceChips(l10n),
                    if (adding)
                      OutlinedButton.icon(
                        icon: const Icon(Icons.upload_file_outlined),
                        label: Text(_file?.name ?? l10n.documentChooseFile),
                        onPressed: _busy ? null : _pick,
                      ),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, AppSizes.touchTarget),
                      ),
                      onPressed: _busy ? null : _save,
                      child: Text(l10n.documentSave),
                    ),
                    if (!adding)
                      TextButton.icon(
                        icon: const Icon(Icons.delete_outline),
                        label: Text(l10n.rulebookRemove),
                        onPressed: _busy ? null : _remove,
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _textFields(AppLocalizations l10n) => [
    TextFormField(
      controller: _name,
      maxLength: 120,
      decoration: InputDecoration(labelText: l10n.documentName),
      validator: (v) =>
          v == null || v.trim().isEmpty ? l10n.documentNameRequired : null,
    ),
    TextFormField(
      controller: _description,
      maxLength: 300,
      maxLines: 3,
      decoration: InputDecoration(labelText: l10n.documentDescription),
    ),
  ];

  Widget _audienceChips(AppLocalizations l10n) => Wrap(
    spacing: AppSpacing.s,
    children: [
      ChoiceChip(
        label: Text(l10n.documentAll),
        selected: _audience.isEmpty,
        onSelected: (_) => setState(() => _audience = {}),
      ),
      for (final r in [EventRole.grouper, EventRole.matManager])
        FilterChip(
          label: Text(_roleName(l10n, r)),
          selected: _audience.contains(r),
          onSelected: (on) => setState(
            () => _audience = on
                ? {..._audience, r}
                : ({..._audience}..remove(r)),
          ),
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
