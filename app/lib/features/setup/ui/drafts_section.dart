import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../data/setup_repository.dart';

/// «Borradores» in «Mis eventos»: the assistant's work saved to go on with (any device).
class DraftsSection extends ConsumerWidget {
  const DraftsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final drafts = ref.watch(draftsProvider).value ?? const [];
    if (drafts.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xl),
      child: Card(
        margin: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.l,
                AppSpacing.l,
                AppSpacing.l,
                AppSpacing.xs,
              ),
              child: Semantics(
                header: true,
                child: Text(
                  l10n.draftsTitle,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ),
            for (final d in drafts)
              ListTile(
                leading: const Icon(Icons.edit_note),
                title: Text(d.title),
                subtitle: Text(
                  l10n.draftsSaved(
                    DateFormat.yMMMd(locale)
                        .add_Hm()
                        .format(d.updatedAt.toLocal()),
                  ),
                ),
                onTap: () => context.push(
                  d.eventId == null
                      ? '/events/new?draft=${d.id}'
                      : '/leagues/${d.eventId}/prepare?draft=${d.id}',
                ),
                trailing: IconButton(
                  tooltip: l10n.draftsDelete,
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => _delete(context, ref, d),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    DraftSummary draft,
  ) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await confirmAction(
      context,
      body: l10n.draftsDeleteConfirm(draft.title),
      confirmLabel: l10n.draftsDelete,
      destructive: true,
    );
    if (!confirmed) return;
    await ref.read(setupRepositoryProvider).deleteDraft(draft.id);
    ref.invalidate(draftsProvider);
  }
}
