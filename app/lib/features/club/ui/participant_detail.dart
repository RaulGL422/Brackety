import 'package:brackety_core/brackety_core.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/club_repository.dart';
import '../../events/data/measure_rules.dart';
import '../../events/data/my_event.dart';
import '../../events/data/participant.dart';
import '../../events/state/club_providers.dart';
import '../../events/state/events_providers.dart';
import '../../events/ui/measure_fields.dart';
import '../../events/ui/participant_record_sheet.dart';
import 'club_panel_screen.dart';
import 'entry_row.dart';
import 'participant_form.dart';

/// A person's entry: their details with labels, edit, their matches once started, and delete apart.
/// Beside the list on wide screens; the whole screen on phones (see [showEntryDetail]).
class ParticipantDetail extends ConsumerWidget {
  const ParticipantDetail({
    super.key,
    required this.eventId,
    required this.participantId,
    this.onDeleted,
  });

  final String eventId;
  final String participantId;
  final VoidCallback? onDeleted;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ref
        .watch(participantsProvider(eventId))
        .value
        ?.where((p) => p.id == participantId)
        .firstOrNull;
    if (p == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final me = ref.watch(myEventProvider(eventId)).value;
    final started =
        (me?.phaseState ?? PhaseState.notStarted) != PhaseState.notStarted;
    final warnings = entryWarnings(
      l10n,
      p,
      me?.measures ?? const MeasureRules(),
    );
    final group = ref.watch(groupNumbersProvider(eventId)).value?[p.id];
    final name = '${p.firstName} ${p.lastName}';
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.xl),
      children: [
        Text(name, style: text.headlineSmall),
        if (warnings.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.s),
          Wrap(
            spacing: AppSpacing.s,
            runSpacing: AppSpacing.xs,
            children: [for (final w in warnings) EntryWarningChip(w)],
          ),
        ],
        const SizedBox(height: AppSpacing.l),
        _fields(l10n, locale, p, group),
        const SizedBox(height: AppSpacing.xl),
        ..._actions(context, ref, p, started),
      ],
    );
  }

  List<Widget> _actions(
    BuildContext context,
    WidgetRef ref,
    Participant p,
    bool started,
  ) {
    final l10n = AppLocalizations.of(context);
    final name = '${p.firstName} ${p.lastName}';
    return [
      Wrap(
        spacing: AppSpacing.s,
        runSpacing: AppSpacing.s,
        children: [
          OutlinedButton.icon(
            icon: const Icon(Icons.edit_outlined),
            label: Text(l10n.entriesEdit),
            onPressed: () =>
                showParticipantForm(context, eventId, participant: p),
          ),
          // Before the start nobody has fought: nothing to see yet.
          if (started)
            OutlinedButton.icon(
              icon: const Icon(Icons.sports_martial_arts),
              label: Text(l10n.recordOpen),
              onPressed: () => showParticipantRecord(
                context,
                eventId: eventId,
                participantId: p.id,
                name: name,
              ),
            ),
        ],
      ),
      const SizedBox(height: AppSpacing.xxl),
      const Divider(),
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: TextButton.icon(
          style: TextButton.styleFrom(
            foregroundColor: Theme.of(context).colorScheme.error,
          ),
          icon: const Icon(Icons.delete_outline),
          label: Text(l10n.entriesDelete),
          onPressed: () => _delete(context, ref, p),
        ),
      ),
    ];
  }

  static Widget _fields(
    AppLocalizations l10n,
    String locale,
    Participant p,
    int? group,
  ) => Wrap(
    spacing: AppSpacing.xl,
    runSpacing: AppSpacing.l,
    children: [
      _Field(l10n.columnAge, l10n.entriesAge(p.age)),
      _Field(l10n.entriesBirth, DateFormat.yMd(locale).format(p.birthDate)),
      _Field(l10n.sexLabel, sexText(l10n, p.sex)),
      _Field(
        l10n.entriesHeight,
        p.heightCm == null ? '—' : l10n.heightCm(p.heightCm!),
      ),
      _Field(
        l10n.measureWeight,
        p.weightKg == null ? '—' : weightText(l10n, locale, p.weightKg!),
      ),
      _Field(l10n.organizationLabel, p.organizationName ?? '—'),
      _Field(l10n.categoryLabel, p.categoryName ?? l10n.noCategory),
      _Field(
        l10n.entriesGroup,
        group == null ? l10n.entriesUngrouped : l10n.draftGroup(group),
      ),
    ],
  );

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    Participant p,
  ) async {
    final l10n = AppLocalizations.of(context);
    final toasts = Toasts.of(context);
    final scheme = Theme.of(context).colorScheme;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        actionsOverflowDirection: VerticalDirection.up,
        actionsOverflowButtonSpacing: 8,
        title: Text(
          l10n.deleteParticipantTitle('${p.firstName} ${p.lastName}'),
        ),
        content: Text(l10n.entriesDeleteBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(CoreLocalizations.of(context).cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: scheme.error,
              foregroundColor: scheme.onError,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.entriesDelete),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await ref.read(clubRepositoryProvider).deleteParticipant(eventId, p.id);
      onDeleted?.call();
      ref.invalidate(participantsProvider(eventId));
    } on DioException catch (e) {
      toasts.show(saveErrorMessage(l10n, e), kind: ToastKind.error);
    }
  }
}

/// On phones the detail takes the whole screen; deleting closes it.
Future<void> showEntryDetail(
  BuildContext context,
  String eventId,
  Participant p,
) => Navigator.of(context).push(
  MaterialPageRoute<void>(
    builder: (context) => Scaffold(
      appBar: AppBar(title: Text('${p.firstName} ${p.lastName}')),
      body: ParticipantDetail(
        eventId: eventId,
        participantId: p.id,
        onDeleted: () => Navigator.of(context).pop(),
      ),
    ),
  ),
);

class _Field extends StatelessWidget {
  const _Field(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return SizedBox(
      width: 140,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: text.labelMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          Text(value, style: text.bodyLarge),
        ],
      ),
    );
  }
}
