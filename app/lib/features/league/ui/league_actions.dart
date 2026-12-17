import 'package:brackety_core/brackety_core.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error_codes.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../events/state/events_providers.dart';
import '../data/league_repository.dart';
import '../state/league_providers.dart';

/// Sends a change of the league and reloads what shows it; false (with a toast) when refused.
Future<bool> changeLeague(
  BuildContext context,
  WidgetRef ref,
  String eventId,
  Future<void> Function(LeagueRepository repository) call,
) async {
  final l10n = AppLocalizations.of(context);
  final toasts = Toasts.of(context);
  try {
    await call(ref.read(leagueRepositoryProvider));
    ref
      ..invalidate(leagueProvider(eventId))
      ..invalidate(leagueStandingsProvider(eventId))
      ..invalidate(leaguePrizesProvider(eventId))
      ..invalidate(myEventsProvider);
    return true;
  } on DioException catch (e) {
    toasts.show(
      errorMessage(
        l10n,
        e,
        e.response?.statusCode == 400 ? l10n.saveInvalid : l10n.saveError,
      ),
      kind: ToastKind.error,
    );
    return false;
  }
}

/// «Cerrar la liga» after a confirmation that says how many categories still wait for their
/// prizes (it closes anyway: docs/producto/premios.md, A); reopening asks nothing.
Future<bool> closeLeague(
  BuildContext context,
  WidgetRef ref,
  String eventId, {
  required bool closed,
  int undelivered = 0,
}) async {
  if (closed) {
    final l10n = AppLocalizations.of(context);
    final sure = await confirmAction(
      context,
      title: l10n.leagueClose,
      body: [
        l10n.leagueCloseConfirm,
        if (undelivered > 0) l10n.leagueCloseUndelivered(undelivered),
      ].join('\n\n'),
      confirmLabel: l10n.leagueClose,
    );
    if (!sure || !context.mounted) return false;
  }
  return changeLeague(
    context,
    ref,
    eventId,
    (r) => r.close(eventId, closed: closed),
  );
}

/// «Guardar» at the end of a page, busy while sending.
class LeagueSaveButton extends StatelessWidget {
  const LeagueSaveButton({
    super.key,
    required this.saving,
    required this.onPressed,
  });

  final bool saving;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.l),
    child: Align(
      alignment: AlignmentDirectional.centerStart,
      child: FilledButton(
        onPressed: saving ? null : onPressed,
        child: Text(CoreLocalizations.of(context).save),
      ),
    ),
  );
}
