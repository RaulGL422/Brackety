import 'package:brackety_core/brackety_core.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/club_repository.dart';
import '../../events/data/event_settings.dart';
import '../../events/data/podium_rules.dart';
import '../../events/state/club_providers.dart';

/// «Premios»: whether the event gives medals. The event's choice; a category with its own podium
/// rules keeps theirs. Saved at once, as the rest of the settings.
class PrizesEditor extends ConsumerStatefulWidget {
  const PrizesEditor({
    super.key,
    required this.eventId,
    required this.settings,
  });

  final String eventId;
  final EventSettings settings;

  @override
  ConsumerState<PrizesEditor> createState() => _PrizesEditorState();
}

class _PrizesEditorState extends ConsumerState<PrizesEditor> {
  late var _prizes = widget.settings.podium.prizes;
  var _saving = false;

  Future<void> _save(Prizes prizes) async {
    final l10n = AppLocalizations.of(context);
    final toasts = Toasts.of(context);
    final savedText = CoreLocalizations.of(context).saved;
    final before = _prizes;
    setState(() {
      _prizes = prizes;
      _saving = true;
    });
    try {
      await ref
          .read(clubRepositoryProvider)
          .saveOptions(
            widget.eventId,
            widget.settings,
            podium: widget.settings.podium.copyWith(prizes: prizes).sendable,
          );
      ref.invalidate(eventSettingsProvider(widget.eventId));
      toasts.show(savedText, duration: const Duration(seconds: 1));
    } on DioException {
      if (mounted) setState(() => _prizes = before);
      toasts.show(l10n.saveError, kind: ToastKind.error);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return RadioGroup<Prizes>(
      groupValue: _prizes,
      onChanged: (p) {
        if (p != null && !_saving && p != _prizes) _save(p);
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(l10n.prizesHow, style: text.titleMedium),
          ),
          Card(
            margin: const EdgeInsets.only(top: AppSpacing.s),
            child: Column(
              children: [
                RadioListTile<Prizes>(
                  value: Prizes.none,
                  title: Text(l10n.prizesNone),
                  subtitle: Text(l10n.prizesNoneHint),
                ),
                const Divider(height: 1),
                RadioListTile<Prizes>(
                  value: Prizes.byGroup,
                  title: Text(l10n.prizesByGroup),
                  subtitle: Text(l10n.prizesByGroupHint),
                ),
                const Divider(height: 1),
                ListTile(
                  enabled: false,
                  leading: const Icon(Icons.lock_outline),
                  title: Text(l10n.prizesByStanding),
                  subtitle: Text(l10n.prizesByStandingHint),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
