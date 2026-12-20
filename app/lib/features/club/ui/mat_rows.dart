import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/status_tag.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../control/control_ui.dart';
import '../../events/data/event_settings.dart';
import '../../events/data/mat_overview.dart';
import '../../events/data/my_event.dart';
import '../../events/data/staff_member.dart';
import '../../events/state/events_providers.dart';
import '../../staff/ui/qr_access.dart';
import 'mat_card.dart';
import 'mat_manager_dialog.dart';

/// «Tapices» in Ajustes: one card with a row a mat — what it has, who leads it and whether it is
/// in use.
class MatRows extends ConsumerWidget {
  const MatRows({
    super.key,
    required this.eventId,
    required this.settings,
    required this.mats,
  });

  final String eventId;
  final EventSettings settings;
  final List<MatOverview> mats;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Card(
    margin: EdgeInsets.zero,
    clipBehavior: Clip.antiAlias,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < settings.managersByMat.length; i++) ...[
          if (i > 0) const Divider(height: 1),
          _MatRow(
            eventId: eventId,
            settings: settings,
            number: i + 1,
            mat: mats.where((m) => m.number == i + 1).firstOrNull,
          ),
        ],
      ],
    ),
  );
}

/// What the dropdown says beside a mat manager: nobody, or a new one by QR.
const _nobody = '';
const _byQr = 'qr';

class _MatRow extends ConsumerWidget {
  const _MatRow({
    required this.eventId,
    required this.settings,
    required this.number,
    required this.mat,
  });

  final String eventId;
  final EventSettings settings;
  final int number;
  final MatOverview? mat;

  String _summary(AppLocalizations l10n) {
    final mat = this.mat;
    if (mat == null || mat.groups == 0) return l10n.matsRowEmpty;
    if (mat.isDisabled) return l10n.matsRowDisabled;
    return [
      {for (final s in mat.timeline) ?s.category}.join(', '),
      l10n.matsRowGroups(mat.groups),
      if (mat.matchInProgress) l10n.matsRowLive,
    ].where((p) => p.isNotEmpty).join(' · ');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final disabled = mat?.isDisabled ?? false;
    final matManagerId = settings.managersByMat.elementAtOrNull(number - 1);
    return Container(
      color: disabled ? theme.colorScheme.surfaceContainerHighest : null,
      padding: const EdgeInsets.all(AppSpacing.l),
      child: Wrap(
        spacing: AppSpacing.m,
        runSpacing: AppSpacing.m,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          _title(context, l10n, disabled),
          SizedBox(
            width: 220,
            child: disabled
                ? Text(
                    mat?.disabledMatManager ?? l10n.matNoMatManager,
                    style: theme.textTheme.bodyLarge,
                  )
                : _picker(context, ref, matManagerId),
          ),
          if (matManagerQr(ref, eventId, matManagerId) case final qr?)
            OutlinedButton.icon(
              icon: const Icon(Icons.qr_code_2),
              label: Text(l10n.matQrShort),
              onPressed: () => renewQrAccess(context, ref, eventId, qr),
            ),
          _inUse(context, ref, matManagerId),
        ],
      ),
    );
  }

  Widget _title(BuildContext context, AppLocalizations l10n, bool disabled) {
    final theme = Theme.of(context);
    return MergeSemantics(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.m,
        children: [
          ExcludeSemantics(
            child: Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: theme.colorScheme.inverseSurface,
                borderRadius: BorderRadius.circular(AppRadius.xl),
              ),
              child: Text(
                '$number',
                textScaler: TextScaler.noScaling,
                style: theme.textTheme.titleLarge?.copyWith(
                  color: theme.colorScheme.onInverseSurface,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 200),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.matTitle(number),
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (disabled)
                  StatusTag(
                    icon: Icons.block,
                    label: l10n.matsRowOff,
                    fill: BracketyColors.of(context).warningContainer,
                    ink: BracketyColors.of(context).onWarningContainer,
                  ),
                Text(_summary(l10n), style: theme.textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _picker(BuildContext context, WidgetRef ref, String? current) {
    final l10n = AppLocalizations.of(context);
    String name(StaffMember m) => m.personName ?? m.username;
    return DropdownButtonFormField<String>(
      key: ValueKey(current),
      initialValue: settings.matManagers.any((m) => m.id == current)
          ? current
          : _nobody,
      isExpanded: true,
      // The account under the name, when the club gave one.
      decoration: InputDecoration(
        labelText: l10n.liveMatManager,
        helperText: settings.matManagers
            .where((m) => m.id == current && m.personName != null)
            .firstOrNull
            ?.username,
      ),
      items: [
        DropdownMenuItem(value: _nobody, child: Text(l10n.matNoMatManager)),
        for (final m in settings.matManagers)
          DropdownMenuItem(value: m.id, child: Text(name(m))),
        DropdownMenuItem(value: _byQr, child: Text(l10n.matsRowByQr)),
      ],
      onChanged: (v) => _choose(context, ref, v!),
    );
  }

  Future<void> _choose(BuildContext context, WidgetRef ref, String v) async {
    final MatManagerChoice? choice = v == _byQr
        ? await chooseMatManager(
            context,
            mat: number,
            adding: false,
            matManagers: settings.matManagers,
            managersByMat: settings.managersByMat,
          )
        : MatManagerPicked(v == _nobody ? null : v);
    if (choice == null || !context.mounted) return;
    await applyMatManager(context, ref, eventId, settings, number, choice);
  }

  Widget _inUse(BuildContext context, WidgetRef ref, String? matManagerId) {
    final mat = this.mat;
    final disabled = mat?.isDisabled ?? false;
    final controls = ref
        .watch(myPermissionsProvider(eventId))
        .contains(EventPermission.control);
    final canChange =
        controls && mat != null && (disabled || matManagerId != null);
    return MergeSemantics(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.s,
        children: [
          Text(AppLocalizations.of(context).matsInUse),
          Switch(
            value: !disabled,
            onChanged: canChange
                ? (on) => on
                      ? enableMat(context, ref, eventId: eventId, mat: mat)
                      : disableOverviewMat(context, ref, eventId, mat)
                : null,
          ),
        ],
      ),
    );
  }
}
