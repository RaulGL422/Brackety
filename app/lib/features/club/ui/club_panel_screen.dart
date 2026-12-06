import 'package:brackety_core/brackety_core.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/error_codes.dart';
import '../../../core/up_button.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/my_event.dart';
import '../../events/state/events_providers.dart';
import '../../league/ui/phase_switcher.dart';
import '../../offline/ui/import_ops_button.dart';
import '../../phase/ui/phase_bar.dart';
import 'club_export_menu.dart';
import 'live_tab.dart';
import 'participants_tab.dart';
import 'settings_area.dart';
import 'standings_tab.dart';

export 'club_export_menu.dart';

/// The panel's addresses: the tab goes in the path, so a reload or a shared link opens it again
/// (`/events/:eventId/club/mats`). Without one, the first tab the user has.
List<GoRoute> clubPanelRoutes() {
  Widget panel(GoRouterState state) => ClubPanelScreen(
    // Keyed by event so moving to another phase starts the panel afresh.
    key: ValueKey(state.pathParameters['eventId']),
    eventId: state.pathParameters['eventId']!,
    tab: state.pathParameters['tab'],
    section: state.pathParameters['section'],
  );
  return [
    GoRoute(path: '/events/:eventId/club', builder: (_, state) => panel(state)),
    GoRoute(
      path: '/events/:eventId/club/:tab',
      builder: (_, state) => panel(state),
    ),
    // A page of Ajustes (TN-2): /events/:eventId/club/settings/mats.
    GoRoute(
      path: '/events/:eventId/club/:tab/:section',
      builder: (_, state) => panel(state),
    ),
  ];
}

/// What the club sees of a phase: live scores, mats, entries and settings; and its league. A helper
/// sees the tabs their permissions open (F1-7 C): the mats to watch, control or review, and the
/// participants.
class ClubPanelScreen extends ConsumerStatefulWidget {
  const ClubPanelScreen({
    super.key,
    required this.eventId,
    this.tab,
    this.section,
  });

  final String eventId;

  /// The tab's name in the address; one the user does not have (or none) opens the first.
  final String? tab;

  /// The open page of Ajustes; null on its index.
  final String? section;

  @override
  ConsumerState<ClubPanelScreen> createState() => _ClubPanelScreenState();
}

// TN-2 option B: live first, then entries, results and settings.
enum _PanelTab { mats, participants, standings, settings }

class _ClubPanelScreenState extends ConsumerState<ClubPanelScreen> {
  final _settingsUnsaved = ValueNotifier(false);

  @override
  void dispose() {
    _settingsUnsaved.dispose();
    super.dispose();
  }

  /// With unsaved settings, asks before leaving them; leaving drops them.
  Future<bool> _mayLeave() async {
    if (!_settingsUnsaved.value) return true;
    final l10n = AppLocalizations.of(context);
    final leave = await confirmAction(
      context,
      body: l10n.settingsLeaveUnsaved,
      confirmLabel: l10n.settingsLeaveWithoutSaving,
      destructive: true,
    );
    if (leave) _settingsUnsaved.value = false;
    return leave;
  }

