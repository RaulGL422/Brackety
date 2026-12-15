import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/app_bar_action.dart';
import '../../../core/up_button.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/my_event.dart';
import '../../events/state/events_providers.dart';
import '../data/grouping_models.dart';
import '../state/group_draft.dart';
import '../state/grouping_providers.dart';
import 'age_sections.dart';
import 'create_groups.dart';
import 'done_groups.dart';
import 'grouping_parts.dart';
import 'measures.dart';
import 'new_group_panel.dart';
import 'participant_header.dart';
import 'participant_table.dart';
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
  var _descending = false;
  var _busy = false;

  /// On a phone: the new group's options unfolded, and the made groups' tab instead of the list.
  var _open = false;
  var _showDone = false;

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
      members: [
        for (final id in _group.members)
          for (final p in all)
            if (p.id == id) (name: p.fullName, club: p.club),
      ],
      category: widget.categoryName,
      left: all.where((p) => !p.isTaken && !_group.contains(p.id)).length,
    );
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (created) {
        // The next group keeps the size: a helper usually makes several alike.
        _group = DraftGroup(size: _group.size);
        _matId = null;
        _open = false;
      }
    });
  }

  void _refresh() {
    ref.invalidate(categoryParticipantsProvider(_key));
    ref.invalidate(categoriesProvider(widget.eventId));
  }

  // The sorted column again turns the order round; another one starts from the lowest.
  void _sortBy(ParticipantSort column) => setState(() {
    _descending = column == _sort && !_descending;
    _sort = column;
  });

  void _dropTakenFromDraft(AppLocalizations l10n) {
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
  }

  String _labelOf(List<CategoryParticipant> all, String id) {
    final p = all.where((p) => p.id == id).firstOrNull;
    if (p == null) return '';
    String short(CategoryParticipant q) => q.lastName.isEmpty
        ? q.firstName
        : '${q.firstName} ${q.lastName.characters.first}.';
    // Two «Alba M.» in the category: the full name, or nobody knows which one is in.
    final shared = all.any((q) => q.id != p.id && short(q) == short(p));
    final name = shared ? '${p.firstName} ${p.lastName}' : short(p);
    // Ages mixed in the category: the group shows whose age is whose (F2-2).
    return mixesAges(all) ? '$name · ${p.age}' : name;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    listenHelperQueue(context, ref);
    _sizes = watchGroupSizes(ref, widget.eventId, widget.categoryId);
    _dropTakenFromDraft(l10n);
    final participants = ref.watch(categoryParticipantsProvider(_key));
    final can = ref.watch(myPermissionsProvider(widget.eventId));
    final groups = can.contains(EventPermission.groups);
    final measures = can.contains(EventPermission.measures);
    final all = participants.value ?? const <CategoryParticipant>[];
    final freeCount = all.where((p) => !p.isTaken).length;
    final doneCount = all.map((p) => p.groupNumber).nonNulls.toSet().length;
    final wide = WindowSize.of(context) == WindowSize.expanded;
    final showDone = !wide && _showDone;
    // Nobody left to group, and no wildcard to pick among those grouped: no new group.
    final canBuild = groups && (freeCount > 0 || _group.ghostMode);
    NewGroupPanel? panel({required bool foldable}) =>
        canBuild ? _panel(all, foldable: foldable) : null;
    final done = _done(all, canUndo: groups);
    final list = AsyncView(
      value: participants,
      onRetry: _refresh,
      data: (all) => _list(all, wide: wide, groups: groups, measures: measures),
    );
    final content = wide
        ? _wide(list, panel(foldable: false), done, doneCount)
        : showDone
        ? _doneTab(done)
        : Column(
            children: [
              Expanded(child: list),
              ?panel(foldable: true),
            ],
          );
    return Scaffold(
      appBar: _appBar(
        l10n,
        subtitle: participants.hasValue
            ? _subtitle(
                l10n,
                freeCount,
                doneCount,
                wide: wide,
                doneTab: showDone,
              )
            : null,
        byAge: mixesAges(all) && !showDone,
      ),
      body: Column(
        children: [
          if (!groups && !measures) const ReadOnlyNotice(),
          if (!wide) _tabs(freeCount, doneCount),
          Expanded(child: content),
        ],
      ),
    );
  }

  // A wide screen shows both lists; a phone, the one of its tab.
  static String _subtitle(
    AppLocalizations l10n,
    int free,
    int done, {
    required bool wide,
    required bool doneTab,
  }) => wide
      ? l10n.groupingCounts(free, done)
      : doneTab
      ? l10n.groupingDoneCount(done)
      : l10n.groupingFreeCount(free);

  Widget _tabs(int free, int done) => GroupingTabs(
    showDone: _showDone,
    free: free,
    done: done,
    onChanged: (on) => setState(() => _showDone = on),
  );

  Widget _doneTab(Widget done) =>
      ListView(padding: const EdgeInsets.all(AppSpacing.m), children: [done]);

  Widget _wide(Widget list, Widget? panel, Widget done, int doneCount) => Row(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Expanded(flex: 3, child: list),
      Expanded(
        flex: 2,
        child: GroupingSide(panel: panel, done: done, doneCount: doneCount),
      ),
    ],
  );

  NewGroupPanel _panel(
    List<CategoryParticipant> all, {
    required bool foldable,
  }) => NewGroupPanel(
    eventId: widget.eventId,
    group: _group,
    matId: _matId,
    busy: _busy,
    wildcards:
        ref.watch(myEventProvider(widget.eventId)).value?.wildcards ?? true,
    open: foldable ? _open : null,
    onToggle: () => setState(() => _open = !_open),
    onChanged: (change) => setState(() => _group = change(_group)),
    onMatChanged: (id) => setState(() => _matId = id),
    onCreate: _create,
    minSize: _sizes.$1,
    maxSize: _sizes.$2,
    labelOf: (id) => _labelOf(all, id),
  );

  DoneGroups _done(List<CategoryParticipant> all, {required bool canUndo}) =>
      DoneGroups(
        participants: all,
        onUndo: !canUndo
            ? null
            : (p) => undoGroup(
                context,
                ref,
                eventId: widget.eventId,
                groupId: p.groupId!,
                number: p.groupNumber!,
                refresh: _refresh,
              ),
      );

  PreferredSizeWidget _appBar(
    AppLocalizations l10n, {
    required String? subtitle,
    required bool byAge,
  }) => AppBar(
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
        if (subtitle != null)
          Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
      ],
    ),
    actions: [
      if (byAge)
        ByAgeButton(on: _byAge, onChanged: (on) => setState(() => _byAge = on)),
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
      const SizedBox(width: AppSpacing.s),
    ],
  );

  Widget _list(
    List<CategoryParticipant> all, {
    required bool wide,
    required bool groups,
    required bool measures,
  }) {
    final rules = measureRulesOf(ref, widget.eventId);
    final columns = ParticipantColumns.of(rules, wide: wide);
    final sorted = sortParticipants(all, _sort, descending: _descending);
    // Who already has a group is under «Grupos hechos»; as a wildcard, they can be picked here.
    final free = sorted
        .where((p) => !p.isTaken || (_group.ghostMode && !p.queued))
        .toList();
    final rows = <Object>[
      ...(mixesAges(all) && _byAge ? withAgeHeadings(free) : free),
    ];
    return Column(
      children: [
        ParticipantHeader(
          columns: columns,
          sort: _sort,
          descending: _descending,
          onSort: _sortBy,
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () =>
                ref.refresh(categoryParticipantsProvider(_key).future),
            child: ListView.builder(
              itemCount: free.isEmpty ? 1 : rows.length,
              itemBuilder: (context, i) {
                if (free.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(AppSpacing.m),
                    child: AllGrouped(),
                  );
                }
                final row = rows[i];
                if (row is AgeHeading) return AgeHeadingTile(heading: row);
                final p = row as CategoryParticipant;
                return ParticipantRow(
                  participant: p,
                  group: _group,
                  rules: rules,
                  columns: columns,
                  sort: _sort,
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
                          () =>
                              _group = _group.toggle(p.id, grouped: p.isTaken),
                        ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}
