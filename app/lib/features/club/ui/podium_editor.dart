import 'package:brackety_core/brackety_core.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../auth/data/api_error.dart';
import '../../events/data/club_repository.dart';
import '../../events/data/event_settings.dart';
import '../../events/data/podium_rules.dart';
import '../../events/state/club_providers.dart';
import 'podium_fields.dart';

/// The event's medals (in «Premios») or its ties (in «Pruebas»), for every category without its own.
/// Saved at once, as the rest of the settings.
class PodiumEditor extends ConsumerStatefulWidget {
  const PodiumEditor({
    super.key,
    required this.eventId,
    required this.settings,
    required this.ties,
  });

  final String eventId;
  final EventSettings settings;

  /// The ties; otherwise the medals.
  final bool ties;

  @override
  ConsumerState<PodiumEditor> createState() => _PodiumEditorState();
}

class _PodiumEditorState extends ConsumerState<PodiumEditor> {
  late var _podium = widget.settings.podium;
  var _saving = false;

  // Medals and ties sit in two pages that save the same rules: follow what the other saved.
  @override
  void didUpdateWidget(PodiumEditor old) {
    super.didUpdateWidget(old);
    if (old.settings.podium != widget.settings.podium) {
      _podium = widget.settings.podium;
    }
  }

  Future<void> _save(PodiumRules podium) async {
    final l10n = AppLocalizations.of(context);
    final toasts = Toasts.of(context);
    final savedText = CoreLocalizations.of(context).saved;
    final before = _podium;
    setState(() {
      _podium = podium;
      _saving = true;
    });
    try {
      await ref
          .read(clubRepositoryProvider)
          .saveOptions(
            widget.eventId,
            widget.settings,
            podium: podium.sendable,
          );
      ref.invalidate(eventSettingsProvider(widget.eventId));
      toasts.show(savedText, duration: const Duration(seconds: 1));
    } on DioException catch (e) {
      if (mounted) setState(() => _podium = before);
      toasts.show(
        ApiError.from(e).code == 'PODIUM_INVALID'
            ? l10n.podiumInvalid
            : l10n.saveError,
        kind: ToastKind.error,
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    if (widget.ties) {
      return TieFields(
        value: _podium,
        onChanged: _saving ? null : _save,
        framed: true,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.l,
      children: [
        MedalFields(value: _podium, onChanged: _saving ? null : _save),
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.l),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.xs,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    l10n.podiumPerCategoryTitle,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(l10n.podiumPerCategoryBody),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
