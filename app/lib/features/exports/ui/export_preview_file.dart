import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../data/export_models.dart';

/// A PDF page as the server draws it: A4 (turned when wide), title, event and date, the table and the footer.
/// The real size scaled to fit; pinch or scroll to zoom in.
class PdfPagePreview extends StatelessWidget {
  const PdfPagePreview({super.key, required this.preview, required this.table});

  final ExportPreview preview;
  final ExportPreviewTable table;

  // A4 in points, as the server's PDF.
  static const _short = 595.0;
  static const _long = 842.0;

  @override
  Widget build(BuildContext context) {
    final split = preview.tables.length > 1;
    // Paper is white in both themes: it shows the printed file.
    const ink = Color(0xFF1F1F1F);
    const muted = Color(0xFF616161);
    return InteractiveViewer(
      maxScale: 4,
      child: Center(
        child: FittedBox(
          child: Container(
            width: preview.landscape ? _long : _short,
            height: preview.landscape ? _short : _long,
            padding: const EdgeInsets.fromLTRB(36, 36, 36, 24),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: Theme.of(context).colorScheme.outline),
              boxShadow: const [
                BoxShadow(blurRadius: 8, color: Colors.black26),
              ],
            ),
            child: DefaultTextStyle(
              style: const TextStyle(fontSize: 8, color: ink),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    preview.title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    preview.heading,
                    style: const TextStyle(fontSize: 9, color: muted),
                  ),
                  if (split) ...[
                    const SizedBox(height: 10),
                    Text(
                      table.name,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const NeverScrollableScrollPhysics(),
                      child: _PageTable(table: table),
                    ),
                  ),
                  Text(
                    preview.footer,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 7, color: muted),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PageTable extends StatelessWidget {
  const _PageTable({required this.table});

  final ExportPreviewTable table;

  @override
  Widget build(BuildContext context) {
    const line = BorderSide(color: Color(0xFFBDBDBD), width: 0.5);
    Widget cell(String? text, {bool bold = false}) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 2),
      child: Text(
        text ?? '',
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: bold ? const TextStyle(fontWeight: FontWeight.w700) : null,
      ),
    );
    final more = table.totalRows - table.rows.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Table(
          border: const TableBorder(
            top: line,
            bottom: line,
            horizontalInside: line,
          ),
          children: [
            TableRow(
              decoration: const BoxDecoration(color: Color(0xFFEEEEEE)),
              children: [for (final h in table.headers) cell(h, bold: true)],
            ),
            for (final row in table.rows)
              TableRow(children: [for (final value in row) cell(value)]),
          ],
        ),
        if (more > 0)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              AppLocalizations.of(context).exportMoreRows(more),
              style: const TextStyle(fontStyle: FontStyle.italic),
            ),
          ),
      ],
    );
  }
}

/// A CSV or Excel sheet as a spreadsheet shows it: column letters, row numbers, the titles in row 1.
class SpreadsheetPreview extends StatelessWidget {
  const SpreadsheetPreview({super.key, required this.table});

  final ExportPreviewTable table;

  /// A, B… Z, AA, AB…
  static String letters(int index) {
    var n = index + 1;
    var name = '';
    while (n > 0) {
      final rest = (n - 1) % 26;
      name = String.fromCharCode(65 + rest) + name;
      n = (n - 1) ~/ 26;
    }
    return name;
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final line = BorderSide(color: colors.outlineVariant);
    Widget cell(
      String? value, {
      bool bold = false,
      bool chrome = false,
      bool center = false,
    }) => Container(
      constraints: const BoxConstraints(
        maxWidth: AppSizes.compactTableColumnWidth,
        minWidth: 32,
      ),
      color: chrome ? colors.surfaceContainerHigh : null,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s,
        vertical: AppSpacing.xs,
      ),
      // Only as wide as its text, as a cell's own.
      alignment: center ? Alignment.center : AlignmentDirectional.centerStart,
      child: Text(
        value ?? '',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: (chrome ? text.labelSmall : text.bodySmall)?.copyWith(
          fontWeight: bold ? FontWeight.w700 : null,
          color: chrome ? colors.onSurfaceVariant : null,
        ),
      ),
    );
    final more = table.totalRows - table.rows.length;
    final width = table.headers.length;
    return Scrollbar(
      child: SingleChildScrollView(
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Table(
            defaultColumnWidth: const IntrinsicColumnWidth(),
            border: TableBorder.all(color: line.color),
            children: [
              TableRow(
                children: [
                  cell('', chrome: true),
                  for (var i = 0; i < width; i++)
                    cell(letters(i), chrome: true, center: true),
                ],
              ),
              TableRow(
                children: [
                  cell('1', chrome: true, center: true),
                  for (final h in table.headers) cell(h, bold: true),
                ],
              ),
              for (final (i, row) in table.rows.indexed)
                TableRow(
                  children: [
                    cell('${i + 2}', chrome: true, center: true),
                    for (final value in row) cell(value),
                  ],
                ),
              if (more > 0)
                TableRow(
                  children: [
                    cell('…', chrome: true, center: true),
                    cell(AppLocalizations.of(context).exportMoreRows(more)),
                    for (var i = 1; i < width; i++) cell(''),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
