import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/run_action.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../data/reports_api.dart';
import '../state/reports_controller.dart';

/// One report: what it says and who sent it, and its state and notes to change.
class ReportDetailView extends ConsumerStatefulWidget {
  const ReportDetailView({
    super.key,
    required this.report,
    required this.showBack,
  });

  final AdminReport report;
  final bool showBack;

  @override
  ConsumerState<ReportDetailView> createState() => _ReportDetailViewState();
}

class _ReportDetailViewState extends ConsumerState<ReportDetailView> {
  late final _notes = TextEditingController(text: widget.report.notes);
  late var _status = widget.report.status;
  var _saving = false;

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    setState(() => _saving = true);
    await runAction(
      context,
      () => ref
          .read(selectedReportProvider.notifier)
          .review(widget.report, _status, _notes.text.trim()),
      done: (_) => l10n.reportSaved,
      notFound: l10n.reportGone,
    );
    if (mounted) setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.showBack)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                icon: const Icon(Icons.chevron_left),
                label: Text(l10n.reportsTitle),
                onPressed: ref.read(selectedReportProvider.notifier).close,
              ),
            ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.l),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.l,
                children: [
                  _Said(widget.report),
                  _StatusPicker(
                    selected: _status,
                    onChanged: (status) => setState(() => _status = status),
                  ),
                  _NotesField(_notes),
                  FilledButton(
                    onPressed: _saving ? null : _save,
                    child: Text(l10n.reportSave),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// What the user sent.
class _Said extends StatelessWidget {
  const _Said(this.report);

  final AdminReport report;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final type = report.type.label(CoreLocalizations.of(context));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(report.reason, style: text.headlineSmall),
        ),
        const SizedBox(height: AppSpacing.m),
        for (final (name, value) in [
          (l10n.reportType, type),
          (l10n.reportAuthor, report.author ?? l10n.reportNoAuthor),
          if (report.type == ReportType.event)
            (l10n.reportEvent, report.eventName ?? l10n.reportNoEvent),
          (
            l10n.reportSent,
            l10n.reportDate(report.createdAt, report.createdAt),
          ),
        ])
          _Fact(name: name, value: value),
        const SizedBox(height: AppSpacing.s),
        SelectableText(report.description, style: text.bodyLarge),
      ],
    );
  }
}

class _StatusPicker extends StatelessWidget {
  const _StatusPicker({required this.selected, required this.onChanged});

  final ReportStatus selected;
  final ValueChanged<ReportStatus> onChanged;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: AppSpacing.xs,
    children: [
      _FieldName(AppLocalizations.of(context).reportStatus),
      Wrap(
        spacing: AppSpacing.s,
        runSpacing: AppSpacing.s,
        children: [
          for (final status in ReportStatus.values)
            ChoiceButton(
              label: status.label(CoreLocalizations.of(context)),
              selected: status == selected,
              onPressed: () => onChanged(status),
            ),
        ],
      ),
    ],
  );
}

class _NotesField extends StatelessWidget {
  const _NotesField(this.controller);

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.xs,
        children: [
          _FieldName(l10n.reportNotes),
          TextField(
            controller: controller,
            maxLength: ReportsApi.notesMaxLength,
            minLines: 3,
            maxLines: 8,
            decoration: InputDecoration(
              counterText: '',
              helperText: l10n.reportNotesHint,
              helperMaxLines: 3,
            ),
          ),
        ],
      ),
    );
  }
}

class _FieldName extends StatelessWidget {
  const _FieldName(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: Theme.of(context).textTheme.labelLarge
        ?.copyWith(fontWeight: FontWeight.w700),
  );
}

class _Fact extends StatelessWidget {
  const _Fact({required this.name, required this.value});

  final String name;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s),
      child: MergeSemantics(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.s,
          children: [
            Expanded(
              child: Text(
                name,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            Expanded(
              flex: 3,
              child: Text(value, style: theme.textTheme.bodyMedium),
            ),
          ],
        ),
      ),
    );
  }
}
