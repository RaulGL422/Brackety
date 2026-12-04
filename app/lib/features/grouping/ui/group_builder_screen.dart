import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/app_bar_action.dart';
import '../../../core/up_button.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/measure_rules.dart';
import '../../events/data/my_event.dart';
import '../../events/state/events_providers.dart';
import '../data/grouping_models.dart';
import '../state/group_draft.dart';
import '../state/grouping_providers.dart';
import 'age_sections.dart';
import 'create_groups.dart';
import 'done_groups.dart';
import 'draft_panel.dart';
import 'measures.dart';
import 'pick_mark.dart';
import 'read_only_notice.dart';

/// A category's participants: pick 4 (or 3 and a ghost) and send them to a mat.
/// Opened from a team category ([teamSize] set) for those left without a team, with a way back.
class GroupBuilderScreen extends ConsumerStatefulWidget {
  const GroupBuilderScreen({
    super.key,
    required this.eventId,
    required this.categoryId,
    this.categoryName,
    this.teamSize,
  });

  final String eventId;
  final String categoryId;
  final String? categoryName;

  /// Set when opened from a team category.
  final int? teamSize;

  @override
  ConsumerState<GroupBuilderScreen> createState() => _GroupBuilderScreenState();
}

/// The list's rows besides the participants and the age headings.
enum _Row { chips, done, allGrouped }

class _GroupBuilderScreenState extends ConsumerState<GroupBuilderScreen> {
  /// Only matters when the category mixes ages (F2-2).
  var _byAge = true;
  var _draft = const DraftGroup();
  var _sizes = (4, 4);

  // Always within the category's sizes: a fresh draft takes the largest.
  DraftGroup get _group => _draft.fitTo(_sizes.$1, _sizes.$2);
  set _group(DraftGroup group) => _draft = group;
  String? _matId;
  // By height first: on the day groups are made by size (Raul's mock A, TN-7).
  var _sort = ParticipantSort.height;
  var _busy = false;

  CategoryKey get _key =>
      (eventId: widget.eventId, categoryId: widget.categoryId);

