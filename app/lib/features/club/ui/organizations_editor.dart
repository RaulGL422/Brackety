import 'package:brackety_core/brackety_core.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/error_codes.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/club_repository.dart';
import '../../events/data/participant.dart';
import '../../events/state/club_providers.dart';
import 'club_form.dart';
import 'club_page.dart';

/// «Clubes» (docs/producto/ajustes-rediseno.md, sesión 4): the clubs taking part with how many each
/// entered, each opening its page ([item] its id); `new` adds one, `edit-<id>` edits one. Every
/// change is saved at once, as the rest of the settings.
class OrganizationsEditor extends ConsumerStatefulWidget {
  const OrganizationsEditor({
    super.key,
    required this.eventId,
    required this.organizations,
    this.item,
  });

  final String eventId;
  final List<Organization> organizations;
  final String? item;

  @override
  ConsumerState<OrganizationsEditor> createState() =>
      _OrganizationsEditorState();
}

class _OrganizationsEditorState extends ConsumerState<OrganizationsEditor> {
  late var _organizations = widget.organizations;
  var _saving = false;

  @override
  void didUpdateWidget(OrganizationsEditor old) {
    super.didUpdateWidget(old);
    if (old.organizations != widget.organizations) {
      _organizations = widget.organizations;
    }
  }

  void _go([String? item]) => context.replace(
    '/events/${widget.eventId}/club/settings/organizations'
    '${item == null ? '' : '/$item'}',
  );

  /// True once saved.
  Future<bool> _save(List<Organization> next) async {
    final l10n = AppLocalizations.of(context);
    final toasts = Toasts.of(context);
    final savedText = CoreLocalizations.of(context).saved;
    setState(() => _saving = true);
    try {
      final saved = await ref
          .read(clubRepositoryProvider)
          .saveOrganizations(widget.eventId, next);
      if (mounted) setState(() => _organizations = saved);
      ref
        ..invalidate(eventSettingsProvider(widget.eventId))
        ..invalidate(participantsProvider(widget.eventId));
      toasts.show(savedText, duration: const Duration(seconds: 1));
      return true;
    } on DioException catch (e) {
      toasts.show(
        errorMessage(l10n, e, switch (e.response?.statusCode) {
          409 => l10n.organizationsConflict,
          _ => l10n.saveError,
        }),
        kind: ToastKind.error,
      );
      return false;
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    if (item == 'new' || (item?.startsWith('edit-') ?? false)) {
      final id = item == 'new' ? null : item!.substring(5);
      final i = _organizations.indexWhere((o) => o.id == id);
      return ClubForm(
        initial: i < 0 ? null : _organizations[i],
        saving: _saving,
        onCancel: () => _go(id),
        onSave: (edited) async {
          final next = i < 0
              ? [..._organizations, edited]
              : ([..._organizations]..[i] = edited);
          if (await _save(next) && mounted) _go(id);
        },
        onRemove: i < 0
            ? null
            : () async {
                if (await _save([..._organizations]..removeAt(i)) && mounted) {
                  _go();
                }
              },
      );
    }
    if (item != null) {
      final club = _organizations.where((o) => o.id == item).firstOrNull;
      if (club == null) return Text(AppLocalizations.of(context).clubsGone);
      return ClubPage(
        eventId: widget.eventId,
        club: club,
        onEdit: () => _go('edit-$item'),
      );
    }
    return _list(context);
  }

  Widget _list(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final participants =
        ref.watch(participantsProvider(widget.eventId)).value ?? const [];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.l,
      children: [
        if (_organizations.isEmpty)
          Text(l10n.organizationsEmpty)
        else
          Card.outlined(
            margin: EdgeInsets.zero,
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (final (i, o) in _organizations.indexed) ...[
                  if (i > 0) const Divider(height: 1),
                  ListTile(
                    minTileHeight: 64,
                    title: Text(o.name),
                    subtitle: Text(
                      l10n.clubsEntered(
                        participants
                            .where((p) => p.organizationId == o.id)
                            .length,
                      ),
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _go(o.id),
                  ),
                ],
              ],
            ),
          ),
        Wrap(
          spacing: AppSpacing.s,
          runSpacing: AppSpacing.s,
          children: [
            FilledButton.icon(
              icon: const Icon(Icons.add),
              label: Text(l10n.organizationAdd),
              onPressed: _saving ? null : () => _go('new'),
            ),
            if (_organizations.isNotEmpty)
              ClubDownloadButton(eventId: widget.eventId, secondary: true),
          ],
        ),
      ],
    );
  }
}

/// "No club" (null) or one of the event's clubs; nothing when the event has none.
class OrganizationChoice extends ConsumerWidget {
  const OrganizationChoice({
    super.key,
    required this.eventId,
    required this.value,
    required this.onChanged,
  });

  final String eventId;
  final String? value;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final organizations =
        ref.watch(eventSettingsProvider(eventId)).value?.organizations ?? [];
    if (organizations.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.s),
      child: DropdownButtonFormField<String?>(
        menuMaxHeight: 320,
        initialValue: organizations.any((o) => o.id == value) ? value : null,
        // Club names can be long: they shrink with an ellipsis instead of overflowing.
        isExpanded: true,
        decoration: InputDecoration(labelText: l10n.organizationLabel),
        items: [
          DropdownMenuItem(child: Text(l10n.organizationNone)),
          for (final o in organizations)
            DropdownMenuItem(
              value: o.id,
              child: Text(o.name, overflow: TextOverflow.ellipsis),
            ),
        ],
        onChanged: onChanged,
      ),
    );
  }
}
