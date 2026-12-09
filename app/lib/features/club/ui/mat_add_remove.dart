import 'package:brackety_core/brackety_core.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../auth/data/api_error.dart';
import '../../events/data/club_repository.dart';
import '../../events/data/event_settings.dart';
import '../../events/data/settings_input.dart';
import '../../events/state/club_providers.dart';
import '../../events/state/events_providers.dart';
import '../../staff/data/staff_repository.dart';
import '../../staff/ui/qr_access.dart';
import 'club_panel_screen.dart';
import 'mat_referee_dialog.dart';

class MatAddRemove extends ConsumerWidget {
  const MatAddRemove({
    super.key,
    required this.eventId,
    required this.settings,
  });

  final String eventId;
  final EventSettings settings;

  /// A new mat at the end, with its referee now or later.
  Future<void> _add(BuildContext context, WidgetRef ref, int count) async {
    final choice = await chooseMatReferee(
      context,
      mat: count + 1,
      adding: true,
      referees: settings.referees,
      matReferees: settings.matReferees,
    );
    if (choice == null || !context.mounted) return;
    final id = switch (choice) {
      RefereePicked(:final id) => id,
      RefereeByQr() => null,
    };
    await saveMatReferees(context, ref, eventId, settings, [
      ...settings.matReferees,
      id,
    ]);
    if (choice case RefereeByQr(:final name) when context.mounted) {
      await createQrAccess(
        context,
        ref,
        eventId,
        StaffRole.referee,
        count + 1,
        name: name,
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final count = settings.matReferees.length;
    return Wrap(
      spacing: AppSpacing.s,
      runSpacing: AppSpacing.s,
      children: [
        TextButton.icon(
          style: TextButton.styleFrom(
            minimumSize: const Size(0, AppSizes.touchTarget),
          ),
          icon: const Icon(Icons.add),
          label: Text(l10n.settingsAddMat),
          onPressed: count >= maxMats ? null : () => _add(context, ref, count),
        ),
        TextButton.icon(
          style: TextButton.styleFrom(
            minimumSize: const Size(0, AppSizes.touchTarget),
          ),
          icon: const Icon(Icons.remove),
          label: Text(l10n.settingsRemoveMat),
          onPressed: count <= 1
              ? null
              : () async {
                  final confirmed = await confirmAction(
                    context,
                    body: l10n.settingsRemoveMatConfirm(count),
                    confirmLabel: l10n.settingsRemoveMat,
                    destructive: true,
                  );
                  if (!confirmed || !context.mounted) return;
                  await saveMatReferees(
                    context,
                    ref,
                    eventId,
                    settings,
                    settings.matReferees.sublist(0, count - 1),
                  );
                },
        ),
      ],
    );
  }
}

/// Saves the event's mats with their referees, the rest of its settings as they are.
Future<void> saveMatReferees(
  BuildContext context,
  WidgetRef ref,
  String eventId,
  EventSettings settings,
  List<String?> referees,
) async {
  final l10n = AppLocalizations.of(context);
  final toasts = Toasts.of(context);
  final saved = CoreLocalizations.of(context).saved;
  try {
    await ref
        .read(clubRepositoryProvider)
        .saveSettings(
          eventId,
          name: settings.name,
          date: settings.date,
          matReferees: referees,
          matchLength: settings.matchLength,
          pointsLimit: settings.pointsLimit,
          attendancePoints: settings.attendancePoints,
          teamMatchLength: settings.teamMatchLength,
          teamPointsLimit: settings.teamPointsLimit,
          minRest: settings.minRest,
          superiorityGap: settings.superiorityGap,
          multipleTests: settings.multipleTests,
          teamCategories: settings.teamCategories,
        );
    toasts.show(
      saved,
      kind: ToastKind.success,
      duration: const Duration(seconds: 1),
    );
  } on DioException catch (e) {
    toasts.show(switch (ApiError.from(e).code) {
      'MAT_HAS_MATCHES' => l10n.settingsMatNeedsReferee,
      'MAT_HAS_GROUPS' => l10n.settingsMatHasGroups,
      _ => saveErrorMessage(l10n, e),
    }, kind: ToastKind.error);
  }
  ref
    ..invalidate(eventSettingsProvider(eventId))
    ..invalidate(matsOverviewProvider(eventId))
    ..invalidate(myEventsProvider);
}
