import 'package:brackety_core/brackety_core.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/sheet_card.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/club_repository.dart';
import '../../events/data/measure_rules.dart';
import '../../events/data/my_event.dart';
import '../../events/data/participant.dart';
import '../../events/data/participant_record.dart';
import '../../events/state/club_providers.dart';
import '../../events/state/events_providers.dart';
import '../../events/ui/blocked_event.dart';
import '../../events/ui/measure_fields.dart';
import '../../group_standings/data/group_standings.dart';
import '../../group_standings/state/group_standings_providers.dart';
import 'club_panel_screen.dart';
import 'entry_row.dart';
import 'participant_form.dart';
import 'participant_sheet_matches.dart';
import 'participant_sheet_parts.dart';

/// The athlete's sheet (docs/producto/ajustes-rediseno.md, sesión 4): where they are now, their
/// details, paid or not and the guardian's consent, then their group, warnings and notes, medal and
/// matches; in a league's phase, their place in the league. Beside the list on wide screens; the
/// whole screen on phones and from the standings (see [showEntryDetail]).
class ParticipantDetail extends ConsumerWidget {
  const ParticipantDetail({
    super.key,
    required this.eventId,
    required this.participantId,
    this.onDeleted,
    this.showName = true,
  });

  final String eventId;
  final String participantId;
  final VoidCallback? onDeleted;

