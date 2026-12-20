import 'package:brackety_core/brackety_core.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/staff_member.dart';
import '../../events/state/club_providers.dart';
import '../../events/state/events_providers.dart';
import '../../staff/data/staff_repository.dart';
import '../../staff/data/temporary_access.dart';
import '../../staff/state/staff_people.dart';
import '../../staff/ui/permission_picker.dart';
import '../../staff/ui/person_sheet.dart';
import '../../staff/ui/qr_access.dart';
import '../../staff/ui/staff_section.dart';
import 'choice_tile.dart';
import 'staff_list_page.dart';
import 'staff_name_field.dart';

/// One person of Personal: who they are, how they come in, what they do and what they may do.
class StaffPersonPage extends ConsumerStatefulWidget {
  const StaffPersonPage({
    super.key,
    required this.eventId,
    required this.member,
  });

  final String eventId;
  final StaffMember member;

  @override
  ConsumerState<StaffPersonPage> createState() => _StaffPersonPageState();
}

class _StaffPersonPageState extends ConsumerState<StaffPersonPage> {
  late final _permissions = {...widget.member.permissions};
  late var _thisPhaseOnly = widget.member.thisPhaseOnly;
  var _busy = false;

  /// Their roles the club may take away; the club's own is not one of them.
  late final _roles = [
    for (final r in widget.member.roles)
      if (r != 'CLUB') StaffRole.fromWire(r),
  ];

  Future<void> _run(Future<void> Function() action, String done) async {
    final l10n = AppLocalizations.of(context);
    final toasts = Toasts.of(context);
    setState(() => _busy = true);
    try {
      await action();
      toasts.show(done, kind: ToastKind.success);
      ref.invalidate(eventSettingsProvider(widget.eventId));
      if (mounted) openStaff(context, widget.eventId);
    } on DioException catch (e) {
      toasts.show(staffErrorMessage(l10n, e), kind: ToastKind.error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _save(bool league) => _run(
    () => ref
        .read(staffRepositoryProvider)
        .setPermissions(
          widget.eventId,
          widget.member.id,
          _permissions,
          thisPhaseOnly: league ? _thisPhaseOnly : null,
        ),
    AppLocalizations.of(context).permissionsSaved,
  );

  Future<void> _remove() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await confirmAction(
      context,
      body: l10n.staffPageRemoveConfirm(_name),
      confirmLabel: l10n.staffPageRemove,
      destructive: true,
    );
    if (!confirmed) return;
    await _run(() async {
      for (final role in _roles) {
        await ref
            .read(staffRepositoryProvider)
            .remove(widget.eventId, widget.member.id, role);
      }
    }, l10n.staffRemoved);
  }

  String get _name => widget.member.personName ?? widget.member.username;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final league = !ref.watch(isCompetitionProvider(widget.eventId));
    final accesses =
        ref.watch(temporaryAccessesProvider(widget.eventId)).value ?? [];
    final access = accessOf(widget.member, accesses);
    final preset = PermissionPreset.of(_permissions);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.l,
      children: [
        _Header(
          eventId: widget.eventId,
          member: widget.member,
          name: _name,
          byQr: access != null,
        ),
        if (access != null)
          _QrAccessCard(eventId: widget.eventId, access: access),
        StaffCard(
          title: l10n.staffPageWhatTheyDo,
          hint: l10n.staffPageWhatTheyDoHint,
          children: [
            KindChoices(
              selected: preset,
              onChanged: (p) => setState(
                () => _permissions
                  ..clear()
                  ..addAll(p.permissions),
              ),
            ),
          ],
        ),
        _canCard(l10n, preset, league),
        _buttons(l10n, league),
      ],
    );
  }

  Widget _canCard(
    AppLocalizations l10n,
    PermissionPreset? preset,
    bool league,
  ) => StaffCard(
    title: l10n.staffPageCan,
    hint: switch (preset) {
      null => l10n.staffPageCanNone,
      PermissionPreset.custom => l10n.staffPageCanCustom,
      final p => l10n.staffPageCanHint(presetName(l10n, p)),
    },
    children: [
      if (league)
        PhaseScopeField(
          value: _thisPhaseOnly,
          onChanged: (v) => setState(() => _thisPhaseOnly = v),
        ),
      PermissionChecklist(
        flat: true,
        chosen: _permissions,
        onChanged: () => setState(() {}),
      ),
      Text(l10n.permissionsHint, style: Theme.of(context).textTheme.bodySmall),
    ],
  );

