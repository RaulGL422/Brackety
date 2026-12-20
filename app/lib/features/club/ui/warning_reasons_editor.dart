import 'package:brackety_core/brackety_core.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/club_repository.dart';
import '../../events/data/event_settings.dart';
import '../../events/state/club_providers.dart';
import 'reason_tags.dart';

/// The warning reasons the mat manager picks with one tap (F1-4): the sport's until the club changes them. Saved at
/// once, as the rest of the settings. "Otro" is always there on the scoreboard.
class WarningReasonsEditor extends ConsumerStatefulWidget {
  const WarningReasonsEditor({
    super.key,
    required this.eventId,
    required this.settings,
  });

  final String eventId;
  final EventSettings settings;

  @override
  ConsumerState<WarningReasonsEditor> createState() =>
      _WarningReasonsEditorState();
}

class _WarningReasonsEditorState extends ConsumerState<WarningReasonsEditor> {
  late List<String>? _own = widget.settings.ownWarningReasons;
  var _saving = false;

  List<String> get _shown => _own ?? widget.settings.sportWarningReasons;

  /// Null goes back to the sport's list.
  Future<void> _save(List<String>? reasons) async {
    final l10n = AppLocalizations.of(context);
    final toasts = Toasts.of(context);
    final savedText = CoreLocalizations.of(context).saved;
    final before = _own;
    setState(() {
      _own = reasons;
      _saving = true;
    });
    try {
      await ref
          .read(clubRepositoryProvider)
          .saveWarningReasons(widget.eventId, reasons);
      ref.invalidate(eventSettingsProvider(widget.eventId));
      toasts.show(savedText, duration: const Duration(seconds: 1));
    } on DioException {
      if (mounted) setState(() => _own = before);
      toasts.show(l10n.saveError, kind: ToastKind.error);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          _own == null ? l10n.warningReasonsSportHint : l10n.warningReasonsHint,
        ),
        const SizedBox(height: AppSpacing.s),
        ReasonTags(reasons: _shown, enabled: !_saving, onChanged: _save),
        if (_own != null)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              onPressed: _saving ? null : () => _save(null),
              child: Text(l10n.warningReasonsUseSport),
            ),
          ),
      ],
    );
  }
}