  /// Off where the screen's own title already is the name.
  final bool showName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ref
        .watch(participantsProvider(eventId))
        .value
        ?.where((p) => p.id == participantId)
        .firstOrNull;
    if (p == null) return const SizedBox.shrink();
    final me = ref.watch(myEventProvider(eventId)).value;
    final started =
        (me?.phaseState ?? PhaseState.notStarted) != PhaseState.notStarted;
    final record = started
        ? ref
              .watch(
                participantRecordProvider((
                  eventId: eventId,
                  participantId: p.id,
                )),
              )
              .value
        : null;
    final groupId = record?.groupId;
    final standings = groupId == null
        ? null
        : ref
              .watch(
                groupStandingsProvider((eventId: eventId, groupId: groupId)),
              )
              .value;
    final row = standings?.rows
        .where((r) => r.competitorId == p.id)
        .firstOrNull;
    final name = '${p.firstName} ${p.lastName}';
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.xl),
      children: [
        ..._header(context, ref, p, me, record, row, started),
        if (started && record != null && groupId == null) ...[
          const SizedBox(height: AppSpacing.l),
          SheetCard(
            title: AppLocalizations.of(context).sheetNoGroupTitle,
            children: [Text(AppLocalizations.of(context).sheetNoGroupBody)],
          ),
        ],
        if (standings != null) ..._group(p.id, groupId!, standings, row),
        if (record != null && groupId != null) ...[
          const SizedBox(height: AppSpacing.l),
          SheetRemarks(record: record),
          const SizedBox(height: AppSpacing.l),
          SheetMatches(record: record, name: name),
        ],
        if (!ref.watch(isCompetitionProvider(eventId)) &&
            p.personId != null) ...[
          const SizedBox(height: AppSpacing.l),
          SheetLeague(eventId: eventId, personId: p.personId!),
        ],
      ],
    );
  }

  List<Widget> _group(
    String participantId,
    String groupId,
    GroupStandings standings,
    StandingsRow? row,
  ) => [
    const SizedBox(height: AppSpacing.l),
    SheetGroup(
      eventId: eventId,
      groupId: groupId,
      participantId: participantId,
      standings: standings,
    ),
    if (standings.complete && row != null && row.place > 0) ...[
      const SizedBox(height: AppSpacing.l),
      SheetPrize(
        eventId: eventId,
        groupId: groupId,
        row: row,
        groupNumber: standings.groupNumber,
      ),
    ],
  ];

  List<Widget> _header(
    BuildContext context,
    WidgetRef ref,
    Participant p,
    MyEvent? me,
    ParticipantRecord? record,
    StandingsRow? row,
    bool started,
  ) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final warnings = entryWarnings(
      l10n,
      p,
      me?.measures ?? const MeasureRules(),
    );
    final group = ref.watch(groupNumbersProvider(eventId)).value?[p.id];
    return [
      if (showName)
        Text('${p.firstName} ${p.lastName}', style: text.headlineSmall),
      Text(
        [
          p.categoryName ?? l10n.noCategory,
          group == null ? l10n.entriesUngrouped : l10n.draftGroup(group),
        ].join(' · '),
        style: text.bodyMedium?.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
      if (warnings.isNotEmpty) ...[
        const SizedBox(height: AppSpacing.s),
        Wrap(
          spacing: AppSpacing.s,
          runSpacing: AppSpacing.xs,
          children: [for (final w in warnings) EntryWarningChip(w)],
        ),
      ],
      const SizedBox(height: AppSpacing.m),
      SheetNow(started: started, record: record, row: row),
      const SizedBox(height: AppSpacing.l),
      _fields(l10n, locale, p),
      const SizedBox(height: AppSpacing.m),
      _PaidTile(eventId: eventId, participant: p),
      const SizedBox(height: AppSpacing.m),
      UnlessBlocked(
        eventId: eventId,
        child: Wrap(
          spacing: AppSpacing.s,
          runSpacing: AppSpacing.s,
          children: [
            OutlinedButton.icon(
              icon: const Icon(Icons.edit_outlined),
              label: Text(l10n.entriesEdit),
              onPressed: () =>
                  showParticipantForm(context, eventId, participant: p),
            ),
            OutlinedButton.icon(
              icon: const Icon(Icons.delete_outline),
              label: Text(l10n.entriesDelete),
              onPressed: () => _delete(context, ref, p),
            ),
          ],
        ),
      ),
    ];
  }

  static Widget _fields(AppLocalizations l10n, String locale, Participant p) =>
      Wrap(
        spacing: AppSpacing.xl,
        runSpacing: AppSpacing.l,
        children: [
          _Field(l10n.columnAge, l10n.entriesAge(p.age)),
          _Field(l10n.entriesBirth, DateFormat.yMd(locale).format(p.birthDate)),
          _Field(l10n.sexLabel, sexText(l10n, p.sex)),
          _Field(
            l10n.measureWeight,
            p.weightKg == null ? '—' : weightText(l10n, locale, p.weightKg!),
          ),
          _Field(
            l10n.entriesHeight,
            p.heightCm == null ? '—' : l10n.heightCm(p.heightCm!),
          ),
          _Field(l10n.organizationLabel, p.organizationName ?? '—'),
          _Field(
            l10n.sheetConsent,
            p.age >= adultAge
                ? l10n.sheetConsentAdult
                : p.guardianConsent
                ? l10n.sheetConsentYes
                : l10n.sheetConsentMissing,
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

/// The sheet on its own screen (phones, and from the standings); deleting closes it.
Future<void> showEntryDetail(
  BuildContext context,
  String eventId,
  String participantId, {
  required String name,
}) => Navigator.of(context).push(
  MaterialPageRoute<void>(
    builder: (context) => Scaffold(
      appBar: AppBar(title: Text(name)),
      body: ParticipantDetail(
        eventId: eventId,
        participantId: participantId,
        onDeleted: () => Navigator.of(context).pop(),
        showName: false,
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

/// Paid or not, a mark only (the app takes no payment), with who changed it last and when.
class _PaidTile extends ConsumerWidget {
  const _PaidTile({required this.eventId, required this.participant});

  final String eventId;
  final Participant participant;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final p = participant;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final when = p.paidAt == null
        ? null
        : DateFormat.yMd(locale).add_Hm().format(p.paidAt!.toLocal());
    return Card.outlined(
      margin: EdgeInsets.zero,
      child: SwitchListTile(
        value: p.paid,
        title: Text(l10n.sheetPaid),
        subtitle: Text(
          p.paidBy != null && when != null
              ? l10n.sheetPaidBy(p.paidBy!, when)
              : l10n.sheetPaidHint,
        ),
        onChanged: ref.watch(eventBlockedProvider(eventId))
            ? null
            : (paid) async {
                final toasts = Toasts.of(context);
                try {
                  await ref
                      .read(clubRepositoryProvider)
                      .markPaid(eventId, p.id, paid);
                } on DioException catch (e) {
                  toasts.show(saveErrorMessage(l10n, e), kind: ToastKind.error);
                }
                ref.invalidate(participantsProvider(eventId));
              },
      ),
    );
  }
}
