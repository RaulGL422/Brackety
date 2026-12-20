import 'package:brackety_core/brackety_core.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/settings_style.dart';
import '../../../l10n/gen/app_localizations.dart';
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
import 'staff_person_page.dart';

/// «Añadir persona»: by email (their own account) or by QR (no account), and what they do.
class StaffAddPage extends ConsumerStatefulWidget {
  const StaffAddPage({super.key, required this.eventId});

  final String eventId;

  @override
  ConsumerState<StaffAddPage> createState() => _StaffAddPageState();
}

class _StaffAddPageState extends ConsumerState<StaffAddPage> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _name = TextEditingController();
  var _qr = true;
  var _thisPhaseOnly = false;
  // Nothing chosen until the club picks a kind (Raul, 2026-12-14).
  PermissionPreset? _kind;
  var _busy = false;

  @override
  void dispose() {
    _email.dispose();
    _name.dispose();
    super.dispose();
  }

  Future<void> _submit(bool league) async {
    final kind = _kind;
    if (kind == null || !_form.currentState!.validate()) return;
    final l10n = AppLocalizations.of(context);
    final toasts = Toasts.of(context);
    setState(() => _busy = true);
    try {
      if (_qr) {
        final access = await ref
            .read(temporaryAccessRepositoryProvider)
            .create(
              widget.eventId,
              name: _name.text.trim(),
              permissions: kind.permissions,
            );
        ref.read(freshAccessesProvider.notifier).add(access);
        refreshQrAccesses(ref, widget.eventId);
        if (mounted) openStaff(context, widget.eventId, 'qr-${access.id}');
      } else {
        final email = _email.text.trim();
        await ref
            .read(staffRepositoryProvider)
            .invite(
              widget.eventId,
              email,
              permissions: kind.permissions,
              thisPhaseOnly: league && _thisPhaseOnly,
            );
        toasts.show(l10n.invitationSent(email), kind: ToastKind.success);
        ref.invalidate(invitationsProvider(widget.eventId));
        if (mounted) openStaff(context, widget.eventId);
      }
    } on DioException catch (e) {
      toasts.show(
        _qr ? qrAccessError(l10n, e) : staffErrorMessage(l10n, e),
        kind: ToastKind.error,
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final league = !ref.watch(isCompetitionProvider(widget.eventId));
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.l,
        children: [
          _howCard(l10n, league),
          StaffCard(
            title: l10n.staffPageWhatTheyDo,
            hint: l10n.staffPageNewKindHint,
            children: [
              KindChoices(
                selected: _kind,
                onChanged: (p) => setState(() => _kind = p),
              ),
            ],
          ),
          _buttons(l10n, league),
        ],
      ),
    );
  }

  Widget _howCard(AppLocalizations l10n, bool league) => StaffCard(
    title: l10n.staffPageHow,
    children: [
      RadioGroup<bool>(
        groupValue: _qr,
        onChanged: (v) => setState(() => _qr = v ?? _qr),
        child: StaffPairs(
          children: [
            ChoiceTile(
              value: false,
              title: l10n.personByEmail,
              hint: l10n.personEmailHint,
              selected: !_qr,
            ),
            ChoiceTile(
              value: true,
              title: l10n.personByQr,
              hint: l10n.staffPageQrHint,
              selected: _qr,
            ),
          ],
        ),
      ),
      if (_qr)
        LabeledField(
          label: l10n.qrAccessName,
          child: TextFormField(
            controller: _name,
            maxLength: 120,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              counterText: '',
              helperText: l10n.staffPageNameHelp,
            ),
            validator: (v) =>
                v == null || v.trim().isEmpty ? l10n.fieldRequired : null,
          ),
        )
      else ...[
        PersonEmailField(controller: _email),
        if (league)
          PhaseScopeField(
            value: _thisPhaseOnly,
            onChanged: (v) => setState(() => _thisPhaseOnly = v),
          ),
      ],
    ],
  );

  Widget _buttons(AppLocalizations l10n, bool league) => Wrap(
    spacing: AppSpacing.m,
    runSpacing: AppSpacing.m,
    children: [
      FilledButton.icon(
        icon: Icon(_qr ? Icons.qr_code_2 : Icons.send_outlined),
        label: Text(_qr ? l10n.personCreateQr : l10n.personSendInvite),
        onPressed: _busy || _kind == null ? null : () => _submit(league),
      ),
      OutlinedButton(
        onPressed: () => openStaff(context, widget.eventId),
        child: Text(CoreLocalizations.of(context).cancel),
      ),
    ],
  );
}

/// The QR right after creating or renewing it, with the sign-in and password shown only now.
class StaffQrPage extends ConsumerWidget {
  const StaffQrPage({super.key, required this.eventId, required this.access});

  final String eventId;
  final TemporaryAccess access;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final label = l10n.qrAccessCodeLabel(access.name);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.l,
      children: [
        StaffCard(
          title: label,
          centred: true,
          children: [
            LayoutBuilder(
              builder: (context, box) => QrCodeImage(
                link: qrLink(access.link ?? ''),
                label: label,
                size: box.maxWidth >= 400 ? 300 : 240,
              ),
            ),
            Text(l10n.qrAccessScan, textAlign: TextAlign.center),
            QrSignInWatch(eventId: eventId, access: access),
          ],
        ),
        if (access case TemporaryAccess(:final signIn?, :final password?))
          StaffCard(
            title: l10n.staffPageCredentialsTitle,
            children: [
              QrCredentials(signIn: signIn, password: password),
              Text(l10n.staffPageCredentialsEnd),
            ],
          ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: FilledButton(
            onPressed: () {
              ref.read(freshAccessesProvider.notifier).forget(access.id);
              openStaff(context, eventId);
            },
            child: Text(l10n.staffPageDone),
          ),
        ),
      ],
    );
  }
}
