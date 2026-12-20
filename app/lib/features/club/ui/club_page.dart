import 'package:brackety_core/brackety_core.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/download/file_download.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/measure_rules.dart';
import '../../events/data/participant.dart';
import '../../events/state/club_providers.dart';
import '../../events/state/events_providers.dart';
import '../../exports/data/export_models.dart';
import '../../exports/data/export_repository.dart';
import 'entry_row.dart';
import 'participant_detail.dart';

/// One club of the event: its figures, its list to download and who it entered, each opening their
/// sheet.
class ClubPage extends ConsumerWidget {
  const ClubPage({
    super.key,
    required this.eventId,
    required this.club,
    required this.onEdit,
  });

  final String eventId;
  final Organization club;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final measures =
        ref.watch(myEventProvider(eventId)).value?.measures ??
        const MeasureRules();
    final groups = ref.watch(groupNumbersProvider(eventId)).value ?? const {};
    final athletes = [
      for (final p
          in ref.watch(participantsProvider(eventId)).value ??
              const <Participant>[])
        if (p.organizationId == club.id) p,
    ];
    final warned = athletes
        .where((p) => entryWarnings(l10n, p, measures).isNotEmpty)
        .length;
    final categories = {for (final p in athletes) ?p.categoryName}.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.l,
      children: [
        Card.outlined(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.l),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.l,
              children: [
                _figures(context, [
                  (athletes.length, l10n.clubsStatEntered),
                  (categories, l10n.clubsStatCategories),
                  (warned, l10n.clubsStatWarned),
                ]),
                Wrap(
                  spacing: AppSpacing.s,
                  runSpacing: AppSpacing.s,
                  children: [
                    if (athletes.isNotEmpty)
                      ClubDownloadButton(eventId: eventId, club: club),
                    OutlinedButton(
                      onPressed: onEdit,
                      child: Text(l10n.organizationEdit),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        _athletes(l10n, text, athletes, groups, measures),
        Text(l10n.clubsAthletesHint, style: text.bodySmall),
      ],
    );
  }

  static Widget _figures(BuildContext context, List<(int, String)> figures) {
    final theme = Theme.of(context);
    return Row(
      spacing: AppSpacing.m,
      children: [
        for (final (value, label) in figures)
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(AppSpacing.s),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(AppRadius.xl),
              ),
              child: Column(
                children: [
                  Text('$value', style: theme.textTheme.headlineMedium),
                  Text(
                    label,
                    style: theme.textTheme.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _athletes(
    AppLocalizations l10n,
    TextTheme text,
    List<Participant> athletes,
    Map<String, int> groups,
    MeasureRules measures,
  ) => Card.outlined(
    margin: EdgeInsets.zero,
    clipBehavior: Clip.antiAlias,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.all(AppSpacing.l),
          child: Semantics(
            header: true,
            child: Text(l10n.clubsAthletes, style: text.titleLarge),
          ),
        ),
        if (athletes.isEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.l,
              0,
              AppSpacing.l,
              AppSpacing.l,
            ),
            child: Text(l10n.clubsNoAthletes),
          ),
        for (final p in athletes) ...[
          const Divider(height: 1),
          _AthleteTile(
            eventId: eventId,
            participant: p,
            group: groups[p.id],
            warnings: entryWarnings(l10n, p, measures),
          ),
        ],
      ],
    ),
  );
}

class _AthleteTile extends StatelessWidget {
  const _AthleteTile({
    required this.eventId,
    required this.participant,
    required this.group,
    required this.warnings,
  });

  final String eventId;
  final Participant participant;
  final int? group;
  final List<String> warnings;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = participant;
    final name = '${p.firstName} ${p.lastName}';
    return ListTile(
      minTileHeight: 64,
      title: Text(name),
      subtitle: Text(
        [
          p.categoryName ?? l10n.noCategory,
          group == null ? l10n.entriesUngrouped : l10n.draftGroup(group!),
        ].join(' · '),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.s,
        children: [
          if (warnings.isNotEmpty) EntryWarningChip(warnings.first),
          const Icon(Icons.chevron_right),
        ],
      ),
      onTap: () => showEntryDetail(context, eventId, p.id, name: name),
    );
  }
}

/// «Descargar listado» of [club] (or of every club, one worksheet each): PDF or spreadsheet, with
/// no personal columns. Files are saved from the web, as every download.
class ClubDownloadButton extends ConsumerWidget {
  const ClubDownloadButton({
    super.key,
    required this.eventId,
    this.club,
    this.secondary = false,
  });

  final String eventId;
  final Organization? club;

  /// Beside a button that matters more.
  final bool secondary;

  static const _columns = [
    'firstName',
    'lastName',
    'category',
    'group',
    'mat',
    'paid',
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!kIsWeb) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    return MenuAnchor(
      menuChildren: [
        for (final (format, label) in [
          (ExportFormat.pdf, l10n.clubsDownloadPdf),
          (ExportFormat.xlsx, l10n.clubsDownloadSheet),
        ])
          MenuItemButton(
            onPressed: () => _download(context, ref, format),
            child: Text(label),
          ),
      ],
      builder: (context, menu, _) {
        final icon = const Icon(Icons.download_outlined);
        final label = Text(
          club == null ? l10n.clubsDownloadAll : l10n.clubsDownload,
        );
        void open() => menu.isOpen ? menu.close() : menu.open();
        return secondary
            ? OutlinedButton.icon(icon: icon, label: label, onPressed: open)
            : FilledButton.tonalIcon(icon: icon, label: label, onPressed: open);
      },
    );
  }

  Future<void> _download(
    BuildContext context,
    WidgetRef ref,
    ExportFormat format,
  ) async {
    final l10n = AppLocalizations.of(context);
    final toasts = Toasts.of(context);
    final one = club;
    final draft = ExportDraft(
      sheet: 'participants',
      columns: one == null ? ['club', ..._columns] : _columns,
      filters: [
        if (one != null) ExportFilter(column: 'club', anyOf: [one.name]),
      ],
      sort: const [
        ExportSort(column: 'club'),
        ExportSort(column: 'lastName'),
      ],
      // A workbook: one worksheet per club.
      splitBy: one == null && format == ExportFormat.xlsx ? 'club' : null,
      format: format,
      pdfTitle: one == null
          ? l10n.clubsDownloadAllTitle
          : l10n.clubsDownloadTitle(one.name),
    );
    try {
      final file = await ref
          .read(exportRepositoryProvider)
          .download(eventId, draft);
      await ref.read(saveFileProvider)(file.name, file.bytes, file.mimeType);
    } on DioException {
      toasts.show(l10n.exportError, kind: ToastKind.error);
    }
  }
}

/// A club's name and short name, on a page of its own; [onRemove] for one already there.
class ClubForm extends StatefulWidget {
  const ClubForm({
    super.key,
    this.initial,
    required this.saving,
    required this.onSave,
    required this.onCancel,
    this.onRemove,
  });

