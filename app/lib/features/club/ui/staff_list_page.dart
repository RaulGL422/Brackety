import 'package:brackety_core/brackety_core.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/event_settings.dart';
import '../../events/data/my_event.dart';
import '../../events/data/staff_member.dart';
import '../../events/state/events_providers.dart';
import '../../staff/data/staff_repository.dart';
import '../../staff/data/temporary_access.dart';
import '../../staff/state/staff_people.dart';
import '../../staff/ui/permission_picker.dart';
import '../../staff/ui/staff_section.dart';

/// Personal or one of its pages: a person's account id, `new`, or `qr-<access id>`.
void openStaff(BuildContext context, String eventId, [String? item]) =>
    context.replace(
      '/events/$eventId/club/settings/staff${item == null ? '' : '/$item'}',
    );

/// «Personal»: who runs a mat, the other helpers and who has not come in yet; each opens their page.
class StaffList extends ConsumerWidget {
  const StaffList({super.key, required this.eventId, required this.settings});

  final String eventId;
  final EventSettings settings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final accesses = ref.watch(temporaryAccessesProvider(eventId)).value ?? [];
    final invitations = ref.watch(invitationsProvider(eventId)).value ?? [];
    final people = staffPeople(settings.staff, accesses);
    Widget row(StaffMember m, String does) => _MemberRow(
      member: m,
      does: does,
      onTap: () => openStaff(context, eventId, m.id),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.l,
      children: [
        ..._warnings(l10n),
        if (settings.staff.isEmpty && invitations.isEmpty)
          Text(l10n.staffPageEmpty),
        if (people.matManagers.isNotEmpty)
          _Group(
            title: l10n.staffPageMatManagers,
            hint: l10n.staffPageMatManagersHint,
            rows: [
              for (final m in people.matManagers)
                row(m, _matOf(l10n, m) ?? _does(l10n, m)),
            ],
          ),
        if (people.helpers.isNotEmpty)
          _Group(
            title: l10n.staffPageHelpers,
            hint: l10n.staffPageHelpersHint,
            rows: [for (final m in people.helpers) row(m, _does(l10n, m))],
          ),
        if (people.waiting.isNotEmpty || invitations.isNotEmpty)
          _Group(
            title: l10n.staffPagePending,
            hint: l10n.staffPagePendingHint,
            rows: [
              for (final i in invitations)
                _InvitationRow(eventId: eventId, invitation: i),
              for (final m in people.waiting) row(m, l10n.staffPageQrNotYet),
            ],
          ),
        ..._footer(context, ref, l10n),
      ],
    );
  }

  List<Widget> _warnings(AppLocalizations l10n) {
    final withoutMatManager = [
      for (final (i, matManager) in settings.managersByMat.indexed)
        if (matManager == null) i + 1,
    ];
    final hasGrouper = settings.staff.any(
      (m) => m.permissions.contains(EventPermission.groups),
    );
    return [
      if (withoutMatManager.isNotEmpty)
        StaffWarning(
          l10n.qrAccessMatsWithoutMatManager(withoutMatManager.join(', ')),
        ),
      if (!hasGrouper) StaffWarning(l10n.qrAccessNoGrouper),
    ];
  }

  List<Widget> _footer(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
  ) => [
    Align(
      alignment: AlignmentDirectional.centerStart,
      child: FilledButton.icon(
        icon: const Icon(Icons.add),
        label: Text(l10n.staffPageAdd),
        onPressed: () => openStaff(context, eventId, 'new'),
      ),
    ),
    // When a QR stops working, as before.
    Text(
      ref.watch(isCompetitionProvider(eventId))
          ? l10n.qrAccessSectionHintCompetition
          : l10n.qrAccessSectionHint,
      style: Theme.of(context).textTheme.bodySmall,
    ),
  ];

  String? _matOf(AppLocalizations l10n, StaffMember m) {
    final mat = settings.managersByMat.indexOf(m.id);
    return mat < 0 ? null : l10n.staffPageMat(mat + 1);
  }

  static String _does(AppLocalizations l10n, StaffMember m) =>
      switch (PermissionPreset.of(m.permissions)) {
        final preset? => presetHint(l10n, preset),
        null => l10n.staffPageNothingYet,
      };
}

class _Group extends StatelessWidget {
  const _Group({required this.title, required this.hint, required this.rows});

  final String title;
  final String hint;
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.only(
              start: AppSpacing.l,
              top: AppSpacing.l,
              end: AppSpacing.l,
              bottom: AppSpacing.s,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(title, style: text.titleMedium),
                ),
                Text(hint, style: text.bodySmall),
              ],
            ),
          ),
          ...rows,
        ],
      ),
    );
  }
}

