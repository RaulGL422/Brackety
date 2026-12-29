import 'package:brackety_core/brackety_core.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/error_codes.dart';
import '../../../core/settings_style.dart';
import '../../../core/short_ids.dart';
import '../../../core/up_button.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../appearance/state/device_prefs_provider.dart';
import '../../events/data/my_event.dart';
import '../../events/state/club_providers.dart';
import '../../events/state/events_providers.dart';
import '../../events/ui/blocked_event.dart';
import '../../league/ui/phase_switcher.dart';
import '../../phase/ui/phase_bar.dart';
import '../../rulebook/documents_ui.dart';
import 'live_tab.dart';
import 'mats_tab.dart';
import 'participants_tab.dart';
import 'results_tab.dart';
import 'settings_area.dart';
import 'settings_section_page.dart';

/// The panel's addresses: the tab goes in the path, so a reload or a shared link opens it again
/// (`/events/:eventId/club/mats`). Without one, the first tab the user has.
List<GoRoute> clubPanelRoutes() {
  Widget panel(GoRouterState state) => BlockedEventFrame(
    eventId: longId(state.pathParameters['eventId']!),
    child: ClubPanelScreen(
      // Keyed by event so moving to another phase starts the panel afresh.
      key: ValueKey(state.pathParameters['eventId']),
      eventId: longId(state.pathParameters['eventId']!),
      tab: state.pathParameters['tab'],
      // A participant's id in Inscripciones, a page name in Ajustes.
      section: longPart(state.pathParameters['section']),
      item: longPart(state.pathParameters['item']),
    ),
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
    // One thing inside a page of Ajustes: /events/:eventId/club/settings/staff/<accountId>.
    GoRoute(
      path: '/events/:eventId/club/:tab/:section/:item',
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
    this.item,
  });

  final String eventId;

  /// The tab's name in the address; one the user does not have (or none) opens the first.
  final String? tab;

  /// The open page of Ajustes; null on its index.
  final String? section;

  /// One thing inside the page of Ajustes [section]: a person, a club.
  final String? item;

  @override
  ConsumerState<ClubPanelScreen> createState() => _ClubPanelScreenState();
}

