import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../control/control_ui.dart';
import '../../events/data/event_settings.dart';
import '../../events/data/mat_overview.dart';
import '../../events/data/my_event.dart';
import '../../events/data/staff_member.dart';
import '../../events/state/events_providers.dart';
import '../../offline/state/board_providers.dart';
import '../../staff/data/staff_repository.dart';
import '../../staff/data/temporary_access.dart';
import '../../staff/ui/qr_access.dart';
import 'mat_add_remove.dart';
import 'mat_manager_dialog.dart';

/// A mat in «Tapices»: how it is, who leads it, how far it is and putting it out of use.
class MatCard extends ConsumerWidget {
  const MatCard({
    super.key,
    required this.eventId,
    required this.number,
    required this.overview,
    required this.settings,
  });

  final String eventId;
  final int number;
  final MatOverview? overview;

  /// Only for the club, who chooses the mat managers.
  final EventSettings? settings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final mat = overview;
    final matManagerId = settings?.managersByMat.elementAtOrNull(number - 1);
    final matManager = settings?.matManagers
        .where((r) => r.id == matManagerId)
        .firstOrNull;
    final disabled = mat?.isDisabled ?? false;
    final hasMatManager = matManagerId != null || mat?.matManager != null;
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
            _MatHeading(number: number, mat: mat, hasMatManager: hasMatManager),
            const SizedBox(height: AppSpacing.m),
            Text(l10n.liveMatManager, style: muted),
            Row(
              spacing: AppSpacing.s,
              children: [
                Expanded(
                  child: _MatManagerName(
                    member: matManager,
                    fallback: disabled
                        ? mat?.disabledMatManager
                        : mat?.matManager,
                  ),
                ),
                if (settings != null && !disabled)
                  ..._matManagerActions(context, ref, matManagerId),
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
            if (mat != null && (disabled || hasMatManager) && _controls(ref))
              MatAvailability(eventId: eventId, mat: mat),
          ],
        ),
      ),
    );
  }

  bool _controls(WidgetRef ref) => ref
      .watch(myPermissionsProvider(eventId))
      .contains(EventPermission.control);

  /// Show the QR again (only who came in by one has it) and choose who leads it.
  List<Widget> _matManagerActions(
    BuildContext context,
    WidgetRef ref,
    String? matManagerId,
  ) {
    final l10n = AppLocalizations.of(context);
    const size = Size(0, AppSizes.touchTarget);
    return [
      if (matManagerQr(ref, eventId, matManagerId) case final qr?)
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(minimumSize: size),
          icon: const Icon(Icons.qr_code_2),
          label: Text(l10n.matQrShort),
          onPressed: () => renewQrAccess(context, ref, eventId, qr),
        ),
      OutlinedButton(
        style: OutlinedButton.styleFrom(minimumSize: size),
        onPressed: () => _chooseMatManager(context, ref, matManagerId),
        child: Text(matManagerId == null ? l10n.liveAssign : l10n.matsChange),
      ),
    ];
  }

  Future<void> _chooseMatManager(
    BuildContext context,
    WidgetRef ref,
    String? current,
  ) async {
    final choice = await chooseMatManager(
      context,
      mat: number,
      adding: false,
      matManagers: settings!.matManagers,
      managersByMat: settings!.managersByMat,
    );
    if (choice == null || !context.mounted) return;
    await applyMatManager(context, ref, eventId, settings!, number, choice);
  }
}

/// The QR access of who leads a mat, if they came in by one and it still works.
TemporaryAccess? matManagerQr(
  WidgetRef ref,
  String eventId,
  String? matManagerId,
) => matManagerId == null
    ? null
    : ref
          .watch(temporaryAccessesProvider(eventId))
          .value
          ?.where((a) => a.accountId == matManagerId && !a.ended)
          .firstOrNull;