class _MemberRow extends StatelessWidget {
  const _MemberRow({
    required this.member,
    required this.does,
    required this.onTap,
  });

  final StaffMember member;
  final String does;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final name = member.personName ?? member.username;
    final preset = PermissionPreset.of(member.permissions);
    return _PersonRow(
      name: name,
      tag: preset == null ? null : presetName(l10n, preset),
      does: does,
      onTap: onTap,
      trailing: const Icon(Icons.chevron_right),
    );
  }
}

class _InvitationRow extends ConsumerWidget {
  const _InvitationRow({required this.eventId, required this.invitation});

  final String eventId;
  final Invitation invitation;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return _PersonRow(
      name: invitation.email,
      tag: switch (invitation.role) {
        StaffRole.grouper => l10n.qrAccessHelper,
        StaffRole.matManager => l10n.qrAccessMatManager,
      },
      does: l10n.staffPageByEmail(
        invitation.expired ? l10n.invitationExpired : l10n.invitationPending,
      ),
      trailing: IconButton(
        tooltip: l10n.invitationCancel,
        icon: const Icon(Icons.close),
        onPressed: () => _cancel(context, ref),
      ),
    );
  }

  Future<void> _cancel(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final toasts = Toasts.of(context);
    try {
      await ref.read(staffRepositoryProvider).cancel(eventId, invitation.id);
      toasts.show(l10n.invitationCancelled, kind: ToastKind.success);
    } on DioException catch (e) {
      toasts.show(staffErrorMessage(l10n, e), kind: ToastKind.error);
    }
    ref.invalidate(invitationsProvider(eventId));
  }
}

/// One person of the lists: their initial, name, kind and what they do.
class _PersonRow extends StatelessWidget {
  const _PersonRow({
    required this.name,
    required this.tag,
    required this.does,
    required this.trailing,
    this.onTap,
  });

  final String name;
  final String? tag;
  final String does;
  final Widget trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      leading: StaffAvatar(name: name),
      title: Wrap(
        spacing: AppSpacing.s,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(name, style: const TextStyle(fontWeight: FontWeight.w700)),
          if (tag case final tag?)
            DecoratedBox(
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(AppRadius.l),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.s,
                  vertical: 2,
                ),
                child: Text(tag, style: theme.textTheme.labelMedium),
              ),
            ),
        ],
      ),
      subtitle: Text(does),
      trailing: trailing,
      onTap: onTap,
    );
  }
}

/// A person's initial in a circle, as in the lists and on their page.
class StaffAvatar extends StatelessWidget {
  const StaffAvatar({super.key, required this.name, this.size = 44});

  final String name;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = BracketyColors.of(context);
    return ExcludeSemantics(
      child: CircleAvatar(
        radius: size / 2,
        backgroundColor: colors.actionContainer,
        foregroundColor: colors.onActionContainer,
        child: Text(
          name.isEmpty ? '?' : name.characters.first.toUpperCase(),
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: size * .4),
        ),
      ),
    );
  }
}

/// What the event still lacks: a mat without mat manager, nobody for the groups.
class StaffWarning extends StatelessWidget {
  const StaffWarning(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Row(
      spacing: AppSpacing.s,
      children: [
        Icon(Icons.warning_amber_rounded, color: colors.error, size: 20),
        Expanded(child: Text(message)),
      ],
    );
  }
}

/// A titled card of a staff page.
class StaffCard extends StatelessWidget {
  const StaffCard({
    super.key,
    this.title,
    this.hint,
    required this.children,
    this.centred = false,
  });

  final String? title;
  final String? hint;
  final List<Widget> children;
  final bool centred;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.l),
        child: Column(
          crossAxisAlignment: centred
              ? CrossAxisAlignment.center
              : CrossAxisAlignment.stretch,
          spacing: AppSpacing.m,
          children: [
            if (title case final title?)
              Semantics(
                header: true,
                child: Text(
                  title,
                  style: text.titleMedium,
                  textAlign: centred ? TextAlign.center : null,
                ),
              ),
            if (hint case final hint?) Text(hint, style: text.bodyMedium),
            ...children,
          ],
        ),
      ),
    );
  }
}

/// Side by side on a wide page, one under the other on a phone.
class StaffPairs extends StatelessWidget {
  const StaffPairs({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final width = box.maxWidth >= 560
          ? (box.maxWidth - AppSpacing.m) / 2
          : box.maxWidth;
      return Wrap(
        spacing: AppSpacing.m,
        runSpacing: AppSpacing.m,
        children: [for (final c in children) SizedBox(width: width, child: c)],
      );
    },
  );
}
