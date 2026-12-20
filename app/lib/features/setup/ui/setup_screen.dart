import 'package:brackety_core/brackety_core.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/error_codes.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../club/ui/test_from_sport.dart';
import '../../events/data/event_category.dart';
import '../../events/state/club_providers.dart';
import '../../events/state/events_providers.dart';
import '../../league/data/league_models.dart';
import '../../league/state/league_providers.dart';
import '../../staff/ui/qr_access.dart';
import '../data/setup_draft.dart';
import '../data/setup_repository.dart';
import 'setup_steps.dart';
import 'step_review.dart';
import 'steps_mats.dart';
import 'steps_prepare.dart';

/// The creation assistant (docs/producto/asistente-eventos.md): a new league or tournament, or
/// [fromEventId]'s league's next phase. [draftId]: goes on with a saved draft.
class SetupScreen extends ConsumerStatefulWidget {
  const SetupScreen({super.key, this.fromEventId, this.draftId});

  final String? fromEventId;
  final String? draftId;

  @override
  ConsumerState<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends ConsumerState<SetupScreen> {
  SetupDraft? _draft;
  String? _draftId;
  var _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _draftId = widget.draftId;
    if (widget.draftId != null) {
      ref
          .read(setupRepositoryProvider)
          .draft(widget.draftId!)
          .then(
            (d) => mounted ? setState(() => _draft = d) : null,
            onError: (_) => mounted ? setState(() => _draft = _fresh()) : null,
          );
    } else if (widget.fromEventId == null) {
      _draft = _fresh();
    }
  }

  SetupDraft _fresh() => SetupDraft(
    mode: widget.fromEventId == null ? SetupMode.league : SetupMode.phase,
    fromEventId: widget.fromEventId,
  );

  /// Preparing a phase: what the league already knows of it.
  SetupDraft _prepared(League league, AppLocalizations l10n) {
    final number = league.nextNumber;
    final planned = league.plan.where((p) => p.number == number).firstOrNull;
    return _fresh()
      ..name = planned?.name ?? l10n.setupPhaseN(number)
      ..date = planned?.date
      ..place = planned?.place ?? ''
      ..discipline = planned?.discipline ?? league.phases.lastOrNull?.sport
      ..mats = planned?.mats;
  }

  List<Sport> _sports = const [];

  /// The rules of the event's sport, when it is listed with them.
  Map<String, dynamic>? get _sportRules =>
      switch (_sports.where((s) => s.code == _draft!.discipline).firstOrNull) {
        final sport? => sport.template,
        null => null,
      };

  List<SetupStep> get _steps =>
      SetupStep.of(_draft!.mode, withTests: !_draft!.oneSportTest(_sportRules));

  SetupStep get _step => _steps[_draft!.step.clamp(0, _steps.length - 1)];

  void _changed() => setState(() => _error = null);

  void _go(int index) => setState(() {
    _draft!.step = index.clamp(0, _steps.length - 1);
    _error = null;
  });

  String _title(AppLocalizations l10n, League? league) =>
      switch (_draft!.mode) {
        SetupMode.league => l10n.setupNewLeague,
        SetupMode.tournament => l10n.setupNewTournament,
        SetupMode.phase => l10n.setupPreparePhase(league?.nextNumber ?? 2),
      };

