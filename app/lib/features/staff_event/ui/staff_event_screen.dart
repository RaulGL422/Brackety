import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/keep_screen_on.dart';
import '../../../core/up_button.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/my_event.dart';
import '../../events/state/events_providers.dart';
import '../../home/data/league_overview.dart';
import '../../home/ui/event_entry.dart';
import '../../mat/ui/mat_board_screen.dart';
import '../../offline/ui/sync_status_icon.dart';
import '../../rulebook/rulebook.dart';
import '../../rulebook/rulebook_ui.dart';
import 'mat_standings.dart';

/// The referee's event (Raul, 2026-12-07): the event's name over the mat's and the rulebook at
/// hand in the header. On a phone or tablet, two tabs: «Combates» (what to play now and the
/// queue) and «Clasificación» (every group's table, ties ordered there). On a desktop the matches
/// fill the screen and «Clasificación» opens in a panel over the queue, leaving the match to play
/// at hand. What else the club lets them do goes in the header's «Más». The mat comes in the
/// route, so it opens without network.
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
  bool _standingsOpen = false;

  void _toggleStandings() => setState(() => _standingsOpen = !_standingsOpen);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = BracketyColors.of(context);
    final event = ref.watch(myEventProvider(widget.eventId)).value;
    final extras = event == null ? const <_Extra>[] : _extras(l10n, event);
    final size = WindowSize.of(context);
    final wide = size != WindowSize.compact;
    final desktop = size == WindowSize.expanded;
    final standings = MatStandings(
      eventId: widget.eventId,
      matId: widget.matId,
    );
    final scaffold = Scaffold(
      appBar: AppBar(
        leading: UpButton(label: l10n.eventsTitle, fallback: '/'),
        leadingWidth: UpButton.leadingWidth(context),
        backgroundColor: colors.band,
        foregroundColor: colors.onBand,
        shape: const Border(),
        toolbarHeight: 80,
        title: _Title(event: event?.name, mat: widget.matNumber),
        actions: [
          const SyncStatusIcon(),
          if (desktop)
            _StandingsAction(open: _standingsOpen, onPressed: _toggleStandings),
          _RulebookAction(eventId: widget.eventId, labelled: wide),
          if (extras.isNotEmpty) _MoreMenu(extras: extras),
          const SizedBox(width: AppSpacing.s),
        ],
        bottom: desktop
            ? null
            : _Tabs(
                labels: [l10n.eventTabMatches, l10n.eventTabStandings],
                wide: wide,
              ),
      ),
      body: desktop
          ? Stack(
              children: [
                Positioned.fill(child: MatBoardBody(matId: widget.matId)),
                if (_standingsOpen)
                  _StandingsPanel(onClose: _toggleStandings, child: standings),
              ],
            )
          : TabBarView(
              children: [
                MatBoardBody(matId: widget.matId),
                standings,
              ],
            ),
    );
    return KeepScreenOn(
      child: desktop
          ? scaffold
          : DefaultTabController(length: 2, child: scaffold),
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
}

/// The event's name, small, over the mat's, large: the mat is what the referee checks.
class _Title extends StatelessWidget {
  const _Title({required this.event, required this.mat});

  final String? event;
  final int? mat;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final onBand = TextStyle(color: BracketyColors.of(context).onBand);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (event case final event?)
          Text(
            event,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: text.bodySmall?.merge(onBand),
          ),
        // On a narrow phone the number shrinks, never is cut.
        if (mat case final number?)
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              AppLocalizations.of(context).matTitle(number),
              style: text.displaySmall?.merge(onBand),
            ),
          ),
      ],
    );
  }
}

/// Something else the club lets the referee do, and where it opens.
typedef _Extra = (String label, String route);

/// The two tabs on the band: full width on a phone, to the left on wider windows.
class _Tabs extends StatelessWidget implements PreferredSizeWidget {
  const _Tabs({required this.labels, required this.wide});

  final List<String> labels;
  final bool wide;

  @override
  Size get preferredSize => const Size.fromHeight(AppSizes.touchTarget);