  Future<void> _create() async {
    final l10n = AppLocalizations.of(context);
    final all =
        ref.read(categoryParticipantsProvider(_key)).value ??
        const <CategoryParticipant>[];
    final names = [
      for (final p in all)
        if (_group.contains(p.id)) p.fullName,
    ].join(', ');
    setState(() => _busy = true);
    final created = await createGroup(
      context,
      ref,
      eventId: widget.eventId,
      categoryId: widget.categoryId,
      group: _group,
      matId: _matId,
      refresh: _refresh,
      label: l10n.queuedGroupLabel(names),
    );
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (created) {
        // The next group keeps the size: a helper usually makes several alike.
        _group = DraftGroup(size: _group.size);
        _matId = null;
      }
    });
  }

  void _refresh() {
    ref.invalidate(categoryParticipantsProvider(_key));
    ref.invalidate(categoriesProvider(widget.eventId));
  }

  // By height or by name and, when ages mix, one heading per age: chips over the list.
  Widget _sortChips(AppLocalizations l10n, bool mixed) => Padding(
    padding: const EdgeInsets.fromLTRB(
      AppSpacing.m,
      AppSpacing.s,
      AppSpacing.m,
      AppSpacing.s,
    ),
    child: Wrap(
      spacing: AppSpacing.s,
      runSpacing: AppSpacing.xs,
      children: [
        for (final (sort, label) in [
          (ParticipantSort.height, l10n.sortByHeight),
          (ParticipantSort.name, l10n.sortByName),
        ])
          ChoiceChip(
            label: Text(label),
            selected: _sort == sort,
            onSelected: (_) => setState(() => _sort = sort),
          ),
        if (mixed)
          FilterChip(
            label: Text(l10n.splitByAge),
            selected: _byAge,
            onSelected: (on) => setState(() => _byAge = on),
          ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    listenHelperQueue(context, ref);
    _sizes = watchGroupSizes(ref, widget.eventId, widget.categoryId);
    // Another helper (or the superadmin) changed the groups: whoever got a group meanwhile leaves the
    // draft now, not with a refusal on "Create". Not while this helper's own group is being sent.
    ref.listen(categoryParticipantsProvider(_key), (_, next) {
      if (_busy) return;
      final taken = {
        for (final p in next.value ?? const <CategoryParticipant>[])
          if (p.isTaken && _group.members.contains(p.id)) p.id: p.fullName,
      };
      if (taken.isEmpty) return;
      setState(() => _group = _group.without(taken.keys.toSet()));
      Toasts.of(
        context,
      ).show(l10n.draftTakenElsewhere(taken.length, taken.values.join(', ')));
    });
    final participants = ref.watch(categoryParticipantsProvider(_key));
    final can = ref.watch(myPermissionsProvider(widget.eventId));
    final groups = can.contains(EventPermission.groups);
    final measures = can.contains(EventPermission.measures);
    final all = participants.value ?? const <CategoryParticipant>[];
    final left = all.any((p) => !p.isTaken);
    final panel = !groups || (!left && !_group.ghostMode)
        ? null
        : DraftPanel(
            eventId: widget.eventId,
            group: _group,
            matId: _matId,
            busy: _busy,
            onChanged: (change) => setState(() => _group = change(_group)),
            onMatChanged: (id) => setState(() => _matId = id),
            onCreate: _create,
            minSize: _sizes.$1,
            maxSize: _sizes.$2,
            labelOf: (id) {
              final all = participants.value ?? const <CategoryParticipant>[];
              final p = all.where((p) => p.id == id).firstOrNull;
              if (p == null) return '';
              String short(CategoryParticipant q) => q.lastName.isEmpty
                  ? q.firstName
                  : '${q.firstName} ${q.lastName.characters.first}.';
              // Two «Alba M.» in the category: the full name, or nobody knows which one is in.
              final shared = all.any(
                (q) => q.id != p.id && short(q) == short(p),
              );
              final name = shared ? '${p.firstName} ${p.lastName}' : short(p);
              // Ages mixed in the category: the group shows whose age is whose (F2-2).
              return mixesAges(all) ? '$name · ${p.age}' : name;
            },
          );
    final list = AsyncView(
      value: participants,
      onRetry: _refresh,
      data: (all) {
        final rules = measureRulesOf(ref, widget.eventId);
        final sorted = sortParticipants(all, _sort);
        final mixed = mixesAges(all);
        // Who already has a group is in the folded list on top; as a wildcard, they can be picked.
        final free = sorted
            .where((p) => !p.isTaken || (_group.ghostMode && !p.queued))
            .toList();
        final rows = <Object>[
          _Row.chips,
          if (all.any((p) => p.isTaken)) _Row.done,
          if (free.isEmpty) _Row.allGrouped,
          ...(mixed && _byAge ? withAgeHeadings(free) : free),
        ];
        return RefreshIndicator(
          onRefresh: () =>
              ref.refresh(categoryParticipantsProvider(_key).future),
          child: ListView.builder(
            itemCount: rows.length,
            itemBuilder: (context, i) {
              final row = rows[i];
              if (row is AgeHeading) return AgeHeadingTile(heading: row);
              if (row == _Row.chips) return _sortChips(l10n, mixed);
              if (row == _Row.allGrouped) return const AllGrouped();
              if (row == _Row.done) {
                return Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.m,
                    0,
                    AppSpacing.m,
                    AppSpacing.s,
                  ),
                  child: DoneGroups(
                    participants: all,
                    onUndo: !groups
                        ? null
                        : (p) => undoGroup(
                            context,
                            ref,
                            eventId: widget.eventId,
                            groupId: p.groupId!,
                            number: p.groupNumber!,
                            refresh: _refresh,
                          ),
                  ),
                );
              }
              row as CategoryParticipant;
              final p = row;
              return _ParticipantTile(
                participant: p,
                group: _group,
                rules: rules,
                onTap: blockedByMeasures(rules, p)
                    ? !measures
                          ? null
                          : () async {
                              if (await showMeasuresDialog(
                                context,
                                widget.eventId,
                                p,
                              )) {
                                _refresh();
                              }
                            }
                    : !groups
                    ? null
                    : () => setState(
                        () => _group = _group.toggle(p.id, grouped: p.isTaken),
                      ),
              );
            },
          ),
        );
      },
    );
    final wide = WindowSize.of(context) == WindowSize.expanded;
    return Scaffold(
      appBar: AppBar(
        leading: UpButton(
          label: l10n.categoriesTitle,
          fallback: '/events/${widget.eventId}/categories',
        ),
        leadingWidth: UpButton.leadingWidth(context),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.categoryName == null
                  ? l10n.categoriesTitle
                  : widget.categoryName!,
            ),
            if (participants.value case final all?)
              Text(
                l10n.groupingCounts(
                  all.where((p) => !p.isTaken).length,
                  all.map((p) => p.groupNumber).nonNulls.toSet().length,
                ),
                style: Theme.of(context).textTheme.bodySmall,
              ),
          ],
        ),
        actions: [
          if (widget.teamSize != null)
            AppBarAction(
              icon: Icons.groups_outlined,
              label: l10n.teamGroup,
              // Replaces this screen, so back goes to the categories.
              onPressed: () => context.pushReplacement(
                Uri(
                  path:
                      '/events/${widget.eventId}/categories/${widget.categoryId}/teams',
                  queryParameters: {
                    'name': widget.categoryName ?? '',
                    'size': '${widget.teamSize}',
                  },
                ).toString(),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          if (!groups && !measures) const ReadOnlyNotice(),
          Expanded(
            child: wide && panel != null
                ? Row(
                    children: [
                      Expanded(flex: 3, child: list),
                      Expanded(
                        flex: 2,
                        child: Align(
                          alignment: Alignment.topCenter,
                          child: panel,
                        ),
                      ),
                    ],
                  )
                : Column(
                    children: [
                      Expanded(child: list),
                      ?panel,
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _ParticipantTile extends StatelessWidget {
  const _ParticipantTile({
    required this.participant,
    required this.group,
    required this.rules,
    required this.onTap,
  });

  final CategoryParticipant participant;
  final DraftGroup group;

  /// A required measure missing: tapping asks for it instead of picking.
  final MeasureRules rules;

  /// Null for whoever may not pick (nor measure, when blocked).
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = participant;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final blocked = blockedByMeasures(rules, p);
    final state = group.stateOf(p.id, grouped: p.isTaken);
    final picked = state == PickState.member || state == PickState.ghost;
    return ListTile(
      // Picked: tinted, as in the mock, so the group reads in the list too.
      selected: picked,
      selectedTileColor: Theme.of(context).colorScheme.secondaryContainer,
      selectedColor: Theme.of(context).colorScheme.onSecondaryContainer,
      enabled: blocked || state != PickState.unavailable,
      onTap: onTap,
      leading: blocked
          ? Icon(
              Icons.monitor_weight_outlined,
              color: Theme.of(context).colorScheme.error,
              semanticLabel: l10n.measuresWrite,
            )
          : onTap == null
          ? null
          : PickMark(state: state, onTap: onTap!, label: p.fullName),
      title: Text(p.fullName),
      subtitle: Text(
        [
          participantSummary(l10n, locale, rules, p),
          if (p.teamNumber != null) l10n.teamName(p.teamNumber!),
        ].join(' · '),
      ),
      trailing: state == PickState.ghost
          ? Chip(label: Text(l10n.ghostBadge))
          : blocked
          ? Chip(label: Text(l10n.measuresWriteShort))
          : p.isGrouped
          ? Chip(label: Text(l10n.draftGroup(p.groupNumber!)))
          : null,
    );
  }
}
