import 'package:brackety_core/brackety_core.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/upload/file_upload.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../auth/data/api_error.dart';
import '../../match/data/scoreboard_repository.dart';

/// «Recuperar un dispositivo sin conexión», in «Tapices»: the club uploads the file a referee's
/// device saved with the actions it could not send. The file is signed by that device: the server
/// refuses one edited or written by someone else (docs/producto/panel-club-rediseno.md, 5), and
/// takes each action once, so uploading it twice changes nothing. The outcome stays on the card.
class DeviceRecoveryCard extends ConsumerStatefulWidget {
  const DeviceRecoveryCard({super.key, required this.eventId});

  final String eventId;

  @override
  ConsumerState<DeviceRecoveryCard> createState() => _DeviceRecoveryCardState();
}

class _DeviceRecoveryCardState extends ConsumerState<DeviceRecoveryCard> {
  var _busy = false;
  String? _outcome;
  var _failed = false;

  Future<void> _import() async {
    final l10n = AppLocalizations.of(context);
    final files = await ref.read(pickFilesProvider)(
      accept: '.csv,text/csv',
      multiple: false,
    );
    if (files.isEmpty) return;
    setState(() => _busy = true);
    try {
      final result = await ref
          .read(scoreboardRepositoryProvider)
          .importOps(widget.eventId, files.first.bytes);
      setState(() {
        _failed = false;
        _outcome = l10n.importOpsResult(
          result.applied,
          result.duplicates,
          result.inReview,
          result.skipped,
        );
      });
    } on DioException catch (e) {
      setState(() {
        _failed = true;
        _outcome = switch (ApiError.from(e).code) {
          'OPS_UNSIGNED' => l10n.importOpsUnsigned,
          'OPS_BAD_SIGNATURE' => l10n.importOpsBadSignature,
          'OPS_OTHER_MAT' => l10n.importOpsOtherMat,
          'OPS_NOT_STAFF' => l10n.importOpsNotStaff,
          'OPS_OUT_OF_TIME' => l10n.importOpsOutOfTime,
          _ => l10n.importOpsError,
        };
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = BracketyColors.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.l),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.phonelink_erase_outlined),
                const SizedBox(width: AppSpacing.s),
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      l10n.importOps,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s),
            Text(l10n.importOpsHint, style: theme.textTheme.bodyMedium),
            const SizedBox(height: AppSpacing.m),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(0, AppSizes.touchTarget),
              ),
              icon: _busy
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.upload_file_outlined),
              label: Text(l10n.importOpsPick),
              onPressed: _busy ? null : _import,
            ),
            if (_outcome case final outcome?) ...[
              const SizedBox(height: AppSpacing.m),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    _failed ? Icons.error_outline : Icons.check_circle_outline,
                    color: _failed ? theme.colorScheme.error : colors.success,
                  ),
                  const SizedBox(width: AppSpacing.s),
                  Expanded(child: Text(outcome)),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
