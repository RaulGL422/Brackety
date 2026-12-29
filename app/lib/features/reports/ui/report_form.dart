import 'package:brackety_core/brackety_core.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error_codes.dart';
import '../../../core/settings_style.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../auth/data/api_error.dart';
import '../../auth/ui/auth_texts.dart';
import '../../events/data/my_event.dart';
import '../../events/state/events_providers.dart';
import '../data/reports_repository.dart';
import '../state/reports_providers.dart';
import 'report_notice.dart';

class ReportForm extends ConsumerStatefulWidget {
  const ReportForm({super.key});

  @override
  ConsumerState<ReportForm> createState() => _ReportFormState();
}

class _ReportFormState extends ConsumerState<ReportForm> {
  final _form = GlobalKey<FormState>();
  final _notice = GlobalKey();
  final _reason = TextEditingController();
  final _description = TextEditingController();
  var _type = ReportType.error;
  String? _eventId;
  var _sending = false;
  var _sent = false;

  /// Why the last one was not sent; what was written stays.
  String? _failure;

  @override
  void dispose() {
    _reason.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (!_form.currentState!.validate()) return;
    // The events are still loading: there is no field to say it is missing.
    if (_type == ReportType.event && _eventId == null) return;
    setState(() {
      _sending = true;
      _sent = false;
      _failure = null;
    });
    final failure = await _post(AppLocalizations.of(context));
    if (!mounted) return;
    if (failure == null) {
      // Clear after reset: a reset field takes back the text of its last build.
      _form.currentState!.reset();
      _reason.clear();
      _description.clear();
      ref.invalidate(myReportsProvider);
    }
    setState(() {
      _sending = false;
      _sent = failure == null;
      _failure = failure;
    });
    // The button is far below the notice on a phone.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final notice = _notice.currentContext;
      if (notice != null) Scrollable.ensureVisible(notice);
    });
  }

  /// Null once sent, or why it was not. Apart from [_send]: with the reason in a variable of its own
  /// that a closure read after the try, dart2js compiled the check on it wrong and the form stayed full.
  Future<String?> _post(AppLocalizations l10n) async {
    try {
      await ref
          .read(reportsRepositoryProvider)
          .send(
            type: _type,
            reason: _reason.text.trim(),
            description: _description.text.trim(),
            eventId: _type == ReportType.event ? _eventId : null,
          );
      return null;
    } on DioException catch (e) {
      final error = ApiError.from(e);
      return error.noResponse
          ? l10n.reportOffline
          : errorMessage(l10n, e, apiErrorMessage(l10n, error));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Form(
      key: _form,
      autovalidateMode: AutovalidateMode.onUserInteractionIfError,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.l,
        children: [
          if (_sent || _failure != null)
            ReportNotice(
              key: _notice,
              title: _sent ? l10n.reportSent : l10n.reportNotSent,
              text: _failure ?? l10n.reportSentHint,
              failed: !_sent,
            ),
          _TypePicker(
            selected: _type,
            onChanged: (type) => setState(() => _type = type),
          ),
          if (_type == ReportType.event)
            _EventField(
              eventId: _eventId,
              onChanged: (id) => setState(() => _eventId = id),
            ),
          LabeledField(
            label: l10n.reportReason,
            child: TextFormField(
              controller: _reason,
              maxLength: ReportsRepository.reasonMaxLength,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(counterText: ''),
              validator: (value) =>
                  _isBlank(value) ? l10n.reportReasonRequired : null,
            ),
          ),
          LabeledField(
            label: l10n.reportDescription,
            child: TextFormField(
              controller: _description,
              maxLength: ReportsRepository.descriptionMaxLength,
              minLines: 4,
              maxLines: 10,
              decoration: InputDecoration(
                counterText: '',
                helperText: l10n.reportDescriptionHint,
                helperMaxLines: 6,
              ),
              validator: (value) =>
                  _isBlank(value) ? l10n.reportDescriptionRequired : null,
            ),
          ),
          FilledButton(
            onPressed: _sending ? null : _send,
            child: Text(l10n.reportSend),
          ),
        ],
      ),
    );
  }
}

bool _isBlank(String? value) => value == null || value.trim().isEmpty;

class _TypePicker extends StatelessWidget {
  const _TypePicker({required this.selected, required this.onChanged});

  final ReportType selected;
  final ValueChanged<ReportType> onChanged;

  @override
  Widget build(BuildContext context) {
    final core = CoreLocalizations.of(context);
    final buttons = [
      for (final type in ReportType.values)
        ChoiceButton(
          label: type.label(core),
          selected: type == selected,
          onPressed: () => onChanged(type),
        ),
    ];
    final stacked = WindowSize.of(context) == WindowSize.compact;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s,
      children: [
        Text(
          AppLocalizations.of(context).reportWhat,
          style: Theme.of(context).textTheme.labelLarge
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        if (stacked)
          ...buttons
        else
          Row(
            spacing: AppSpacing.s,
            children: [for (final button in buttons) Expanded(child: button)],
          ),
      ],
    );
  }
}

/// «¿En qué evento?»: only the account's own events.
class _EventField extends ConsumerWidget {
  const _EventField({required this.eventId, required this.onChanged});

  final String? eventId;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return AsyncView<List<MyEvent>>(
      value: ref.watch(myEventsProvider),
      onRetry: () => ref.invalidate(myEventsProvider),
      data: (events) => LabeledField(
        label: l10n.reportEvent,
        child: DropdownButtonFormField<String>(
          // An event taken away meanwhile is no longer an option.
          initialValue: events.any((e) => e.id == eventId) ? eventId : null,
          isExpanded: true,
          decoration: InputDecoration(
            helperText: events.isEmpty ? l10n.reportNoEvents : null,
            helperMaxLines: 4,
          ),
          items: [
            for (final event in events)
              DropdownMenuItem(
                value: event.id,
                child: Text(event.name, overflow: TextOverflow.ellipsis),
              ),
          ],
          onChanged: onChanged,
          validator: (value) => value == null ? l10n.reportEventRequired : null,
        ),
      ),
    );
  }
}