/// Gives mat [number] the mat manager chosen: one of the staff, a new one by QR or none.
Future<void> applyMatManager(
  BuildContext context,
  WidgetRef ref,
  String eventId,
  EventSettings settings,
  int number,
  MatManagerChoice choice,
) async {
  final current = settings.managersByMat.elementAtOrNull(number - 1);
  switch (choice) {
    case MatManagerByQr(:final name):
      await createQrAccess(
        context,
        ref,
        eventId,
        StaffRole.matManager,
        number,
        name: name,
      );
    case MatManagerPicked(:final id) when id != current:
      // A mat manager leads one mat: taking this one leaves their other one free.
      await saveManagersByMat(context, ref, eventId, settings, [
        for (final (i, r) in settings.managersByMat.indexed)
          i == number - 1
              ? id
              : r == id
              ? null
              : r,
      ]);
    case MatManagerPicked():
  }
}

/// «Tapiz 2» and how it is: in use, without a mat manager (a warning) or out of use since when.
class _MatHeading extends StatelessWidget {
  const _MatHeading({
    required this.number,
    required this.mat,
    required this.hasMatManager,
  });

  final int number;
  final MatOverview? mat;
  final bool hasMatManager;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final time = DateFormat.Hm(Localizations.localeOf(context).toLanguageTag());
    final disabled = mat?.isDisabled ?? false;
    final warn = !hasMatManager && !disabled;
    final (icon, state) = disabled
        ? (Icons.block, l10n.matDisabledSince(time.format(mat!.disabledAt!)))
        : hasMatManager
        ? (Icons.check_circle_outline, l10n.matsInUse)
        : (Icons.warning_amber, l10n.liveStateNoMatManager);
    return MergeSemantics(
      child: Row(
        spacing: AppSpacing.m,
        children: [
          Text(
            l10n.matTitle(number),
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          // The state on the right; it wraps there when the text is large.
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              spacing: AppSpacing.xs,
              children: [
                Icon(
                  icon,
                  size: 18,
                  color: warn
                      ? BracketyColors.of(context).warning
                      : theme.colorScheme.onSurfaceVariant,
                ),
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
        ],
      ),
    );
  }
}

/// Puts a mat out of use, asking what to do with its matches.
Future<void> disableOverviewMat(
  BuildContext context,
  WidgetRef ref,
  String eventId,
  MatOverview mat,
) async {
  final board = await ref.read(matBoardProvider(mat.id).future);
  if (!context.mounted) return;
  await disableMat(context, ref, eventId: eventId, matId: mat.id, board: board);
}

/// Out of use or back in it, for who controls the mats (here and in Directo); apart, under a line.
class MatAvailability extends ConsumerWidget {
  const MatAvailability({super.key, required this.eventId, required this.mat});

  final String eventId;
  final MatOverview mat;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final size = const Size(0, AppSizes.touchTarget);
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s,
        children: [
          const Divider(height: 1),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: mat.isDisabled
                ? FilledButton.tonalIcon(
                    style: FilledButton.styleFrom(minimumSize: size),
                    icon: const Icon(Icons.play_arrow),
                    label: Text(l10n.controlEnableMat),
                    onPressed: () =>
                        enableMat(context, ref, eventId: eventId, mat: mat),
                  )
                : TextButton.icon(
                    style: TextButton.styleFrom(
                      minimumSize: size,
                      foregroundColor: Theme.of(context).colorScheme.error,
                    ),
                    icon: const Icon(Icons.block),
                    label: Text(l10n.controlDisableMat),
                    onPressed: () =>
                        disableOverviewMat(context, ref, eventId, mat),
                  ),
          ),
        ],
      ),
    );
  }
}

/// The person's name, with the sign-in under it; just the sign-in when the club gave no name.
class _MatManagerName extends StatelessWidget {
  const _MatManagerName({this.member, this.fallback});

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
      return Text(fallback ?? l10n.matNoMatManager, style: strong);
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
