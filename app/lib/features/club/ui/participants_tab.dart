import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/measure_rules.dart';
import '../../events/data/my_event.dart';
import '../../events/data/participant.dart';
import '../../events/state/club_providers.dart';
import '../../events/state/events_providers.dart';
import '../../events/ui/blocked_event.dart';
import '../../exports/data/export_models.dart';
import '../../exports/ui/export_screen.dart';
import '../../league/ui/reenrol_dialog.dart';
import 'entry_row.dart';
import 'participant_detail.dart';
import 'participant_form.dart';

enum _Filter { all, ungrouped, missing, unpaid }

/// The people entered in the event (docs/producto/panel-club-rediseno.md, 6): search, filters, and each
/// one's detail beside the list on wide screens or on its own screen on phones.
class ParticipantsTab extends ConsumerStatefulWidget {
  const ParticipantsTab({super.key, required this.eventId, this.participantId});

  final String eventId;

  /// The athlete whose sheet opens, from its address (`/events/:eventId/club/participants/:id`).
  final String? participantId;

  @override
  ConsumerState<ParticipantsTab> createState() => _ParticipantsTabState();
}

class _ParticipantsTabState extends ConsumerState<ParticipantsTab> {
  var _query = '';
  var _filter = _Filter.all;
  String? _category;
  String? _club;
  late String? _selected = widget.participantId;

  String get eventId => widget.eventId;

  @override
  Widget build(BuildContext context) {
    final provider = participantsProvider(eventId);
    return AsyncView(
      value: ref.watch(provider),
      onRetry: () => ref.invalidate(provider),
      data: (participants) => LayoutBuilder(
        builder: (context, box) {
          final wide = box.maxWidth >= 900;
          if (!wide && widget.participantId != null) {
            return _alone(context, widget.participantId!);
          }
          final list = _list(context, participants, wide);
          if (!wide) return list;
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // The list narrow at the left, the sheet with room at the right (Raul, 2026-12-19).
              SizedBox(width: 400, child: list),
              const VerticalDivider(width: 1),
              Expanded(
                child: _selected == null
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.xl),
                          child: Text(
                            AppLocalizations.of(context).entriesPick,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      )
                    : ParticipantDetail(
                        key: ValueKey(_selected),
                        eventId: eventId,
                        participantId: _selected!,
                        onDeleted: () => setState(() => _selected = null),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  /// On a phone, the sheet opened by its address takes the tab, with the way back to the list.
  Widget _alone(BuildContext context, String participantId) {
    void back() => context.replace('/events/$eventId/club/participants');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            icon: const Icon(Icons.arrow_back),
            label: Text(AppLocalizations.of(context).sheetBackToEntries),
            onPressed: back,
          ),
        ),
        Expanded(
          child: ParticipantDetail(
            eventId: eventId,
            participantId: participantId,
            onDeleted: back,
            showName: false,
          ),
        ),
      ],
    );
  }

  Widget _list(BuildContext context, List<Participant> all, bool wide) {
    final l10n = AppLocalizations.of(context);
    final measures =
        ref.watch(myEventProvider(eventId)).value?.measures ??
        const MeasureRules();
    final groups = ref.watch(groupNumbersProvider(eventId)).value ?? const {};
    bool missing(Participant p) => entryWarnings(l10n, p, measures).isNotEmpty;
    bool ungrouped(Participant p) => !groups.containsKey(p.id);
    final matching = _matching(all);
    final counts = {
      _Filter.all: matching.length,
      _Filter.ungrouped: matching.where(ungrouped).length,
      _Filter.missing: matching.where(missing).length,
      _Filter.unpaid: matching.where((p) => !p.paid).length,
    };
    final shown = switch (_filter) {
      _Filter.all => matching,
      _Filter.ungrouped => matching.where(ungrouped).toList(),
      _Filter.missing => matching.where(missing).toList(),
      _Filter.unpaid => matching.where((p) => !p.paid).toList(),
    };
    final list = ListView(
      padding: EdgeInsets.only(bottom: wide ? AppSpacing.xl : 96),
      children: [
        _Header(
          eventId: eventId,
          count: all.length,
          wide: wide,
          onSearch: (v) => setState(() => _query = v),
        ),
        _filters(context, all, counts),
        if (all.isEmpty || shown.isEmpty)
          Padding(
            padding: const EdgeInsets.all(AppSpacing.l),
            child: Text(
              all.isEmpty ? l10n.categoriesEmpty : l10n.entriesNoMatch,
              textAlign: TextAlign.center,
            ),
          ),
        for (final p in shown)
          EntryRow(
            p: p,
            warnings: entryWarnings(l10n, p, measures),
            selected: wide && p.id == _selected,
            onTap: () => wide
                ? setState(() => _selected = p.id)
                : showEntryDetail(
                    context,
                    eventId,
                    p.id,
                    name: '${p.firstName} ${p.lastName}',
                  ),
          ),
      ],
    );
    if (wide) return list;
    return Stack(
      children: [
        Positioned.fill(child: list),
        PositionedDirectional(
          end: AppSpacing.l,
          bottom: AppSpacing.l,
          child: UnlessBlocked(
            eventId: eventId,
            child: _RegisterButton(eventId: eventId, floating: true),
          ),
        ),
      ],
    );
  }

  Widget _filters(
    BuildContext context,
    List<Participant> all,
    Map<_Filter, int> counts,
  ) {
    final l10n = AppLocalizations.of(context);
    final categories = {for (final p in all) ?p.categoryName}.toList()..sort();
    final clubs = {
      for (final p in all)
        if (p.organizationId != null)
          p.organizationId!: p.organizationName ?? '',
    };
    final names = {
      _Filter.all: l10n.entriesAll,
      _Filter.ungrouped: l10n.entriesUngrouped,
      _Filter.missing: l10n.entriesMissing,
      _Filter.unpaid: l10n.entriesUnpaid,
    };
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.l,
        0,
        AppSpacing.l,
        AppSpacing.s,
      ),
      child: Wrap(
        spacing: AppSpacing.s,
        runSpacing: AppSpacing.s,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          for (final f in _Filter.values)
            ChoiceChip(
              label: Text('${names[f]} ${counts[f]}'),
              selected: _filter == f,
              onSelected: (_) => setState(() => _filter = f),
            ),
          if (categories.length > 1)
            _choice(l10n.entriesAnyCategory, _category, {
              for (final c in categories) c: c,
            }, (v) => setState(() => _category = v)),
          if (clubs.length > 1)
            _choice(
              l10n.entriesAnyClub,
              _club,
              clubs,
              (v) => setState(() => _club = v),
            ),
        ],
      ),
    );
  }

  /// By name, after the search and the category and club chosen.
  List<Participant> _matching(List<Participant> all) {
    final query = _query.trim().toLowerCase();
    return [
      for (final p in all)
        if (_name(p).contains(query) &&
            (_category == null || p.categoryName == _category) &&
            (_club == null || p.organizationId == _club))
          p,
    ]..sort((a, b) => _name(a).compareTo(_name(b)));
  }

  /// A filter by one value of [options] (value → its name), or [any].
  static Widget _choice(
    String any,
    String? value,
    Map<String, String> options,
    ValueChanged<String?> onChanged,
  ) => DropdownButton<String?>(
    value: value,
    hint: Text(any),
    items: [
      DropdownMenuItem(child: Text(any)),
      for (final MapEntry(key: id, value: name) in options.entries)
        DropdownMenuItem(value: id, child: Text(name)),
    ],
    onChanged: onChanged,
  );

  static String _name(Participant p) =>
      '${p.firstName} ${p.lastName}'.toLowerCase();
}

