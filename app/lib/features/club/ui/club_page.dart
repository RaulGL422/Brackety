import 'package:brackety_core/brackety_core.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/download/file_download.dart';
import '../../../core/status_tag.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/entrant_state.dart';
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
    final states = ref.watch(entrantStatesProvider(eventId)).value ?? const {};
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
        _athletes(l10n, text, athletes, groups, states, measures),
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
    Map<String, EntrantState> states,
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
            state: states[p.id],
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
    required this.state,
    required this.warnings,
  });

  final String eventId;
  final Participant participant;
  final int? group;
  final EntrantState? state;
  final List<String> warnings;

  String? _stageText(AppLocalizations l10n) => switch (state) {
    null => null,
    (stage: EntrantStage.waiting, position: _, disqualified: _) =>
      l10n.clubsEntrantWaiting,
    (stage: EntrantStage.playing, :final position, disqualified: _) =>
      l10n.clubsEntrantPlaying(position),
    (stage: EntrantStage.finished, :final position, disqualified: _) =>
      l10n.clubsEntrantFinished(position),
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = participant;
    final name = '${p.firstName} ${p.lastName}';
    return ListTile(
      minTileHeight: 64,
      title: Text(name),
      // The long tag goes under the line: beside the name it does not fit on a phone.
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.xs,
        children: [
          Text(
            [
              p.categoryName ?? l10n.noCategory,
              group == null ? l10n.entriesUngrouped : l10n.draftGroup(group!),
              ?_stageText(l10n),
            ].join(' · '),
          ),
          if (state?.disqualified ?? false)
            StatusTag(
              icon: Icons.block,
              label: l10n.clubsEntrantDisqualified,
              fill: BracketyColors.of(context).warningContainer,
              ink: BracketyColors.of(context).onWarningContainer,
            ),
        ],
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.s,
        children: [
          if (warnings.isNotEmpty)
            EntryWarningChip(warnings.first)
          else if (group == null)
            StatusTag(
              icon: Icons.group_off_outlined,
              label: l10n.entriesUngrouped,
              fill: BracketyColors.of(context).warningContainer,
              ink: BracketyColors.of(context).onWarningContainer,
            ),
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
