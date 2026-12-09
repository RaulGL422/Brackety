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
import 'mat_referee_dialog.dart';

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

  /// Only for the club, who chooses the referees.
  final EventSettings? settings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final mat = overview;
    final refereeId = settings?.matReferees.elementAtOrNull(number - 1);
    final referee = settings?.referees
        .where((r) => r.id == refereeId)
        .firstOrNull;
    final disabled = mat?.isDisabled ?? false;
    final hasReferee = refereeId != null || mat?.referee != null;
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
            _MatHeading(number: number, mat: mat, hasReferee: hasReferee),
            const SizedBox(height: AppSpacing.m),
            Text(l10n.liveReferee, style: muted),
            Row(
              spacing: AppSpacing.s,
              children: [
                Expanded(
                  child: _RefereeName(
                    member: referee,
                    fallback: disabled ? mat?.disabledReferee : mat?.referee,
                  ),
                ),
                if (settings != null && !disabled)
                  ..._refereeActions(context, ref, refereeId),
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
            if (mat != null && (disabled || hasReferee) && _controls(ref))
              _Availability(eventId: eventId, mat: mat),
          ],
        ),
      ),
    );
  }

  bool _controls(WidgetRef ref) => ref
      .watch(myPermissionsProvider(eventId))
      .contains(EventPermission.control);

  /// Show the QR again (only who came in by one has it) and choose who leads it.
  List<Widget> _refereeActions(
    BuildContext context,
    WidgetRef ref,
    String? refereeId,
  ) {
    final l10n = AppLocalizations.of(context);
    const size = Size(0, AppSizes.touchTarget);
    return [
      if (_qr(ref, refereeId) case final qr?)
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(minimumSize: size),
          icon: const Icon(Icons.qr_code_2),
          label: Text(l10n.matQrShort),
          onPressed: () => renewQrAccess(context, ref, eventId, qr),
        ),
      OutlinedButton(
        style: OutlinedButton.styleFrom(minimumSize: size),
        onPressed: () => _chooseReferee(context, ref, refereeId),
        child: Text(refereeId == null ? l10n.liveAssign : l10n.matsChange),
      ),
    ];
  }

  /// The QR access of who leads it, if they came in by one and it still works.
  TemporaryAccess? _qr(WidgetRef ref, String? refereeId) => refereeId == null
      ? null
      : ref
            .watch(temporaryAccessesProvider(eventId))
            .value
            ?.where((a) => a.accountId == refereeId && !a.ended)
            .firstOrNull;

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

/// «Tapiz 2» and how it is: in use, without a referee (a warning) or out of use since when.
class _MatHeading extends StatelessWidget {
  const _MatHeading({
    required this.number,
    required this.mat,
    required this.hasReferee,
  });

  final int number;
  final MatOverview? mat;
  final bool hasReferee;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final time = DateFormat.Hm(Localizations.localeOf(context).toLanguageTag());
    final disabled = mat?.isDisabled ?? false;
    final warn = !hasReferee && !disabled;
    final (icon, state) = disabled
        ? (Icons.block, l10n.matDisabledSince(time.format(mat!.disabledAt!)))
        : hasReferee
        ? (Icons.check_circle_outline, l10n.matsInUse)
        : (Icons.warning_amber, l10n.liveStateNoReferee);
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

/// Out of use or back in it, for who controls the mats; apart, under a line.
class _Availability extends ConsumerWidget {
  const _Availability({required this.eventId, required this.mat});

  final String eventId;
  final MatOverview mat;

  Future<void> _disable(BuildContext context, WidgetRef ref) async {
    final board = await ref.read(matBoardProvider(mat.id).future);
    if (!context.mounted) return;
    await disableMat(
      context,
      ref,
      eventId: eventId,
      matId: mat.id,
      board: board,
    );
  }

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
                    onPressed: () => _disable(context, ref),
                  ),
          ),
        ],
      ),
    );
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
