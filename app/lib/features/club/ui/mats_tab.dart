import 'package:brackety_core/brackety_core.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../auth/data/api_error.dart';
import '../../control/control_ui.dart';
import '../../events/data/club_repository.dart';
import '../../events/data/event_settings.dart';
import '../../events/data/mat_overview.dart';
import '../../events/data/my_event.dart';
import '../../events/data/settings_input.dart';
import '../../events/data/staff_member.dart';
import '../../events/state/club_providers.dart';
import '../../events/state/events_providers.dart';
import '../../offline/state/board_providers.dart';
import '../../offline/ui/device_recovery_card.dart';
import '../../staff/data/staff_repository.dart';
import '../../staff/data/temporary_access.dart';
import '../../staff/ui/qr_access.dart';
import 'club_panel_screen.dart';
import 'mat_referee_dialog.dart';

/// «Tapices» (docs/producto/panel-club-rediseno.md, 4): everything to set the mats up, together.
/// Who referees each one (saved on choosing), putting one out of use or back, moving groups between
/// them, adding or removing mats and recovering a device that lost the network.
class MatsTab extends ConsumerWidget {
  const MatsTab({super.key, required this.eventId});

  final String eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final me = ref.watch(myEventProvider(eventId)).value;
    final isClub = me?.isClub ?? false;
    final overview = ref.watch(matsOverviewProvider(eventId));
    final settings = isClub
        ? ref.watch(eventSettingsProvider(eventId)).value
        : null;
    final mats = overview.value ?? const <MatOverview>[];
    final count = settings?.matReferees.length ?? mats.length;
    final recovers = kIsWeb && (me?.can(EventPermission.deviceImport) ?? false);
    final movesGroups =
        (me?.can(EventPermission.moveGroups) ?? false) &&
        me?.phaseState != PhaseState.notStarted;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.l),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (movesGroups) ...[
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: FilledButton.tonalIcon(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, AppSizes.touchTarget),
                      ),
                      icon: const Icon(Icons.swap_horiz),
                      label: Text(l10n.matsMoveGroups),
                      onPressed: () =>
                          context.push('/events/$eventId/mat-groups'),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.l),
                ],
                LayoutBuilder(
                  builder: (context, box) {
                    final columns = box.maxWidth >= 720 ? 2 : 1;
                    final width =
                        (box.maxWidth - AppSpacing.l * (columns - 1)) / columns;
                    return Wrap(
                      spacing: AppSpacing.l,
                      runSpacing: AppSpacing.l,
                      children: [
                        for (var i = 0; i < count; i++)
                          SizedBox(
                            width: width,
                            child: _MatCard(
                              eventId: eventId,
                              number: i + 1,
                              overview: mats
                                  .where((m) => m.number == i + 1)
                                  .firstOrNull,
                              settings: settings,
                            ),
                          ),
                      ],
                    );
                  },
                ),
                if (settings != null) ...[
                  const SizedBox(height: AppSpacing.m),
                  _AddRemove(eventId: eventId, settings: settings),
                ],
                if (recovers) ...[
                  const SizedBox(height: AppSpacing.xl),
                  DeviceRecoveryCard(eventId: eventId),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _MatCard extends ConsumerWidget {
  const _MatCard({
    required this.eventId,
    required this.number,
    required this.overview,
    required this.settings,
  });

  final String eventId;
  final int number;
  final MatOverview? overview;

  /// Only for the club, who chooses the referees.
  final EventSettings? settings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final time = DateFormat.Hm(Localizations.localeOf(context).toLanguageTag());
    final mat = overview;
    final controls = ref
        .watch(myPermissionsProvider(eventId))
        .contains(EventPermission.control);
    final refereeId = settings?.matReferees.elementAtOrNull(number - 1);
    final referee = settings?.referees
        .where((r) => r.id == refereeId)
        .firstOrNull;
    final qr = refereeId == null || settings == null
        ? null
        : ref
              .watch(temporaryAccessesProvider(eventId))
              .value
              ?.where((a) => a.accountId == refereeId && !a.ended)
              .firstOrNull;
    final disabled = mat?.isDisabled ?? false;
    final hasReferee = refereeId != null || mat?.referee != null;
    final (icon, state) = disabled
        ? (Icons.block, l10n.matDisabledSince(time.format(mat!.disabledAt!)))
        : hasReferee
        ? (Icons.check_circle_outline, l10n.matsInUse)
        : (Icons.warning_amber, l10n.liveStateNoReferee);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Card(
      margin: EdgeInsets.zero,
      color: disabled ? theme.colorScheme.surfaceContainerHighest : null,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.l),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            MergeSemantics(
              child: Row(
                children: [
                  Text(
                    l10n.matTitle(number),
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  Icon(
                    icon,
                    size: 18,
                    color: hasReferee || disabled
                        ? theme.colorScheme.onSurfaceVariant
                        : BracketyColors.of(context).warning,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Flexible(
                    child: Text(
                      state,
                      style: theme.textTheme.labelLarge,
                      textAlign: TextAlign.end,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.m),
            Text(l10n.liveReferee, style: muted),
            Row(
              children: [
                Expanded(
                  child: _RefereeName(
                    member: referee,
                    fallback: disabled ? mat?.disabledReferee : mat?.referee,
                  ),
                ),
                if (settings != null && !disabled) ...[
                  // Only who came in by QR has a code to show again.
                  if (qr != null)
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, AppSizes.touchTarget),
                      ),
                      icon: const Icon(Icons.qr_code_2),
                      label: Text(l10n.matQrShort),
                      onPressed: () => renewQrAccess(context, ref, eventId, qr),
                    ),
                  const SizedBox(width: AppSpacing.s),
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, AppSizes.touchTarget),
                    ),
                    onPressed: () => _chooseReferee(context, ref, refereeId),
                    child: Text(
                      refereeId == null ? l10n.liveAssign : l10n.matsChange,
                    ),
                  ),
                ],
              ],
            ),
            if (mat != null && mat.total > 0) ...[
              const SizedBox(height: AppSpacing.m),
              Text(l10n.liveProgress, style: muted),
              Text(
                l10n.matsGroupsProgress(
                  mat.groups,
                  l10n.liveOf(mat.played, mat.total),
                ),
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            if (controls && mat != null && (disabled || hasReferee)) ...[
              const SizedBox(height: AppSpacing.m),
              const Divider(height: 1),
              const SizedBox(height: AppSpacing.s),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: disabled
                    ? FilledButton.tonalIcon(
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(0, AppSizes.touchTarget),
                        ),
                        icon: const Icon(Icons.play_arrow),
                        label: Text(l10n.controlEnableMat),
                        onPressed: () =>
                            enableMat(context, ref, eventId: eventId, mat: mat),
                      )
                    : TextButton.icon(
                        style: TextButton.styleFrom(
                          minimumSize: const Size(0, AppSizes.touchTarget),
                          foregroundColor: theme.colorScheme.error,
                        ),
                        icon: const Icon(Icons.block),
                        label: Text(l10n.controlDisableMat),
                        onPressed: () async {
                          final board = await ref.read(
                            matBoardProvider(mat.id).future,
                          );
                          if (!context.mounted) return;
                          await disableMat(
                            context,
                            ref,
                            eventId: eventId,
                            matId: mat.id,
                            board: board,
                          );
                        },
                      ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _chooseReferee(
    BuildContext context,
    WidgetRef ref,
    String? current,
  ) async {
    final settings = this.settings!;
    final choice = await chooseMatReferee(
      context,
      mat: number,
      adding: false,
      referees: settings.referees,
      matReferees: settings.matReferees,
    );
    if (choice == null || !context.mounted) return;
    switch (choice) {
      case RefereeByQr(:final name):
        await createQrAccess(
          context,
          ref,
          eventId,
          StaffRole.referee,
          number,
          name: name,
        );
      case RefereePicked(:final id) when id != current:
        // A referee leads one mat: taking this one leaves their other one free.
        await saveMatReferees(context, ref, eventId, settings, [
          for (final (i, r) in settings.matReferees.indexed)
            i == number - 1
                ? id
                : r == id
                ? null
                : r,
        ]);
      case RefereePicked():
    }
  }
}

/// The person's name, with the sign-in under it; just the sign-in when the club gave no name.
class _RefereeName extends StatelessWidget {
  const _RefereeName({this.member, this.fallback});

  final StaffMember? member;
  final String? fallback;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final strong = theme.textTheme.bodyLarge?.copyWith(
      fontWeight: FontWeight.w700,
    );
    final m = member;
    if (m == null) {
      return Text(fallback ?? l10n.matNoReferee, style: strong);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(m.personName ?? m.username, style: strong),
        if (m.personName != null)
          Text(
            m.username,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
      ],
    );
  }
}

class _AddRemove extends ConsumerWidget {
  const _AddRemove({required this.eventId, required this.settings});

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
