import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../league/data/league_models.dart';
import '../../league/data/league_repository.dart';
import '../data/setup_draft.dart';
import 'setup_widgets.dart';

/// Everyone of the league the next phase can enter again, from [eventId].
final nextPhaseCandidatesProvider = FutureProvider.autoDispose
    .family<List<LeagueCandidate>, String>(
      (ref, eventId) => ref
          .watch(leagueRepositoryProvider)
          .candidates(eventId, forNext: true),
    );

/// «Tapices (opcional)»: as many as the phase before, or another number.
class MatsStep extends StatelessWidget {
  const MatsStep({
    super.key,
    required this.draft,
    required this.previousMats,
    required this.changed,
  });

  final SetupDraft draft;
  final int previousMats;
  final VoidCallback changed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        StepHeading(title: l10n.setupMatsLabel, hint: l10n.setupMatsPhaseHint),
        SegmentedButton<bool>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment(
              value: false,
              label: Text(l10n.setupMatsAsBefore(previousMats)),
            ),
            ButtonSegment(value: true, label: Text(l10n.setupMatsOther)),
          ],
          selected: {draft.mats != null},
          onSelectionChanged: (s) {
            draft.mats = s.first ? previousMats : null;
            changed();
          },
        ),
        if (draft.mats != null) ...[
          const SizedBox(height: AppSpacing.m),
          numberStepper(
            context,
            label: l10n.newEventMats,
            value: draft.mats!,
            max: 20,
            onChanged: (v) {
              draft.mats = v;
              changed();
            },
          ),
        ],
      ],
    );
  }
}

/// «Qué se trae» from the phase before. Tests stay behind unless asked (Raul, 2026-12-12).
class CarryStep extends StatelessWidget {
  const CarryStep({super.key, required this.draft, required this.changed});

  final SetupDraft draft;
  final VoidCallback changed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    Widget part(String key, String title, String hint, {bool enabled = true}) =>
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          value: enabled && draft.carries(key),
          title: Text(title),
          subtitle: Text(hint),
          onChanged: enabled
              ? (v) {
                  draft.carry[key] = v;
                  changed();
                }
              : null,
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        StepHeading(title: l10n.setupCarryTitle, hint: l10n.setupCarryHint),
        part('staff', l10n.setupCarryStaff, l10n.setupCarryStaffHint),
        part('mats', l10n.setupCarryMats, l10n.setupCarryMatsHint),
        part(
          'categories',
          l10n.setupCarryCategories,
          l10n.setupCarryCategoriesHint,
        ),
        part('organizations', l10n.setupCarryClubs, l10n.setupCarryClubsHint),
        part('measures', l10n.setupCarryMeasures, l10n.setupCarryMeasuresHint),
        part(
          'tests',
          l10n.setupCarryTests,
          draft.tests.isNotEmpty
              ? l10n.setupCarryTestsOwn
              : l10n.setupCarryTestsHint,
          enabled: draft.tests.isEmpty && draft.carries('categories'),
        ),
      ],
    );
  }
}

/// «Inscritos»: everyone of the league again, some, or nobody yet.
class EntriesStep extends ConsumerWidget {
  const EntriesStep({
    super.key,
    required this.draft,
    required this.fromEventId,
    required this.changed,
  });

