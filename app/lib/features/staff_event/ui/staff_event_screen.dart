import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/up_button.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/my_event.dart';
import '../../events/state/events_providers.dart';
import '../../home/data/league_overview.dart';
import '../../home/ui/event_entry.dart';
import '../../mat/ui/mat_board_screen.dart';
import '../../rulebook/rulebook.dart';
import '../../rulebook/rulebook_ui.dart';
import 'mat_standings.dart';

enum EventSection { mat, matches, standings, rulebook, more }

/// Wider than this, the sections go in a rail on the left (a tablet), as in the mock.
const _railFrom = 600.0;

/// The referee's event (TN-3, Raul's mock of 2026-11-30): «Mi tapiz», «Combates»,
/// «Clasificación» and «Reglamento» as tabs. What else the club lets them do (make groups,
/// the panel, every mat's groups) goes under «Más», which then also holds the rulebook.
/// The mat comes in the route, so «Mi tapiz» opens without network from the device's cache.
class StaffEventScreen extends ConsumerStatefulWidget {
  const StaffEventScreen({
    super.key,
    required this.eventId,
    required this.matId,
    this.matNumber,
  });

  final String eventId;
  final String matId;
  final int? matNumber;

  @override
  ConsumerState<StaffEventScreen> createState() => _StaffEventScreenState();
}

class _StaffEventScreenState extends ConsumerState<StaffEventScreen> {
  var _section = EventSection.mat;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final event = ref.watch(myEventProvider(widget.eventId)).value;
    final extras = event == null ? const <_Extra>[] : _extras(l10n, event);
    final sections = [
      EventSection.mat,
      EventSection.matches,
      EventSection.standings,
      extras.isEmpty ? EventSection.rulebook : EventSection.more,
    ];
    final section = sections.contains(_section) ? _section : sections.first;
    final index = sections.indexOf(section);
    void go(int i) => setState(() => _section = sections[i]);
    final body = switch (section) {
      EventSection.mat => MatBoardScreen(
        key: const ValueKey(EventSection.mat),
        matId: widget.matId,
        matNumber: widget.matNumber,
        part: MatBoardPart.now,
      ),
      EventSection.matches => MatBoardScreen(
        key: const ValueKey(EventSection.matches),
        matId: widget.matId,
        matNumber: widget.matNumber,
        part: MatBoardPart.matches,
      ),
      EventSection.standings => _Page(
        event: event,
        title: l10n.eventTabStandings,
        child: MatStandings(eventId: widget.eventId, matId: widget.matId),
      ),
      EventSection.rulebook => _Page(
        event: event,
        title: l10n.eventTabRulebook,
        child: _Rulebook(eventId: widget.eventId),
      ),
      EventSection.more => _Page(
        event: event,
        title: l10n.eventTabMore,
        child: _More(eventId: widget.eventId, extras: extras),
      ),
    };
    final labels = [for (final s in sections) _label(l10n, s)];
    if (MediaQuery.sizeOf(context).width >= _railFrom) {
      return Scaffold(
        body: SafeArea(
          right: false,
          child: Row(
            children: [
              Semantics(
                container: true,
                label: l10n.eventSections,
                child: NavigationRail(
                  selectedIndex: index,
                  onDestinationSelected: go,
                  labelType: NavigationRailLabelType.all,
                  destinations: [
                    for (final (i, s) in sections.indexed)
                      NavigationRailDestination(
                        icon: Icon(_icon(s)),
                        label: Text(labels[i]),
                      ),
                  ],
                ),
              ),
              const VerticalDivider(width: 1),
              Expanded(child: body),
            ],
          ),
        ),
      );
    }
    return Scaffold(
      body: body,
      bottomNavigationBar: Semantics(
        container: true,
        label: l10n.eventSections,
        child: NavigationBar(
          selectedIndex: index,
          onDestinationSelected: go,
          destinations: [
            for (final (i, s) in sections.indexed)
              NavigationDestination(icon: Icon(_icon(s)), label: labels[i]),
          ],
        ),
      ),
    );
  }

  List<_Extra> _extras(AppLocalizations l10n, MyEvent event) => [
    if (event.can(EventPermission.moveGroups) ||
        event.can(EventPermission.control))
      (l10n.matGroupsTitle, '/events/${event.id}/mat-groups'),
    for (final task in tasksOf(event))
      if (task != EventTask.mat)
        (taskName(l10n, event, task), taskRoute(event, task)),
  ];

  static String _label(AppLocalizations l10n, EventSection s) => switch (s) {
    EventSection.mat => l10n.eventTabMat,
    EventSection.matches => l10n.eventTabMatches,
    EventSection.standings => l10n.eventTabStandings,
    EventSection.rulebook => l10n.eventTabRulebook,
    EventSection.more => l10n.eventTabMore,
  };

  static IconData _icon(EventSection s) => switch (s) {
    EventSection.mat => Icons.sports_kabaddi_outlined,
    EventSection.matches => Icons.format_list_bulleted,
    EventSection.standings => Icons.leaderboard_outlined,
    EventSection.rulebook => Icons.menu_book_outlined,
    EventSection.more => Icons.more_horiz,
  };
}

/// Something else the club lets the referee do, and where it opens.
typedef _Extra = (String label, String route);

/// A tab other than the mat's: the event's name over the section's, on the band.
class _Page extends StatelessWidget {
  const _Page({required this.event, required this.title, required this.child});

  final MyEvent? event;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = BracketyColors.of(context);
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        leading: UpButton(label: l10n.eventsTitle, fallback: '/'),
        leadingWidth: UpButton.leadingWidth(context),
        backgroundColor: colors.band,
        foregroundColor: colors.onBand,
        toolbarHeight: 72,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (event case final event?)
              Text(
                event.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.bodyMedium?.copyWith(color: colors.onBand),
              ),
            Text(title, style: text.titleLarge?.copyWith(color: colors.onBand)),
          ],
        ),
      ),
      body: child,
    );
  }
}

class _Rulebook extends ConsumerWidget {
  const _Rulebook({required this.eventId});

  final String eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final pdf = ref.watch(rulebookPdfProvider(eventId));
    final none = pdf.hasValue && pdf.value == null;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.l),
      children: [
        Text(none ? l10n.rulebookTabNone : l10n.rulebookTabIntro),
        if (!none) ...[
          const SizedBox(height: AppSpacing.m),
          FilledButton.icon(
            icon: const Icon(Icons.menu_book_outlined),
            label: Text(l10n.rulebookOpen),
            onPressed: () => openRulebook(context, ref, eventId),
          ),
        ],
      ],
    );
  }
}

class _More extends ConsumerWidget {
  const _More({required this.eventId, required this.extras});

  final String eventId;
  final List<_Extra> extras;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final pdf = ref.watch(rulebookPdfProvider(eventId));
    final none = pdf.hasValue && pdf.value == null;
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.m),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.l),
          child: Text(l10n.eventMoreIntro),
        ),
        const SizedBox(height: AppSpacing.s),
        for (final (label, route) in extras)
          ListTile(
            title: Text(label),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push(route),
          ),
        if (!none)
          ListTile(
            title: Text(l10n.eventTabRulebook),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => openRulebook(context, ref, eventId),
          ),
      ],
    );
  }
}