// Live first, then the mats' setup, entries, results and settings (docs/producto/panel-club-rediseno.md).
enum _PanelTab { mats, control, participants, standings, settings }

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
      // The club sets its mats up in Ajustes › Tapices.
      if (!isClub &&
          ((me?.can(EventPermission.control) ?? false) ||
              (kIsWeb && (me?.can(EventPermission.reviews) ?? false))))
        _PanelTab.control,
      if (me?.can(EventPermission.participants) ?? false)
        _PanelTab.participants,
      // Who sees the event follows its groups' results, read only (Raul, 2026-12-18).
      if (isClub ||
          (ref.watch(isCompetitionProvider(widget.eventId)) &&
              {
                EventPermission.view,
                EventPermission.control,
                EventPermission.reviews,
                EventPermission.podiums,
              }.any((p) => me?.can(p) ?? false)))
        _PanelTab.standings,
      if (isClub) _PanelTab.settings,
    ];
    // Old links to the club's «Tapices» tab open it where it lives now.
    final toMats = isClub && widget.tab == _PanelTab.control.name;
    final asked = toMats
        ? _PanelTab.settings
        : _PanelTab.values.asNameMap()[widget.tab];
    final tab = tabs.contains(asked) ? asked : tabs.firstOrNull;
    // On a phone an open page of Ajustes has one header: its title and the way back to the index.
    final page =
        tab == _PanelTab.settings &&
            WindowSize.of(context) == WindowSize.compact
        ? SettingsSection.values.asNameMap()[toMats
              ? SettingsSection.mats.name
              : widget.section]
        : null;
    final title = page == null
        ? me?.name ?? l10n.eventClubPanel
        : sectionTitle(
            l10n,
            page,
            competition: ref.watch(isCompetitionProvider(widget.eventId)),
            oneSport:
                ref
                    .watch(eventSettingsProvider(widget.eventId))
                    .value
                    ?.tests
                    .length ==
                1,
          );
    final heading = page == null
        ? null
        : itemHeading(
            l10n,
            ref.watch(eventSettingsProvider(widget.eventId)).value,
            page,
            widget.item,
          );
    final titleWidget = page == null
        ? null
        : SettingsBarTitle(
            title: heading?.title ?? title,
            trail: settingsTrail(l10n.clubSettings, [
              groupTitle(
                l10n,
                SettingsGroup.values.firstWhere(
                  (g) => g.sections.contains(page),
                ),
              ),
              if (widget.item != null) title,
            ]),
          );
    // A phase is entered from its league: back goes there; a competition's or a helper's, to their events.
    final toLeague =
        isClub && !ref.watch(isCompetitionProvider(widget.eventId));
    final fallback = toLeague ? '/leagues/${widget.eventId}' : '/';
    final leading = page == null
        ? UpButton(
            label: toLeague ? l10n.clubLeague : l10n.eventsTitle,
            fallback: fallback,
            onPressed: () => _leave(() => UpButton.go(context, fallback)),
          )
        : BackButton(
            onPressed: () => _leave(
              () => context.replace('/events/${widget.eventId}/club/settings'),
            ),
          );
    final actions = [
      if (isClub) PhaseSwitcher(eventId: widget.eventId, mayLeave: _mayLeave),
      // Blocked, Ajustes is only a summary: the rulebooks are read here.
      if (!isClub || (me?.blocked ?? false))
        DocumentsButton(eventId: widget.eventId),
    ];
    final body = Column(
      children: [
        // The day's state lives in «Directo»; without it, here.
        if (!tabs.contains(_PanelTab.mats)) PhaseBar(eventId: widget.eventId),
        Expanded(
          child: switch (tab) {
            _PanelTab.standings => ResultsTab(eventId: widget.eventId),
            _PanelTab.mats => LiveTab(eventId: widget.eventId),
            _PanelTab.control => MatsTab(eventId: widget.eventId),
            _PanelTab.participants => ParticipantsTab(
              eventId: widget.eventId,
              participantId: widget.section,
            ),
            _PanelTab.settings => SettingsTab(
              eventId: widget.eventId,
              unsaved: _settingsUnsaved,
              mayLeave: _mayLeave,
              section: toMats ? SettingsSection.mats.name : widget.section,
              item: toMats ? null : widget.item,
            ),
            // The medal table typing the address: nothing here is theirs.
            null =>
              me == null
                  ? const SizedBox.shrink()
                  : Center(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.l),
                        child: Text(
                          l10n.staffPanelNothing,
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
            title: titleWidget ?? Text(title),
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
        titleWidget: titleWidget,
        actions: actions,
        collapsed: ref.watch(devicePrefsProvider).menuCollapsed,
        toggleLabel: l10n.menuToggle,
        onToggleCollapsed: () => ref
            .read(devicePrefsProvider.notifier)
            .change((p) => p.copyWith(menuCollapsed: !p.menuCollapsed)),
        destinations: [
          for (final t in tabs)
            switch (t) {
              _PanelTab.mats => AdaptiveDestination(
                icon: Icons.sensors,
                label: l10n.clubLive,
              ),
              _PanelTab.control => AdaptiveDestination(
                icon: Icons.grid_view_outlined,
                label: l10n.clubMats,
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

/// The message for a failed save: 409 means groups depend on what changed.
String saveErrorMessage(AppLocalizations l10n, DioException error) =>
    phaseErrorMessage(l10n, error) ??
    errorMessage(l10n, error, switch (error.response?.statusCode) {
      409 => l10n.saveConflict,
      400 => l10n.saveInvalid,
      _ => l10n.saveError,
    });
