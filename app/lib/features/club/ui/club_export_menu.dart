import 'package:brackety_core/brackety_core.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/upload/file_upload.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/club_repository.dart';
import '../../events/state/club_providers.dart';
import '../../events/ui/export_download.dart';
import '../../exports/data/export_models.dart';
import '../../exports/ui/export_screen.dart';

/// Brings the hall's results into this event (the Pi after the phase): counts first, then confirms.
const importResultsAction = 'import-results';

/// Opens the screen to build an export to measure.
const customExportAction = 'custom-export';

/// The CSVs and the whole event as downloads, and the import of the hall's results (web only, like
/// the CSVs).
class ClubExportMenu extends ConsumerWidget {
  const ClubExportMenu({super.key, required this.eventId, this.label});

  final String eventId;

  /// A labelled button instead of the bare icon.
  final String? label;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return PopupMenuButton<Object>(
      tooltip: l10n.exportMenu,
      icon: label == null ? const Icon(Icons.download_outlined) : null,
      child: label == null
          ? null
          : IgnorePointer(
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, AppSizes.touchTarget),
                ),
                onPressed: () {},
                icon: const Icon(Icons.download_outlined),
                label: Text(label!),
              ),
            ),
      onSelected: (value) => switch (value) {
        ExportPreset() => openExport(context, eventId, value),
        EventExport() => downloadExport(context, ref, eventId, value),
        customExportAction => context.push('/events/$eventId/club/export'),
        _ => _importResults(context, ref, eventId),
      },
      itemBuilder: (_) => _items(l10n),
    );
  }

  List<PopupMenuEntry<Object>> _items(AppLocalizations l10n) => [
    PopupMenuItem(
      value: ExportPreset.standings,
      child: Text(l10n.exportStandings),
    ),
    PopupMenuItem(
      value: ExportPreset.participants,
      child: Text(l10n.exportParticipants),
    ),
    PopupMenuItem(value: ExportPreset.matches, child: Text(l10n.exportMatches)),
    PopupMenuItem(
      value: ExportPreset.timeline,
      child: Text(l10n.exportTimeline),
    ),
    PopupMenuItem(
      value: customExportAction,
      child: ListTile(
        leading: const Icon(Icons.tune),
        title: Text(l10n.exportCustom),
      ),
    ),
    const PopupMenuDivider(),
    PopupMenuItem(
      value: EventExport.full,
      child: ListTile(
        leading: const Icon(Icons.folder_zip_outlined),
        title: Text(l10n.exportFull),
      ),
    ),
    PopupMenuItem(
      value: importResultsAction,
      child: ListTile(
        leading: const Icon(Icons.upload_file_outlined),
        title: Text(l10n.importResults),
      ),
    ),
  ];
}

Future<void> _importResults(
  BuildContext context,
  WidgetRef ref,
  String eventId,
) async {
  final l10n = AppLocalizations.of(context);
  final toasts = Toasts.of(context);
  final picked = await ref.read(pickFilesProvider)(
    accept: '.zip,.brackety',
    multiple: false,
  );
  if (picked.isEmpty) return;
  final repository = ref.read(clubRepositoryProvider);
  try {
    final counts = await repository.importResults(
      eventId,
      picked.single.bytes,
      dryRun: true,
    );
    if (counts.alreadyImported) {
      toasts.show(l10n.importResultsAlready);
      return;
    }
    if (!context.mounted) return;
    final confirmed = await confirmAction(
      context,
      title: l10n.importResultsTitle,
      body: l10n.importResultsBody(
        counts.groups,
        counts.matches,
        counts.actions,
        counts.newParticipants,
      ),
      confirmLabel: l10n.importResultsConfirm,
    );
    if (!confirmed) return;
    await repository.importResults(eventId, picked.single.bytes, dryRun: false);
    ref
      ..invalidate(standingsProvider(eventId))
      ..invalidate(matsOverviewProvider(eventId))
      ..invalidate(participantsProvider(eventId))
      ..invalidate(eventSettingsProvider(eventId));
    toasts.show(l10n.importResultsDone, kind: ToastKind.success);
  } on DioException catch (e) {
    final data = e.response?.data;
    final code = data is Map ? data['code'] : null;
    toasts.show(switch ((e.response?.statusCode, code)) {
      (409, 'RESULTS_OTHER_EVENT') => l10n.importResultsOtherEvent,
      (409, _) => l10n.importResultsConflict,
      (400, _) => l10n.importResultsInvalid,
      _ => l10n.importResultsError,
    }, kind: ToastKind.error);
  }
}