  Widget _buttons(AppLocalizations l10n, bool league) => Wrap(
    spacing: AppSpacing.m,
    runSpacing: AppSpacing.m,
    children: [
      FilledButton(
        onPressed: _busy || _permissions.isEmpty ? null : () => _save(league),
        child: Text(CoreLocalizations.of(context).save),
      ),
      if (_roles.isNotEmpty)
        OutlinedButton.icon(
          icon: const Icon(Icons.person_remove_outlined),
          label: Text(l10n.staffPageRemove),
          onPressed: _busy ? null : _remove,
        ),
    ],
  );
}

/// Their initial, name and how they come in; under it, the name the club gives them.
class _Header extends StatelessWidget {
  const _Header({
    required this.eventId,
    required this.member,
    required this.name,
    required this.byQr,
  });

  final String eventId;
  final StaffMember member;
  final String name;
  final bool byQr;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return StaffCard(
      children: [
        Row(
          spacing: AppSpacing.m,
          children: [
            StaffAvatar(name: name, size: 56),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: Theme.of(context).textTheme.titleLarge),
                  Text(
                    byQr
                        ? l10n.staffPageEntersQr(member.username)
                        : l10n.staffPageEntersAccount(member.username),
                  ),
                ],
              ),
            ),
          ],
        ),
        StaffNameField(eventId: eventId, member: member),
      ],
    );
  }
}

/// The kinds of helper as radio cards, without «Personalizado»: ticking boxes by hand is that.
class KindChoices extends StatelessWidget {
  const KindChoices({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final PermissionPreset? selected;
  final ValueChanged<PermissionPreset> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return RadioGroup<PermissionPreset>(
      groupValue: selected,
      onChanged: (p) {
        if (p != null) onChanged(p);
      },
      child: StaffPairs(
        children: [
          for (final p in PermissionPreset.values)
            if (p != PermissionPreset.custom)
              ChoiceTile(
                value: p,
                title: presetName(l10n, p),
                hint: presetHint(l10n, p),
                selected: p == selected,
              ),
        ],
      ),
    );
  }
}

/// How a person by QR came in, a new code if they lost it, and ending it.
class _QrAccessCard extends ConsumerWidget {
  const _QrAccessCard({required this.eventId, required this.access});

  final String eventId;
  final TemporaryAccess access;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return StaffCard(
      title: l10n.qrAccessTitle,
      children: [
        Text(switch (access) {
          TemporaryAccess(ended: true) => l10n.staffPageQrEnded,
          TemporaryAccess(:final signedInAt?) => l10n.staffPageSignedInAt(
            DateFormat.Hm().format(signedInAt.toLocal()),
          ),
          _ => l10n.staffPageNotYet,
        }),
        StaffPairs(
          children: [
            _Action(
              title: l10n.staffPageRenewTitle,
              hint: l10n.staffPageRenewHint,
              label: l10n.staffPageRenew,
              onPressed: () => _renew(context, ref),
            ),
            if (!access.ended)
              _Action(
                title: l10n.qrAccessEnd,
                hint: l10n.staffPageEndHint,
                label: l10n.qrAccessEnd,
                onPressed: () => _end(context, ref),
              ),
          ],
        ),
      ],
    );
  }

  Future<void> _renew(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final toasts = Toasts.of(context);
    try {
      final renewed = await ref
          .read(temporaryAccessRepositoryProvider)
          .renew(eventId, access.id);
      ref.read(freshAccessesProvider.notifier).add(renewed);
      refreshQrAccesses(ref, eventId);
      if (context.mounted) openStaff(context, eventId, 'qr-${renewed.id}');
    } on DioException catch (e) {
      toasts.show(qrAccessError(l10n, e), kind: ToastKind.error);
    }
  }

  Future<void> _end(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final toasts = Toasts.of(context);
    final confirmed = await confirmAction(
      context,
      body: l10n.qrAccessEndConfirm(access.name),
      confirmLabel: l10n.qrAccessEnd,
      destructive: true,
    );
    if (!confirmed) return;
    try {
      await ref.read(temporaryAccessRepositoryProvider).end(eventId, access.id);
      refreshQrAccesses(ref, eventId);
    } on DioException catch (e) {
      toasts.show(qrAccessError(l10n, e), kind: ToastKind.error);
    }
  }
}

class _Action extends StatelessWidget {
  const _Action({
    required this.title,
    required this.hint,
    required this.label,
    required this.onPressed,
  });

  final String title;
  final String hint;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: theme.colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(AppRadius.l),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.s,
          children: [
            Text(title, style: theme.textTheme.titleSmall),
            Text(hint, style: theme.textTheme.bodySmall),
            OutlinedButton(onPressed: onPressed, child: Text(label)),
          ],
        ),
      ),
    );
  }
}