  final SetupDraft draft;
  final String fromEventId;
  final VoidCallback changed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final candidates =
        ref.watch(nextPhaseCandidatesProvider(fromEventId)).value ?? const [];
    final minors = candidates.where(
      (c) =>
          c.age < 18 &&
          (draft.entries == EntriesChoice.all ||
              (draft.entries == EntriesChoice.some &&
                  draft.chosen.contains(c.personId))),
    );
    Widget choice(EntriesChoice value, String title, String hint) =>
        RadioListTile<EntriesChoice>(
          contentPadding: EdgeInsets.zero,
          value: value,
          // ignore: deprecated_member_use
          groupValue: draft.entries,
          // ignore: deprecated_member_use
          onChanged: (v) {
            draft.entries = v!;
            changed();
          },
          title: Text(title),
          subtitle: Text(hint),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        StepHeading(title: l10n.setupEntriesTitle, hint: l10n.reenrolHint),
        choice(
          EntriesChoice.all,
          l10n.setupEntriesAll(candidates.length),
          l10n.setupEntriesAllHint,
        ),
        choice(
          EntriesChoice.some,
          l10n.setupEntriesSome,
          l10n.setupEntriesChosen(draft.chosen.length),
        ),
        if (draft.entries == EntriesChoice.some)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: OutlinedButton.icon(
              onPressed: () async {
                final picked = await Navigator.of(context).push<List<String>>(
                  MaterialPageRoute(
                    fullscreenDialog: true,
                    builder: (_) => _ChoosePeople(
                      candidates: candidates,
                      chosen: draft.chosen,
                    ),
                  ),
                );
                if (picked == null) return;
                draft.chosen = picked;
                changed();
              },
              icon: const Icon(Icons.checklist),
              label: Text(l10n.setupEntriesChoose),
            ),
          ),
        choice(
          EntriesChoice.none,
          l10n.setupEntriesNone,
          l10n.setupEntriesNoneHint,
        ),
        if (minors.isNotEmpty && draft.entries != EntriesChoice.none)
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            value: draft.guardianConsent,
            title: Text(l10n.reenrolGuardianConsent),
            subtitle: Text(l10n.setupEntriesMinors(minors.length)),
            onChanged: (v) {
              draft.guardianConsent = v!;
              changed();
            },
          ),
      ],
    );
  }
}

/// «Elegir a quién»: search, filter by category, mark or unmark what is in view.
class _ChoosePeople extends StatefulWidget {
  const _ChoosePeople({required this.candidates, required this.chosen});

  final List<LeagueCandidate> candidates;
  final List<String> chosen;

  @override
  State<_ChoosePeople> createState() => _ChoosePeopleState();
}

class _ChoosePeopleState extends State<_ChoosePeople> {
  late final _chosen = {...widget.chosen};
  var _query = '';
  String? _category;

  List<LeagueCandidate> get _visible => [
    for (final c in widget.candidates)
      if ((_category == null || c.categoryName == _category) &&
          '${c.firstName} ${c.lastName} ${c.organizationName ?? ''}'
              .toLowerCase()
              .contains(_query.toLowerCase()))
        c,
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final visible = _visible;
    final categories = {for (final c in widget.candidates) ?c.categoryName}
        .toList();
    final allVisible = visible.every((c) => _chosen.contains(c.personId));
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.setupEntriesChoose),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.s),
            child: FilledButton(
              onPressed: () => Navigator.of(context).pop([..._chosen]),
              child: Text(l10n.reenrolConfirm(_chosen.length)),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.l),
            child: TextField(
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                labelText: l10n.reenrolSearch,
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.l),
            child: Row(
              spacing: AppSpacing.s,
              children: [
                ChoiceChip(
                  label: Text(l10n.setupEntriesEveryCategory),
                  selected: _category == null,
                  onSelected: (_) => setState(() => _category = null),
                ),
                for (final c in categories)
                  ChoiceChip(
                    label: Text(c),
                    selected: _category == c,
                    onSelected: (_) => setState(() => _category = c),
                  ),
              ],
            ),
          ),
          CheckboxListTile(
            value: visible.isNotEmpty && allVisible,
            title: Text(
              allVisible
                  ? l10n.setupEntriesUnmarkVisible(visible.length)
                  : l10n.setupEntriesMarkVisible(visible.length),
            ),
            onChanged: (_) => setState(() {
              for (final c in visible) {
                allVisible
                    ? _chosen.remove(c.personId)
                    : _chosen.add(c.personId);
              }
            }),
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView(
              children: [
                for (final c in visible)
                  CheckboxListTile(
                    value: _chosen.contains(c.personId),
                    title: Text('${c.firstName} ${c.lastName}'),
                    subtitle: Text(
                      [
                        ?c.categoryName,
                        ?c.organizationName,
                        l10n.reenrolLastPhase(c.lastPhase),
                      ].join(' · '),
                    ),
                    onChanged: (on) => setState(
                      () => on!
                          ? _chosen.add(c.personId)
                          : _chosen.remove(c.personId),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
