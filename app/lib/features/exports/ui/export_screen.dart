import 'package:brackety_core/brackety_core.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/download/file_download.dart';
import '../../../core/up_button.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../data/export_models.dart';
import '../data/export_repository.dart';
import '../state/export_controller.dart';
import 'export_columns.dart';
import 'export_preview_pane.dart';
import 'export_rows.dart';
import 'export_sections.dart';

/// The single way in to every download of the app (docs/producto/exportaciones-descargas.md): the custom export
/// set up as [preset], ready to download as it is or after adjusting it.
Future<void> openExport(
  BuildContext context,
  String eventId,
  ExportPreset preset,
) => context.push('/events/$eventId/club/export?preset=${preset.key}');

/// Custom exports (docs/producto/exportaciones.md): the club builds the file and sees it as it goes. Wide, the
/// settings on the left and the preview on the right; narrow, one step at a time. With a [preset] (one of the
/// app's downloads) its sheet is fixed, it opens on the preview, and what is downloaded is kept for next time.
class ExportScreen extends ConsumerStatefulWidget {
  const ExportScreen({super.key, required this.eventId, this.preset});

  final String eventId;
  final ExportPreset? preset;

  @override
  ConsumerState<ExportScreen> createState() => _ExportScreenState();
}

class _ExportScreenState extends ConsumerState<ExportScreen> {
  static const _stepCount = 5;

  /// A download's sheet is fixed: no first step.
  late final _firstStep = widget.preset == null ? 0 : 1;

  /// A download opens on its preview, ready to download.
  late var _step = widget.preset == null ? 0 : _stepCount - 1;
  var _busy = false;

  /// What this person adjusted last time, rather than the built-in one.
  var _saved = false;

  @override
  void initState() {
    super.initState();
    if (widget.preset case final preset?) _load(preset);
  }

  Future<void> _load(ExportPreset preset, {bool reset = false}) async {
    final repository = ref.read(exportRepositoryProvider);
    try {
      final view = reset
          ? await repository.resetPreset(widget.eventId, preset)
          : await repository.preset(widget.eventId, preset);
      if (!mounted) return;
      ref.read(exportDraftProvider(widget.eventId).notifier).start(view.draft);
      setState(() => _saved = view.saved);
    } on DioException {
      if (mounted) {
        Toasts.of(
          context,
        ).show(AppLocalizations.of(context).exportError, kind: ToastKind.error);
      }
    }
  }

  ({String eventId, String language}) get _sheetsKey => (
    eventId: widget.eventId,
    language: Localizations.localeOf(context).languageCode == 'en'
        ? 'en'
        : 'es',
  );