  Future<void> _leave(VoidCallback go) async {
    if (await _mayLeave() && mounted) go();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final me = ref.watch(myEventProvider(widget.eventId)).value;
    final isClub = me?.isClub ?? false;
    final tabs = [
      // Before the start a helper only prepares the day (docs/producto/montar-evento.md).
      if ((me?.watchesMats ?? false) &&
          (isClub || me?.phaseState != PhaseState.notStarted))
        _PanelTab.mats,
      if (me?.can(EventPermission.participants) ?? false)
        _PanelTab.participants,
      if (isClub) _PanelTab.standings,
      if (isClub) _PanelTab.settings,
    ];
    final asked = _PanelTab.values.asNameMap()[widget.tab];
    final tab = tabs.contains(asked) ? asked : tabs.firstOrNull;
    final title = me?.name ?? l10n.eventClubPanel;
    // A phase is entered from its league: back goes there; a competition's or a helper's, to their events.
    final toLeague =
        isClub && !ref.watch(isCompetitionProvider(widget.eventId));
    final fallback = toLeague ? '/leagues/${widget.eventId}' : '/';
    final leading = UpButton(
      label: toLeague ? l10n.clubLeague : l10n.eventsTitle,
      fallback: fallback,
      onPressed: () => _leave(() => UpButton.go(context, fallback)),
    );
    final actions = [
      if (isClub) PhaseSwitcher(eventId: widget.eventId, mayLeave: _mayLeave),
      if (kIsWeb) ...[
        if (me?.can(EventPermission.deviceImport) ?? false)
          ImportOpsButton(eventId: widget.eventId),
        // The club downloads from Resultados; who enters people exports too, without its fixed downloads.
        if (!isClub && (me?.can(EventPermission.participants) ?? false))
          IconButton(
            tooltip: l10n.exportCustom,
            icon: const Icon(Icons.tune),
            onPressed: () =>
                context.push('/events/${widget.eventId}/club/export'),
          ),
      ],
    ];
    final body = Column(
      children: [
        PhaseBar(eventId: widget.eventId),
        Expanded(
          child: switch (tab) {
            _PanelTab.standings => _Results(eventId: widget.eventId),
            _PanelTab.mats => LiveTab(eventId: widget.eventId),
            _PanelTab.participants => ParticipantsTab(eventId: widget.eventId),
            _PanelTab.settings => SettingsTab(
              eventId: widget.eventId,
              unsaved: _settingsUnsaved,
              mayLeave: _mayLeave,
              section: widget.section,
            ),
            // Only a device's CSV: the button above. Without it (the medal table typing the
            // address), nothing here is theirs.
            null =>
              me == null
                  ? const SizedBox.shrink()
                  : Center(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.l),
                        child: Text(
                          kIsWeb && me.can(EventPermission.deviceImport)
                              ? l10n.staffPanelOnlyImport
                              : l10n.staffPanelNothing,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
          },
        ),
      ],
    );
    // The navigation needs two places at least.
    if (tabs.length < 2) {
      return _guardBack(
        fallback,
        Scaffold(
          appBar: AppBar(
            leading: leading,
            leadingWidth: UpButton.leadingWidth(context),
            title: Text(title),
            actions: actions,
          ),
          body: body,
        ),
      );
    }
    return _guardBack(
      fallback,
      AdaptiveScaffold(
        leading: leading,
        leadingWidth: UpButton.leadingWidth(context),
        title: title,
        actions: actions,
        destinations: [
          for (final t in tabs)
            switch (t) {
              _PanelTab.mats => AdaptiveDestination(
                icon: Icons.sensors,
                label: l10n.clubLive,
              ),
              _PanelTab.participants => AdaptiveDestination(
                icon: Icons.how_to_reg_outlined,
                label: l10n.clubEntries,
              ),
              _PanelTab.standings => AdaptiveDestination(
                icon: Icons.emoji_events_outlined,
                label: l10n.clubResults,
              ),
              _PanelTab.settings => AdaptiveDestination(
                icon: Icons.settings_outlined,
                label: l10n.clubSettings,
              ),
            },
        ],
        selectedIndex: tabs.indexOf(tab!),
        // Replace, not push: the same page stays (its unsaved warning too) and back leaves the
        // panel instead of walking through its tabs.
        onSelected: (i) => tabs[i] == tab
            ? null
            : _leave(
                () => context.replace(
                  '/events/${widget.eventId}/club/${tabs[i].name}',
                ),
              ),
        body: body,
      ),
    );
  }

  /// The system's back (Android, a phone's gesture) asks too.
  Widget _guardBack(String fallback, Widget child) => ValueListenableBuilder(
    valueListenable: _settingsUnsaved,
    builder: (context, unsaved, child) => PopScope(
      canPop: !unsaved,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leave(() => UpButton.go(context, fallback));
      },
      child: child!,
    ),
    child: child,
  );
}

/// «Resultados»: the standings, with the club's downloads on top (web only, like the CSVs).
class _Results extends StatelessWidget {
  const _Results({required this.eventId});

  final String eventId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (kIsWeb)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.l,
              AppSpacing.m,
              AppSpacing.l,
              0,
            ),
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: ClubExportMenu(
                eventId: eventId,
                label: l10n.resultsDownloads,
              ),
            ),
          ),
        Expanded(child: StandingsTab(eventId: eventId)),
      ],
    );
  }
}

/// The message for a failed save: 409 means groups depend on what changed.
String saveErrorMessage(AppLocalizations l10n, DioException error) =>
    phaseErrorMessage(l10n, error) ??
    errorMessage(l10n, error, switch (error.response?.statusCode) {
      409 => l10n.saveConflict,
      400 => l10n.saveInvalid,
      _ => l10n.saveError,
    });
