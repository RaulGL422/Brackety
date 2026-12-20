import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/gen/app_localizations.dart';
import '../staff/ui/permission_picker.dart';
import 'document_page.dart';
import 'documents.dart';
import 'rulebook_sheet.dart';
import 'rulebook_ui.dart';
import 'rulebook_viewer.dart';

String _audienceText(AppLocalizations l10n, Set<PermissionPreset> audience) =>
    audience.isEmpty
    ? l10n.documentAll
    : audience.map((kind) => presetName(l10n, kind)).join(' · ');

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
}) => openRulebooks(
  context,
  ref,
  eventId,
  currentTest: currentTest,
  docs: ref.read(documentsProvider(eventId)).value ?? const [],
);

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
    final docs = ref.watch(documentsProvider(eventId));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AsyncView(
          value: docs,
          onRetry: () => ref.invalidate(documentsProvider(eventId)),
          data: (list) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (list.isEmpty) Text(l10n.documentsNone),
              for (final d in list) ...[
                const Divider(height: 1),
                _DocumentRow(
                  document: d,
                  onOpen: () => openDocument(context, ref, eventId, d),
                  onEdit: () => _open(context, d),
                ),
              ],
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: FilledButton.icon(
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

/// Its name, what it is for, who sees it and «Editar».
class _DocumentRow extends StatelessWidget {
  const _DocumentRow({
    required this.document,
    required this.onOpen,
    required this.onEdit,
  });

  final EventDocument document;
  final VoidCallback onOpen;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.s),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.s,
        children: [
          InkWell(
            onTap: onOpen,
            // The row reads as one: the icon adds nothing.
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: AppSizes.touchTarget,
              ),
              child: Row(
                spacing: AppSpacing.m,
                children: [
                  const Icon(Icons.insert_drive_file_outlined),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          document.name,
                          style: text.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (document.description.isNotEmpty)
                          Text(document.description, style: text.bodyMedium),
                        Text(
                          l10n.documentSeenBy(
                            _audienceText(l10n, document.audience),
                          ),
                          style: text.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          OutlinedButton(
            onPressed: onEdit,
            child: Text(l10n.documentEditShort),
          ),
        ],
      ),
    );
  }
}
