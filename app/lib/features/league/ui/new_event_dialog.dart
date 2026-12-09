import 'package:brackety_core/brackety_core.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/error_codes.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/settings_input.dart';
import '../../events/state/events_providers.dart';
import '../../events/ui/advanced_options.dart';
import '../data/league_models.dart';
import '../data/league_repository.dart';
import 'event_fields.dart';

/// Every sport, with or without a scoreboard yet.
final _sportsProvider = FutureProvider.autoDispose<List<Sport>>(
  (ref) => ref.watch(leagueRepositoryProvider).sports(),
);

/// Creates a tournament or the first matchday of a league (name, day, sport and mats; the rare
/// options folded away) and opens its panel: the caller is its club, and adds categories, people
/// and mat managers there.
Future<void> showNewEventDialog(BuildContext context) =>
    showDialog<void>(context: context, builder: (_) => const _NewEventDialog());

class _NewEventDialog extends ConsumerStatefulWidget {
  const _NewEventDialog();

  @override
  ConsumerState<_NewEventDialog> createState() => _NewEventDialogState();
}

class _NewEventDialogState extends ConsumerState<_NewEventDialog> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _mats = TextEditingController(text: '1');
  var _date = DateUtils.dateOnly(DateTime.now());
  String? _sport;
  var _league = false;
  var _multipleTests = false;
  var _teamCategories = false;
  var _wildcards = false;
  var _globalStandings = false;
  var _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _mats.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      scrollable: true,
      actionsOverflowDirection: VerticalDirection.up,
      actionsOverflowButtonSpacing: 8,
      title: Text(l10n.newEventTitle),
      content: SizedBox(
        width: 400,
        child: AsyncView(
          value: ref.watch(_sportsProvider),
          onRetry: () => ref.invalidate(_sportsProvider),
          data: _fields,
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context),
          child: Text(CoreLocalizations.of(context).cancel),
        ),
        FilledButton(
          onPressed: _saving ? null : _create,
          child: Text(
            _league ? l10n.newEventCreateLeague : l10n.newEventCreate,
          ),
        ),
      ],
    );
  }

  Widget _fields(List<Sport> sports) {
    final l10n = AppLocalizations.of(context);
    return Form(
      key: _form,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.m,
        children: [
          Text(l10n.newEventHint),
          _KindField(
            league: _league,
            onChanged: (league) => setState(() => _league = league),
          ),
          TextFormField(
            controller: _name,
            autofocus: true,
            decoration: InputDecoration(labelText: l10n.newEventName),
            maxLength: 120,
            validator: (v) =>
                v == null || v.trim().isEmpty ? l10n.fieldRequired : null,
          ),
          DateField(date: _date, onChanged: (d) => setState(() => _date = d)),
          SportField(
            value: _sport,
            sports: sports,
            validator: (s) => s == null ? l10n.fieldRequired : null,
            onChanged: (s) => setState(() => _sport = s),
          ),
          TextFormField(
            controller: _mats,
            decoration: InputDecoration(labelText: l10n.newEventMats),
            keyboardType: TextInputType.number,
            validator: (v) => _parseMats(v ?? '') == null
                ? l10n.newEventMatsInvalid(maxMats)
                : null,
          ),
          _advanced(l10n),
        ],
      ),
    );
  }

  /// A league adds its global standings to the folded options.
  Widget _advanced(AppLocalizations l10n) => AdvancedOptions(
    multipleTests: _multipleTests,
    teamCategories: _teamCategories,
    wildcards: _wildcards,
    onChanged: ({multipleTests, teamCategories, wildcards, sharedMats}) =>
        setState(() {
          _multipleTests = multipleTests ?? _multipleTests;
          _teamCategories = teamCategories ?? _teamCategories;
          _wildcards = wildcards ?? _wildcards;
        }),
    extra: [
      if (_league)
        CheckboxListTile(
          value: _globalStandings,
          onChanged: (v) => setState(() => _globalStandings = v ?? false),
          title: Text(l10n.leagueGlobalStandings),
          subtitle: Text(l10n.leagueGlobalStandingsHint),
          controlAffinity: ListTileControlAffinity.leading,
          contentPadding: EdgeInsets.zero,
        ),
    ],
  );

  static int? _parseMats(String text) {
    final mats = int.tryParse(text.trim());
    return mats != null && mats >= 1 && mats <= maxMats ? mats : null;
  }

  Future<void> _create() async {
    final form = _form.currentState;
    if (form == null || !form.validate()) return;
    final l10n = AppLocalizations.of(context);
    final toasts = Toasts.of(context);
    final router = GoRouter.of(context);
    setState(() => _saving = true);
    try {
      final event = await ref
          .read(leagueRepositoryProvider)
          .createEvent(
            name: _name.text.trim(),
            date: _date,
            sport: _sport!,
            mats: _parseMats(_mats.text)!,
            league: _league,
            multipleTests: _multipleTests,
            teamCategories: _teamCategories,
            wildcards: _wildcards,
            globalStandings: _league && _globalStandings,
          );
      ref.invalidate(myEventsProvider);
      if (mounted) Navigator.pop(context);
      toasts.show(l10n.newEventDone, kind: ToastKind.success);
      router.go('/events/${event.eventId}/club');
    } on DioException catch (e) {
      if (mounted) setState(() => _saving = false);
      toasts.show(
        errorMessage(
          l10n,
          e,
          e.response?.statusCode == 400 ? l10n.saveInvalid : l10n.saveError,
        ),
        kind: ToastKind.error,
      );
    }
  }
}

/// A tournament is one day; a league, several matchdays that add up (this is its first).
class _KindField extends StatelessWidget {
  const _KindField({required this.league, required this.onChanged});

  final bool league;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.xs,
      children: [
        SegmentedButton<bool>(
          segments: [
            ButtonSegment(value: false, label: Text(l10n.newEventTournament)),
            ButtonSegment(value: true, label: Text(l10n.newEventLeague)),
          ],
          selected: {league},
          showSelectedIcon: false,
          onSelectionChanged: (s) => onChanged(s.single),
        ),
        Text(
          league ? l10n.newEventLeagueHint : l10n.newEventTournamentHint,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}
