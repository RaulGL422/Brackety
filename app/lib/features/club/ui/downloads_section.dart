import 'package:brackety_core/brackety_core.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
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
import 'export_audit_section.dart';

/// «Descargas y copias» in Ajustes (docs/producto/panel-club-rediseno.md, 9): the club's files of
/// the event, the full copy and bringing the hall's results back; and who downloaded personal data.
/// Files are saved by the web (as the CSVs); a phone says where to do it.
class DownloadsSection extends ConsumerWidget {
  const DownloadsSection({super.key, required this.eventId});

  final String eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    Widget tile(IconData icon, String title, String? hint, VoidCallback onTap) =>
        ListTile(
          minTileHeight: 64,
          leading: Icon(icon),
          title: Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          subtitle: hint == null ? null : Text(hint),
          trailing: const Icon(Icons.chevron_right),
          onTap: onTap,
        );
    Widget card(List<Widget> tiles) => Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (final (i, t) in tiles.indexed) ...[
            if (i > 0) const Divider(height: 1, indent: 56),
            t,
          ],
        ],
      ),
    );
    Widget heading(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xs,
        AppSpacing.l,
        AppSpacing.xs,
        AppSpacing.s,
      ),
      child: Semantics(
        header: true,
        child: Text(
          text,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!kIsWeb)
          Text(l10n.downloadsWebOnly)
        else ...[
          heading(l10n.downloadsFiles),
          card([
            tile(
              Icons.tune,
              l10n.exportCustom,
              l10n.downloadsCustomHint,
              () => context.push('/events/$eventId/club/export'),
            ),
            tile(
              Icons.emoji_events_outlined,
              l10n.exportStandings,
              null,
              () => openExport(context, eventId, ExportPreset.standings),
            ),
            tile(
              Icons.how_to_reg_outlined,
              l10n.exportParticipants,
              null,
              () => openExport(context, eventId, ExportPreset.participants),
            ),
            tile(
              Icons.sports_kabaddi_outlined,
              l10n.exportMatches,
              null,
              () => openExport(context, eventId, ExportPreset.matches),
            ),
            tile(
              Icons.schedule,
              l10n.exportTimeline,
              null,
              () => openExport(context, eventId, ExportPreset.timeline),
            ),
          ]),
          heading(l10n.downloadsCopies),
          card([
            tile(
              Icons.folder_zip_outlined,
              l10n.exportFull,
              l10n.downloadsFullHint,
              () => downloadExport(context, ref, eventId, EventExport.full),
            ),
            tile(
              Icons.upload_file_outlined,
              l10n.importResults,
              l10n.downloadsImportResultsHint,
              () => _importResults(context, ref, eventId),
            ),
          ]),
        ],
        const SizedBox(height: AppSpacing.xl),
        ExportAuditSection(eventId: eventId),
      ],
    );
  }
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