/// The count, the search, «Inscribir» (a floating button on phones) and the other ways in under «⋮».
class _Header extends ConsumerWidget {
  const _Header({
    required this.eventId,
    required this.count,
    required this.wide,
    required this.onSearch,
  });

  final String eventId;
  final int count;
  final bool wide;
  final ValueChanged<String> onSearch;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final search = TextField(
      decoration: InputDecoration(
        prefixIcon: const Icon(Icons.search),
        hintText: l10n.entriesSearch,
        isDense: true,
      ),
      onChanged: onSearch,
    );
    final menu = _menu(context, ref);
    final title = Text(
      l10n.entriesCount(count),
      style: Theme.of(context).textTheme.titleLarge,
    );
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.l),
      // The list is narrow beside the sheet too: search goes under the title.
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s,
        children: [
          Row(
            spacing: AppSpacing.s,
            children: [
              Expanded(child: title),
              if (wide)
                UnlessBlocked(
                  eventId: eventId,
                  child: _RegisterButton(eventId: eventId),
                ),
              menu,
            ],
          ),
          search,
        ],
      ),
    );
  }

  Widget _menu(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final me = ref.watch(myEventProvider(eventId)).value;
    final isClub = me?.isClub ?? false;
    // Who enters people may also import a list (Raul, 2026-11-24); re-enrolling stays the club's.
    final entersPeople = me?.changes(EventPermission.participants) ?? false;
    final phases = ref.watch(clubPhasesProvider(eventId)).value?.length ?? 0;
    if (!isClub && !entersPeople) return const SizedBox.shrink();
    return PopupMenuButton<VoidCallback>(
      tooltip: l10n.entriesMore,
      icon: const Icon(Icons.more_vert),
      onSelected: (action) => action(),
      itemBuilder: (context) => [
        if (entersPeople)
          PopupMenuItem(
            value: () => context.push('/events/$eventId/club/import'),
            child: Text(l10n.entriesImportCsv),
          ),
        if ((me?.clubChanges ?? false) && phases > 1)
          PopupMenuItem(
            value: () => showReenrolDialog(context, eventId),
            child: Text(l10n.reenrolButton),
          ),
        if (isClub)
          PopupMenuItem(
            value: () =>
                openExport(context, eventId, ExportPreset.participants),
            child: Text(l10n.entriesExport),
          ),
      ],
    );
  }
}

class _RegisterButton extends StatelessWidget {
  const _RegisterButton({required this.eventId, this.floating = false});

  final String eventId;
  final bool floating;

  @override
  Widget build(BuildContext context) {
    final label = Text(AppLocalizations.of(context).entriesRegister);
    const icon = Icon(Icons.person_add_alt);
    void onPressed() => showParticipantForm(context, eventId);
    return floating
        ? FloatingActionButton.extended(
            heroTag: null,
            icon: icon,
            label: label,
            onPressed: onPressed,
          )
        : FilledButton.icon(icon: icon, label: label, onPressed: onPressed);
  }
}
