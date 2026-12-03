import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../data/export_models.dart';
import '../state/export_controller.dart';
import 'export_preview_file.dart';

/// The file as it will come out, updated a moment after each change: its name and rows, and each of its tables
/// (a page, a worksheet or a CSV of the .zip) drawn as a PDF page or as a spreadsheet.
class ExportPreviewPane extends ConsumerStatefulWidget {
  const ExportPreviewPane({super.key, required this.eventId});

  final String eventId;

  @override
  ConsumerState<ExportPreviewPane> createState() => _ExportPreviewPaneState();
}

class _ExportPreviewPaneState extends ConsumerState<ExportPreviewPane> {
  var _table = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final draft = ref.watch(exportDraftProvider(widget.eventId));
    final preview = ref.watch(exportPreviewProvider(widget.eventId));
    final shown = preview.value;
    if (draft == null || draft.columns.isEmpty) {
      return Center(child: Text(l10n.exportNoColumns));
    }
    final tables = shown?.tables ?? const <ExportPreviewTable>[];
    final index = _table.clamp(0, tables.isEmpty ? 0 : tables.length - 1);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            l10n.exportStepPreview,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        if (shown != null) _FileLine(preview: shown, format: draft.format),
        const SizedBox(height: AppSpacing.s),
        SizedBox(
          height: AppSpacing.xs,
          child: preview.isLoading ? const LinearProgressIndicator() : null,
        ),
        if (preview.hasError && !preview.isLoading) const _PreviewError(),
        if (tables.length > 1) ...[
          const SizedBox(height: AppSpacing.s),
          _TablePicker(
            tables: tables,
            selected: index,
            onSelected: (i) => setState(() => _table = i),
          ),
        ],
        const SizedBox(height: AppSpacing.s),
        Expanded(
          child: switch (shown) {
            null => const SizedBox.shrink(),
            ExportPreview(totalRows: 0) => Text(l10n.exportPreviewEmpty),
            _ =>
              draft.format == ExportFormat.pdf
                  ? PdfPagePreview(preview: shown, table: tables[index])
                  : SpreadsheetPreview(table: tables[index]),
          },
        ),
      ],
    );
  }
}

/// The exact name of the file and how many rows it has.
class _FileLine extends StatelessWidget {
  const _FileLine({required this.preview, required this.format});

  final ExportPreview preview;
  final ExportFormat format;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final icon = switch (format) {
      ExportFormat.pdf => Icons.picture_as_pdf_outlined,
      _ when preview.fileName.endsWith('.zip') => Icons.folder_zip_outlined,
      _ => Icons.table_chart_outlined,
    };
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xs),
      child: Row(
        children: [
          Icon(icon, size: 20, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: AppSpacing.s),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: preview.fileName,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  TextSpan(
                    text: ' · ${l10n.exportRowsTotal(preview.totalRows)}',
                  ),
                ],
              ),
              style: theme.textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}

/// One tab per page, worksheet or file, as the split makes them.
class _TablePicker extends StatelessWidget {
  const _TablePicker({
    required this.tables,
    required this.selected,
    required this.onSelected,
  });

  final List<ExportPreviewTable> tables;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        spacing: AppSpacing.s,
        children: [
          for (final (i, table) in tables.indexed)
            ChoiceChip(
              label: Text('${table.name} (${table.totalRows})'),
              selected: i == selected,
              onSelected: (_) => onSelected(i),
            ),
        ],
      ),
    );
  }
}

class _PreviewError extends StatelessWidget {
  const _PreviewError();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.s),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: Theme.of(context).colorScheme.error),
          const SizedBox(width: AppSpacing.s),
          Expanded(
            child: Text(AppLocalizations.of(context).exportPreviewError),
          ),
        ],
      ),
    );
  }
}