  final Organization? initial;
  final bool saving;
  final ValueChanged<Organization> onSave;
  final VoidCallback onCancel;
  final VoidCallback? onRemove;

  @override
  State<ClubForm> createState() => _ClubFormState();
}

class _ClubFormState extends State<ClubForm> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.initial?.name);
  late final _shortName = TextEditingController(
    text: widget.initial?.shortName,
  );

  @override
  void dispose() {
    _name.dispose();
    _shortName.dispose();
    super.dispose();
  }

  void _done() {
    if (!_form.currentState!.validate()) return;
    final shortName = _shortName.text.trim();
    widget.onSave(
      Organization(
        id: widget.initial?.id,
        name: _name.text.trim(),
        shortName: shortName.isEmpty ? null : shortName,
      ),
    );
  }

  Widget _buttons(AppLocalizations l10n, CoreLocalizations core) => Wrap(
    spacing: AppSpacing.s,
    runSpacing: AppSpacing.s,
    children: [
      FilledButton(
        onPressed: widget.saving ? null : _done,
        child: Text(widget.initial == null ? l10n.clubsSaveNew : core.save),
      ),
      OutlinedButton(onPressed: widget.onCancel, child: Text(core.cancel)),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final core = CoreLocalizations.of(context);
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s,
        children: [
          Text(
            widget.initial == null
                ? l10n.organizationAdd
                : l10n.organizationEdit,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          TextFormField(
            controller: _name,
            autofocus: widget.initial == null,
            decoration: InputDecoration(labelText: l10n.organizationName),
            maxLength: 120,
            textCapitalization: TextCapitalization.words,
            validator: (v) =>
                v == null || v.trim().isEmpty ? l10n.fieldRequired : null,
          ),
          TextFormField(
            controller: _shortName,
            decoration: InputDecoration(labelText: l10n.organizationShortName),
            maxLength: 20,
            onFieldSubmitted: (_) => _done(),
          ),
          _buttons(l10n, core),
          if (widget.onRemove != null) ...[
            const Divider(height: AppSpacing.xxl),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                style: TextButton.styleFrom(
                  foregroundColor: Theme.of(context).colorScheme.error,
                ),
                icon: const Icon(Icons.delete_outline),
                label: Text(l10n.organizationRemove),
                onPressed: widget.saving ? null : widget.onRemove,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