  Future<void> _download(ExportSheet sheet, ExportDraft draft) async {
    final l10n = AppLocalizations.of(context);
    final toasts = Toasts.of(context);
    final personal = [
      for (final key in draft.columns)
        if (sheet.field(key)!.isPersonal)
          draft.titles[key] ?? sheet.field(key)!.title,
    ];
    if (personal.isNotEmpty && !await _confirmPersonal(personal)) return;
    setState(() => _busy = true);
    try {
      final file = await ref
          .read(exportRepositoryProvider)
          .download(widget.eventId, draft);
      await ref.read(saveFileProvider)(file.name, file.bytes, file.mimeType);
      if (widget.preset case final preset?) {
        await ref
            .read(exportRepositoryProvider)
            .savePreset(widget.eventId, preset, draft);
        if (mounted) setState(() => _saved = true);
      }
    } on DioException {
      toasts.show(l10n.exportError, kind: ToastKind.error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<bool> _confirmPersonal(List<String> columns) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        icon: const Icon(Icons.shield_outlined),
        title: Text(l10n.exportPersonalTitle),
        content: Text(l10n.exportPersonalBody(columns.join(', '))),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(CoreLocalizations.of(context).cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.exportDownload),
          ),
        ],
      ),
    );
    return confirmed ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final key = _sheetsKey;
    // Watched from the start, so a download's settings are kept while the sheets arrive.
    final draft = ref.watch(exportDraftProvider(widget.eventId));
    return Scaffold(
      appBar: AppBar(
        leading: UpButton(
          label: l10n.eventClubPanel,
          fallback: '/events/${widget.eventId}/club',
        ),
        leadingWidth: UpButton.leadingWidth(context),
        title: Text(l10n.exportCustom),
        actions: [
          if (widget.preset case final preset? when _saved)
            TextButton(
              onPressed: _busy ? null : () => _load(preset, reset: true),
              child: Text(l10n.exportReset),
            ),
        ],
        bottom: _busy
            ? const PreferredSize(
                preferredSize: Size.fromHeight(AppSpacing.xs),
                child: LinearProgressIndicator(),
              )
            : null,
      ),
      body: AsyncView(
        value: ref.watch(exportSheetsProvider(key)),
        onRetry: () => ref.invalidate(exportSheetsProvider(key)),
        data: (sheets) {
          if (draft == null) {
            // The first sheet to start with, once they arrive; a download's comes with it.
            if (sheets.isNotEmpty && widget.preset == null) {
              Future.microtask(
                () => ref
                    .read(exportDraftProvider(widget.eventId).notifier)
                    .pickSheet(sheets.first),
              );
            }
            return const Center(child: CircularProgressIndicator());
          }
          final sheet = sheets.firstWhere((s) => s.key == draft.sheet);
          return WindowSize.of(context) == WindowSize.expanded
              ? _wide(sheets, sheet, draft)
              : _steps(sheets, sheet, draft);
        },
      ),
    );
  }

  Widget _settings(
    List<ExportSheet> sheets,
    ExportSheet sheet,
    ExportDraft draft,
    int step,
  ) {
    final edit = ExportEdit(
      eventId: widget.eventId,
      sheet: sheet,
      draft: draft,
    );
    return switch (step) {
      0 => SheetChoice(eventId: widget.eventId, sheets: sheets, draft: draft),
      1 => ColumnsEditor(edit),
      2 => RowsEditor(edit),
      _ => FileOptions(edit),
    };
  }

  Widget _downloadButton(ExportSheet sheet, ExportDraft draft) {
    final l10n = AppLocalizations.of(context);
    return FilledButton.icon(
      onPressed: _busy || draft.columns.isEmpty
          ? null
          : () => _download(sheet, draft),
      icon: const Icon(Icons.download),
      label: Text(l10n.exportDownload),
    );
  }

  Widget _wide(List<ExportSheet> sheets, ExportSheet sheet, ExportDraft draft) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          width: AppSizes.formMaxWidth,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  children: [
                    for (var step = _firstStep; step < _stepCount - 1; step++)
                      _settings(sheets, sheet, draft, step),
                  ],
                ),
              ),
              const Divider(height: 1),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.l),
                child: _downloadButton(sheet, draft),
              ),
            ],
          ),
        ),
        const VerticalDivider(width: 1),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: ExportPreviewPane(eventId: widget.eventId),
          ),
        ),
      ],
    );
  }

  Widget _steps(
    List<ExportSheet> sheets,
    ExportSheet sheet,
    ExportDraft draft,
  ) {
    final l10n = AppLocalizations.of(context);
    final last = _step == _stepCount - 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.l,
            AppSpacing.l,
            AppSpacing.l,
            0,
          ),
          child: Text(
            l10n.exportStepOf(_step - _firstStep + 1, _stepCount - _firstStep),
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        Expanded(
          child: last
              ? Padding(
                  padding: const EdgeInsets.all(AppSpacing.l),
                  child: ExportPreviewPane(eventId: widget.eventId),
                )
              : ListView(
                  padding: const EdgeInsets.all(AppSpacing.l),
                  children: [_settings(sheets, sheet, draft, _step)],
                ),
        ),
        const Divider(height: 1),
        _stepButtons(sheet, draft, last),
      ],
    );
  }

  Widget _stepButtons(ExportSheet sheet, ExportDraft draft, bool last) {
    final l10n = AppLocalizations.of(context);
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.m),
        // With large text the buttons stack instead of overflowing.
        child: OverflowBar(
          alignment: _step > _firstStep
              ? MainAxisAlignment.spaceBetween
              : MainAxisAlignment.end,
          overflowAlignment: OverflowBarAlignment.end,
          overflowSpacing: AppSpacing.s,
          spacing: AppSpacing.s,
          children: [
            if (_step > _firstStep)
              TextButton.icon(
                onPressed: () => setState(() => _step--),
                icon: const Icon(Icons.arrow_back),
                label: Text(l10n.exportBack),
              ),
            if (last)
              _downloadButton(sheet, draft)
            else
              FilledButton.icon(
                onPressed: () => setState(() => _step++),
                icon: const Icon(Icons.arrow_forward),
                label: Text(l10n.exportNext),
              ),
          ],
        ),
      ),
    );
  }
}
