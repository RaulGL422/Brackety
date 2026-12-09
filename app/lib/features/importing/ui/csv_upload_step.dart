import 'dart:convert';

import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/upload/file_upload.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../legal/ui/legal_links.dart';
import '../data/import_csv.dart';
import '../data/import_models.dart';

/// Second step: the club picks the filled-in CSV; it is read here and its errors said by line before
/// anything is sent. [onReview] sends the rows to be checked.
class CsvUploadStep extends ConsumerStatefulWidget {
  const CsvUploadStep({
    super.key,
    required this.busy,
    required this.onDownload,
    required this.onReview,
  });

  final bool busy;
  final VoidCallback onDownload;
  final ValueChanged<List<ImportRow>> onReview;

  @override
  ConsumerState<CsvUploadStep> createState() => _CsvUploadStepState();
}

class _CsvUploadStepState extends ConsumerState<CsvUploadStep> {
  String? _file;
  CsvRead? _read;
  var _consent = false;

  Future<void> _pick() async {
    final picked = await ref.read(pickFilesProvider)(
      accept: '.csv,.txt',
      multiple: false,
    );
    if (picked.isEmpty) return;
    final file = picked.first;
    setState(() {
      _file = file.name;
      _read = readImportCsv(_text(file.bytes));
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final read = _read;
    final ready = read != null && read.errors.isEmpty && read.rows.isNotEmpty;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.l),
      children: [
        Text(l10n.importFormatTitle, style: text.titleMedium),
        const SizedBox(height: AppSpacing.s),
        Text(l10n.importCsvBody),
        const SizedBox(height: AppSpacing.m),
        Wrap(
          spacing: AppSpacing.m,
          runSpacing: AppSpacing.s,
          children: [
            FilledButton.tonalIcon(
              icon: const Icon(Icons.upload_file_outlined),
              label: Text(l10n.importPickCsv),
              onPressed: widget.busy ? null : _pick,
            ),
            TextButton.icon(
              icon: const Icon(Icons.download_outlined),
              label: Text(l10n.importTemplate),
              onPressed: widget.onDownload,
            ),
          ],
        ),
        if (read != null) ...[
          const SizedBox(height: AppSpacing.m),
          read.errors.isEmpty
              ? _ReadOk(count: read.rows.length, file: _file!)
              : _Errors(errors: read.errors),
        ],
        const SizedBox(height: AppSpacing.m),
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          value: _consent,
          onChanged: widget.busy ? null : (v) => setState(() => _consent = v!),
          title: Text(l10n.importConsent, style: text.bodySmall),
        ),
        PrivacyNotice(message: l10n.importPrivacyNotice),
        const SizedBox(height: AppSpacing.m),
        FilledButton.icon(
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(AppSizes.touchTarget),
          ),
          icon: const Icon(Icons.fact_check_outlined),
          label: Text(l10n.importReview(read?.rows.length ?? 0)),
          onPressed: ready && _consent && !widget.busy
              ? () => widget.onReview(read.rows)
              : null,
        ),
      ],
    );
  }
}

/// Excel saves "CSV" in the Windows code page and "CSV UTF-8" in UTF-8: either reads well.
String _text(List<int> bytes) {
  try {
    return utf8.decode(bytes);
  } on FormatException {
    return latin1.decode(bytes);
  }
}

class _ReadOk extends StatelessWidget {
  const _ReadOk({required this.count, required this.file});

  final int count;
  final String file;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: Icon(
      Icons.check_circle_outline,
      color: BracketyColors.of(context).success,
    ),
    title: Text(AppLocalizations.of(context).importCsvRead(count, file)),
  );
}

class _Errors extends StatelessWidget {
  const _Errors({required this.errors});

  final List<CsvError> errors;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final style = TextStyle(color: scheme.onErrorContainer);
    return Semantics(
      liveRegion: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: scheme.errorContainer,
          borderRadius: BorderRadius.circular(AppRadius.m),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.m),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.xs,
            children: [
              Text(
                l10n.importCsvErrors(errors.length),
                style: style.copyWith(fontWeight: FontWeight.w600),
              ),
              for (final e in errors)
                Text(
                  l10n.importCsvLine(e.line, _problem(l10n, e)),
                  style: style,
                ),
            ],
          ),
        ),
      ),
    );
  }

  static String _problem(AppLocalizations l10n, CsvError e) =>
      switch (e.problem) {
        CsvProblem.empty => l10n.importCsvEmpty,
        CsvProblem.header => l10n.importCsvHeader(importColumns.join(';')),
        CsvProblem.extraCells => l10n.importCsvExtra,
        CsvProblem.sex => l10n.importCsvSex(e.value!),
        CsvProblem.height => l10n.importCsvHeight(e.value!),
        CsvProblem.weight => l10n.importCsvWeight(e.value!),
      };
}