  Future<void> _saveAndLeave() async {
    final l10n = AppLocalizations.of(context);
    final toasts = Toasts.of(context);
    setState(() => _busy = true);
    try {
      final d = _draft!;
      await ref
          .read(setupRepositoryProvider)
          .saveDraft(
            _draftId,
            d.name.trim().isEmpty ? _title(l10n, null) : d.name.trim(),
            d,
          );
      ref.invalidate(draftsProvider);
      toasts.show(l10n.setupDraftSaved, kind: ToastKind.success);
      if (mounted) context.go('/');
    } on DioException catch (e) {
      toasts.show(errorMessage(l10n, e, l10n.saveError), kind: ToastKind.error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _finish(List<String> phaseCategories) async {
    final l10n = AppLocalizations.of(context);
    final d = _draft!;
    if (setupProblems(l10n, d, phaseCategories).isNotEmpty) return;
    setState(() => _busy = true);
    final repository = ref.read(setupRepositoryProvider);
    try {
      if (d.mode == SetupMode.phase) {
        if (d.entries == EntriesChoice.all) {
          d.chosen = [
            for (final c in await ref.read(
              nextPhaseCandidatesProvider(d.fromEventId!).future,
            ))
              c.personId,
          ];
          d.entries = EntriesChoice.some;
        }
        final id = await repository.prepare(
          d.fromEventId!,
          d.toPrepareRequest(
            _draftId,
            phaseCategories,
            PreviousMats.of(
              ref.read(eventSettingsProvider(d.fromEventId!)).value,
            ).of(d),
          ),
        );
        _refresh();
        if (mounted) context.go('/events/$id/club');
        return;
      }
      final created = await repository.create(d.toSetupRequest(_draftId));
      _refresh();
      if (!mounted) return;
      for (final access in created.accesses) {
        await showQr(context, created.eventId, access);
        if (!mounted) return;
      }
      context.go('/events/${created.eventId}/club');
    } on DioException catch (e) {
      setState(
        () => _error = e.response == null
            ? l10n.setupOffline
            : errorMessage(l10n, e, l10n.setupFailed),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _refresh() => ref
    ..invalidate(myEventsProvider)
    ..invalidate(draftsProvider);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final from = widget.fromEventId;
    final league = from == null ? null : ref.watch(leagueProvider(from)).value;
    final settings = from == null
        ? null
        : ref.watch(eventSettingsProvider(from)).value;
    if (_draft == null && league != null) _draft = _prepared(league, l10n);
    final sports = ref.watch(setupSportsProvider).value;
    final d = _draft;
    if (d == null || sports == null || (from != null && settings == null)) {
      return const _Loading();
    }
    _sports = sports;
    _keepOneSportTest(d);
    final phaseCategories = [
      for (final c in settings?.categories ?? const <EventCategory>[]) c.name,
    ];
    final previous = PreviousMats.of(settings);
    final wide = WindowSize.of(context) == WindowSize.expanded;
    final body = SetupStepBody(
      step: _step,
      draft: d,
      sports: sports,
      changed: _changed,
      onKind: (mode) => setState(() => _draft = d.as(mode)),
      goTo: (s) => _go(_steps.indexOf(s)),
      phaseCategories: phaseCategories,
      previous: previous,
      phaseNumber: league?.nextNumber,
      error: _error,
    );
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        d.step > 0 ? _go(d.step - 1) : context.go('/');
      },
      child: Scaffold(
        appBar: _appBar(l10n, league, wide),
        body: Column(
          children: [
            if (!wide) CompactProgress(steps: _steps, current: d.step),
            _content(
              wide,
              d,
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [body, _nav(l10n, d, phaseCategories)],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// One sport, one test: its rules for every category, kept in step with them.
  void _keepOneSportTest(SetupDraft d) {
    if (!d.oneSportTest(_sportRules)) return;
    final sport = _sports.firstWhere((s) => s.code == d.discipline);
    d.useOnly(
      testFromSport(sport, Localizations.localeOf(context).languageCode),
    );
  }

  PreferredSizeWidget _appBar(
    AppLocalizations l10n,
    League? league,
    bool wide,
  ) => AppBar(
    title: Text(_title(l10n, league)),
    // Labelled everywhere: an icon alone went unnoticed on a phone.
    actions: [
      Padding(
        padding: const EdgeInsets.only(right: AppSpacing.s),
        child: TextButton.icon(
          // The theme's buttons fill their row; in the bar it only needs its words.
          style: TextButton.styleFrom(minimumSize: const Size(0, 40)),
          onPressed: _busy ? null : _saveAndLeave,
          icon: const Icon(Icons.save_outlined),
          label: Text(wide ? l10n.setupSaveDraft : l10n.setupSaveDraftShort),
        ),
      ),
    ],
  );

  Widget _content(bool wide, SetupDraft d, Widget body) => Expanded(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (wide) SetupRail(steps: _steps, current: d.step, onTap: _go),
        Expanded(
          child: SingleChildScrollView(
            // A new step starts at its top: «Siguiente» is at the end of the last one.
            key: ValueKey(d.step),
            padding: const EdgeInsets.all(AppSpacing.l),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: body,
              ),
            ),
          ),
        ),
      ],
    ),
  );

  static String _createLabel(AppLocalizations l10n, SetupMode mode) =>
      switch (mode) {
        SetupMode.league => l10n.newEventCreateLeague,
        SetupMode.tournament => l10n.setupCreateTournament,
        SetupMode.phase => l10n.setupPrepare,
      };

  bool _needsSport(SetupDraft d) =>
      _step ==
          (d.mode == SetupMode.league ? SetupStep.phases : SetupStep.event) &&
      d.discipline == null;

  /// «Atrás» and «Siguiente» right after the step, where the eye ends (Raul, 2026-12-14: not in
  /// a bar at the bottom of the window).
  Widget _nav(
    AppLocalizations l10n,
    SetupDraft d,
    List<String> phaseCategories,
  ) {
    final last = d.step >= _steps.length - 1;
    final blocked =
        (last && setupProblems(l10n, d, phaseCategories).isNotEmpty) ||
        _needsSport(d);
    final next = FilledButton(
      onPressed: _busy || blocked
          ? null
          : last
          ? () => _finish(phaseCategories)
          : () => _go(d.step + 1),
      child: _busy
          ? const SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Text(
              last ? _createLabel(l10n, d.mode) : l10n.setupNext,
              overflow: TextOverflow.ellipsis,
            ),
    );
    final back = d.step == 0
        ? null
        : OutlinedButton(
            onPressed: _busy ? null : () => _go(d.step - 1),
            child: Text(l10n.setupBack),
          );
    // A phone: one under the other, the whole width, the main one first.
    if (WindowSize.of(context) == WindowSize.compact) {
      return Padding(
        padding: const EdgeInsets.only(top: AppSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.s,
          children: [next, ?back],
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xl),
      child: Row(
        spacing: AppSpacing.m,
        children: [
          ?back,
          // All the free space for the main button, aligned right (#279).
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: next,
            ),
          ),
        ],
      ),
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(),
    body: const Center(child: CircularProgressIndicator()),
  );
}
