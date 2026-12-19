import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../events/state/events_providers.dart';
import '../../exports/data/export_models.dart';
import '../../exports/ui/export_screen.dart';
import '../../league/state/league_providers.dart';
import 'category_standings.dart';
import 'group_results_view.dart';

/// How «Resultados» reads: the podium of each finished group (a competition by groups, like the
/// Trofeo), each category's ranking, or the league's global one.
enum ResultsView { groups, categories, global }

/// «Resultados» (docs/producto/panel-club-rediseno.md, 8): what matters of the event at a glance,
/// in the view that fits it, a search by name and one action, exporting the standings to measure.
class ResultsTab extends ConsumerStatefulWidget {
  const ResultsTab({super.key, required this.eventId});

  final String eventId;

  @override
  ConsumerState<ResultsTab> createState() => _ResultsTabState();
}

class _ResultsTabState extends ConsumerState<ResultsTab> {
  ResultsView? _view;
  var _query = '';

  /// The view, the search and, on the web, the download.
  Widget _toolbar(
    BuildContext context,
    List<ResultsView> views,
    ResultsView view,
    double pad, {
    required bool isClub,
  }) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(pad, AppSpacing.l, pad, 0),
      child: Wrap(
        spacing: AppSpacing.m,
        runSpacing: AppSpacing.m,
        crossAxisAlignment: WrapCrossAlignment.center,
        alignment: WrapAlignment.spaceBetween,
        children: [
          if (views.length > 1)
            _ViewPicker(
              views: views,
              view: view,
              onChanged: (v) => setState(() => _view = v),
            ),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: TextField(
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: l10n.resultsSearch,
                isDense: true,
              ),
              onChanged: (q) => setState(() => _query = q.trim().toLowerCase()),
            ),
          ),
          // Downloads are files: the web saves them, as the CSVs (only to measure here).
          if (kIsWeb && isClub)
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(0, AppSizes.touchTarget),
              ),
              icon: const Icon(Icons.file_download_outlined),
              label: Text(l10n.resultsExport),
              onPressed: () =>
                  openExport(context, widget.eventId, ExportPreset.standings),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final competition = ref.watch(isCompetitionProvider(widget.eventId));
    final isClub =
        ref.watch(myEventProvider(widget.eventId)).value?.isClub ?? false;
    final global =
        ref.watch(leagueProvider(widget.eventId)).value?.globalStandings ??
        false;
    // A helper reads the groups only: the rankings and downloads are the club's.
    final views = [
      if (competition) ResultsView.groups,
      if (isClub) ResultsView.categories,
      if (isClub && global) ResultsView.global,
    ];
    final view = views.contains(_view) ? _view! : views.first;
    return LayoutBuilder(
      builder: (context, box) {
        final pad = box.maxWidth >= 900 ? AppSpacing.xl : AppSpacing.l;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _toolbar(context, views, view, pad, isClub: isClub),
            Expanded(
              child: switch (view) {
                ResultsView.groups => GroupResultsView(
                  eventId: widget.eventId,
                  query: _query,
                  pad: pad,
                ),
                _ => CategoryStandings(
                  eventId: widget.eventId,
                  query: _query,
                  global: view == ResultsView.global,
                  pad: pad,
                ),
              },
            ),
          ],
        );
      },
    );
  }
}

class _ViewPicker extends StatelessWidget {
  const _ViewPicker({
    required this.views,
    required this.view,
    required this.onChanged,
  });

  final List<ResultsView> views;
  final ResultsView view;
  final ValueChanged<ResultsView> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SegmentedButton<ResultsView>(
      showSelectedIcon: false,
      segments: [
        for (final v in views)
          ButtonSegment(
            value: v,
            icon: Icon(switch (v) {
              ResultsView.groups => Icons.emoji_events_outlined,
              ResultsView.categories => Icons.category_outlined,
              ResultsView.global => Icons.public,
            }),
            label: Text(switch (v) {
              ResultsView.groups => l10n.resultsByGroup,
              ResultsView.categories => l10n.resultsByCategory,
              ResultsView.global => l10n.resultsGlobal,
            }),
          ),
      ],
      selected: {view},
      onSelectionChanged: (s) => onChanged(s.single),
    );
  }
}