  @override
  Widget build(BuildContext context) {
    final colors = BracketyColors.of(context);
    return Semantics(
      container: true,
      label: AppLocalizations.of(context).eventSections,
      child: TabBar(
        isScrollable: wide,
        tabAlignment: wide ? TabAlignment.start : TabAlignment.fill,
        labelColor: colors.onBand,
        unselectedLabelColor: colors.onBand.withValues(alpha: 0.78),
        indicatorColor: colors.onBand,
        indicatorWeight: 3,
        indicatorSize: TabBarIndicatorSize.label,
        dividerHeight: 0,
        labelStyle: Theme.of(context).textTheme.titleSmall,
        unselectedLabelStyle: Theme.of(context).textTheme.titleSmall,
        tabs: [for (final l in labels) Tab(text: l)],
      ),
    );
  }
}

/// «Clasificación» on a desktop: a button in the header that shows whether its panel is open.
class _StandingsAction extends StatelessWidget {
  const _StandingsAction({required this.open, required this.onPressed});

  final bool open;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = BracketyColors.of(context);
    final label = Text(AppLocalizations.of(context).eventTabStandings);
    const icon = Icon(Icons.leaderboard_outlined);
    final style = TextButton.styleFrom(
      minimumSize: const Size(0, AppSizes.touchTarget),
    );
    return Semantics(
      toggled: open,
      child: open
          ? FilledButton.icon(
              style: style.merge(
                FilledButton.styleFrom(
                  backgroundColor: colors.onBand,
                  foregroundColor: colors.band,
                ),
              ),
              icon: icon,
              label: label,
              onPressed: onPressed,
            )
          : TextButton.icon(
              style: style.merge(
                TextButton.styleFrom(foregroundColor: colors.onBand),
              ),
              icon: icon,
              label: label,
              onPressed: onPressed,
            ),
    );
  }
}

/// The standings beside the queue, over it: its own heading stays on top while the groups
/// scroll, and it closes with its cross or Esc. It does not block the rest of the screen.
class _StandingsPanel extends StatelessWidget {
  const _StandingsPanel({required this.onClose, required this.child});

  final VoidCallback onClose;
  final Widget child;

  static const _maxWidth = 560.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final width = (MediaQuery.sizeOf(context).width * 0.45).clamp(
      0.0,
      _maxWidth,
    );
    return PositionedDirectional(
      top: 0,
      bottom: 0,
      end: 0,
      width: width,
      child: CallbackShortcuts(
        bindings: {const SingleActivator(LogicalKeyboardKey.escape): onClose},
        child: FocusScope(
          autofocus: true,
          child: Material(
            elevation: 8,
            color: theme.colorScheme.surface,
            // In the dark the shadow hardly shows: a line marks the edge.
            shape: BorderDirectional(
              start: BorderSide(color: theme.colorScheme.outline),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(
                    AppSpacing.l,
                    AppSpacing.s,
                    AppSpacing.s,
                    AppSpacing.s,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Semantics(
                          header: true,
                          child: Text(
                            AppLocalizations.of(context).eventTabStandings,
                            style: theme.textTheme.titleLarge,
                          ),
                        ),
                      ),
                      CloseButton(onPressed: onClose),
                    ],
                  ),
                ),
                const Divider(height: 1),
                Expanded(child: child),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The rulebook, where the referee looks first: with its word on wider windows, its icon on a
/// phone. Nothing when the club has not uploaded one.
class _RulebookAction extends ConsumerWidget {
  const _RulebookAction({required this.eventId, required this.labelled});

  final String eventId;
  final bool labelled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = BracketyColors.of(context);
    if (!labelled) {
      return RulebookButton(eventId: eventId, color: colors.onBand);
    }
    final pdf = ref.watch(rulebookPdfProvider(eventId));
    if (pdf case AsyncData(value: null)) return const SizedBox.shrink();
    return TextButton.icon(
      style: TextButton.styleFrom(
        foregroundColor: colors.onBand,
        minimumSize: const Size(0, AppSizes.touchTarget),
      ),
      icon: const Icon(Icons.menu_book_outlined),
      label: Text(AppLocalizations.of(context).eventTabRulebook),
      onPressed: () => openRulebook(context, ref, eventId),
    );
  }
}

class _MoreMenu extends StatelessWidget {
  const _MoreMenu({required this.extras});

  final List<_Extra> extras;

  @override
  Widget build(BuildContext context) => PopupMenuButton<String>(
    tooltip: AppLocalizations.of(context).eventTabMore,
    icon: Icon(Icons.more_vert, color: BracketyColors.of(context).onBand),
    onSelected: context.push,
    itemBuilder: (_) => [
      for (final (label, route) in extras)
        PopupMenuItem(value: route, child: Text(label)),
    ],
  );
}
