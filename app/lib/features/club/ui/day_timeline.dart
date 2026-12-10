import 'dart:math' as math;

import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/mat_overview.dart';
import 'mat_forecast.dart';
import 'timeline_bar.dart';

/// «Previsión del día» (docs/producto/panel-club-rediseno.md, 3): when each group plays on each mat.
/// Wide, one time axis whose step follows how long the day is (5 minutes to 2 hours); narrow, a
/// list per mat, since an axis on a phone squeezed every group into a few pixels.
class DayTimeline extends StatelessWidget {
  const DayTimeline({super.key, required this.mats, required this.now});

  final List<MatOverview> mats;
  final DateTime now;

  /// The axis needs room for a readable label per step; below it, the list.
  static const axisMinWidth = 640.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final stretches = [for (final m in mats) ...m.timeline];
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.l),
        child: LayoutBuilder(
          builder: (context, box) {
            final wide = box.maxWidth >= axisMinWidth;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppSpacing.l,
                  runSpacing: AppSpacing.s,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        l10n.liveTimelineTitle,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (wide && stretches.isNotEmpty) const TimelineLegend(),
                  ],
                ),
                const SizedBox(height: AppSpacing.m),
                if (stretches.isEmpty)
                  Text(
                    l10n.liveTimelineEmpty,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  )
                else if (wide)
                  _Axis(mats: mats, stretches: stretches, now: now)
                else
                  MatAgenda(mats: mats),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// The minutes between two marks: the shortest that leaves [minGap] pixels for each label.
int timelineStep(Duration span, double width, {double minGap = 72}) {
  const steps = [5, 10, 15, 20, 30, 60, 120];
  for (final step in steps) {
    final marks = (span.inSeconds / (step * 60)).ceil().clamp(1, 1 << 20);
    if (width / marks >= minGap) return step;
  }
  return steps.last;
}

const _minBar = 6.0;

/// The lane of each stretch on its mat: groups that share time on a mat, or sit closer than
/// [gap] pixels, stack one under the other instead of covering each other.
List<int> timelineLanes(
  List<Stretch> stretches,
  double Function(DateTime) x, {
  double gap = 4,
}) {
  final order = [for (var i = 0; i < stretches.length; i++) i]
    ..sort((a, b) => stretches[a].from.compareTo(stretches[b].from));
  final ends = <double>[];
  final lanes = List.filled(stretches.length, 0);
  for (final i in order) {
    final from = x(stretches[i].from);
    final to = math.max(x(stretches[i].to), from + _minBar);
    final free = ends.indexWhere((end) => end + gap <= from);
    final lane = free < 0 ? ends.length : free;
    if (free < 0) {
      ends.add(to);
    } else {
      ends[lane] = to;
    }
    lanes[i] = lane;
  }
  return lanes;
}

DateTime _floorTo(DateTime t, int minutes) {
  final day = DateTime(t.year, t.month, t.day);
  final m = t.difference(day).inMinutes;
  return day.add(Duration(minutes: m - m % minutes));
}

DateTime _ceilTo(DateTime t, int minutes) {
  final floor = _floorTo(t, minutes);
  return floor == t ? t : floor.add(Duration(minutes: minutes));
}

class _Axis extends StatelessWidget {
  const _Axis({required this.mats, required this.stretches, required this.now});

  final List<MatOverview> mats;
  final List<Stretch> stretches;
  final DateTime now;

  static const _rowPadding = 6.0;
  static const _barHeight = 28.0;
  static const _laneGap = 4.0;
  static const _labelWidth = 80.0;
  static const _headHeight = 24.0;

  /// A time on the axis and its line down every mat; the last one ends at the edge.
  List<Widget> _mark(
    BuildContext context,
    String label,
    double at,
    bool last,
    double height,
  ) {
    final scheme = Theme.of(context).colorScheme;
    return [
      Positioned(
        left: _labelWidth + at,
        top: _headHeight - 4,
        height: height - _headHeight + 4,
        width: 1,
        child: ColoredBox(color: scheme.outlineVariant),
      ),
      Positioned(
        left: _labelWidth + at - (last ? 36 : 0),
        top: 0,
        child: ExcludeSemantics(
          child: Text(
            label,
            style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
          ),
        ),
      ),
    ];
  }

  /// «Ahora 10:42» under a line at [at] across every mat.
  List<Widget> _nowLine(
    BuildContext context,
    double at,
    double height,
    TextStyle muted,
  ) {
    final action = BracketyColors.of(context).action;
    final time = DateFormat.Hm(Localizations.localeOf(context).toLanguageTag());
    return [
      Positioned(
        left: _labelWidth + at - 1,
        top: _headHeight - 4,
        height: height - _headHeight + 8,
        width: 2,
        child: ColoredBox(color: action),
      ),
      Positioned(
        left: _labelWidth + at - 28,
        top: height + 4,
        child: ExcludeSemantics(
          child: Text(
            '${AppLocalizations.of(context).liveNow} ${time.format(now)}',
            style: muted.copyWith(color: action, fontWeight: FontWeight.w700),
          ),
        ),
      ),
    ];
  }

  /// Where each mat row starts and how tall it is (one bar per lane), and where the last one ends.
  static (List<double>, List<double>, double) _rows(List<List<int>> lanes) {
    final heights = [
      for (final l in lanes)
        2 * _rowPadding +
            (l.reduce(math.max) + 1) * (_barHeight + _laneGap) -
            _laneGap,
    ];
    final tops = <double>[];
    var bottom = _headHeight;
    for (final h in heights) {
      tops.add(bottom);
      bottom += h;
    }
    return (tops, heights, bottom);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final time = DateFormat.Hm(Localizations.localeOf(context).toLanguageTag());
    final first = stretches
        .map((s) => s.from)
        .reduce((a, b) => a.isBefore(b) ? a : b);
    final last = stretches
        .map((s) => s.to)
        .reduce((a, b) => a.isAfter(b) ? a : b);
    return LayoutBuilder(
      builder: (context, box) {
        final width = box.maxWidth - _labelWidth;
        final step = timelineStep(last.difference(first), width);
        final start = _floorTo(first, step);
        var end = _ceilTo(last, step);
        if (!end.isAfter(start)) end = start.add(Duration(minutes: step));
        final total = end.difference(start).inSeconds;
        double x(DateTime t) =>
            width * t.difference(start).inSeconds.clamp(0, total) / total;
        final marks = [
          for (
            var t = start;
            !t.isAfter(end);
            t = t.add(Duration(minutes: step))
          )
            t,
        ];
        final showNow = !now.isBefore(start) && now.isBefore(end);
        final rows = mats.where((m) => m.timeline.isNotEmpty).toList();
        final lanes = [for (final m in rows) timelineLanes(m.timeline, x)];
        final (tops, rowHeights, height) = _rows(lanes);
        final muted = TextStyle(fontSize: 12, color: scheme.onSurfaceVariant);
        return SizedBox(
          height: height + (showNow ? 20 : 0),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              for (final t in marks)
                ..._mark(context, time.format(t), x(t), t == end, height),
              for (final (i, mat) in rows.indexed)
                Positioned(
                  left: 0,
                  right: 0,
                  top: tops[i],
                  height: rowHeights[i],
                  child: _MatRow(
                    mat: mat,
                    lanes: lanes[i],
                    x: x,
                    labelWidth: _labelWidth,
                  ),
                ),
              if (showNow) ..._nowLine(context, x(now), height, muted),
            ],
          ),
        );
      },
    );
  }
}

class _MatRow extends StatelessWidget {
  const _MatRow({
    required this.mat,
    required this.lanes,
    required this.x,
    required this.labelWidth,
  });

  final MatOverview mat;
  final List<int> lanes;
  final double Function(DateTime) x;
  final double labelWidth;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Semantics(
      label: describeMatDay(context, mat),
      excludeSemantics: true,
      child: Row(
        children: [
          SizedBox(
            width: labelWidth,
            child: Text(
              l10n.matTitle(mat.number),
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Expanded(
            child: Stack(
              children: [
                for (final (i, s) in mat.timeline.indexed)
                  Positioned(
                    left: x(s.from),
                    width: math.max(x(s.to) - x(s.from), _minBar),
                    top:
                        _Axis._rowPadding +
                        lanes[i] * (_Axis._barHeight + _Axis._laneGap),
                    height: _Axis._barHeight,
                    child: TimelineBar(stretch: s),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// «Mat 1: group 1, 10:00 to 10:40, played; …» for a screen reader.
String describeMatDay(BuildContext context, MatOverview mat) {
  final l10n = AppLocalizations.of(context);
  final time = DateFormat.Hm(Localizations.localeOf(context).toLanguageTag());
  final described = mat.timeline
      .map(
        (s) => l10n.liveTimelineStretch(
          s.group,
          time.format(s.from),
          time.format(s.to),
          stretchStateText(l10n, s.state),
        ),
      )
      .join('; ');
  return l10n.liveTimelineMat(
    mat.number,
    described.isEmpty ? l10n.liveNothingQueued : described,
  );
}

String stretchStateText(AppLocalizations l10n, StretchState state) =>
    switch (state) {
      StretchState.done => l10n.liveStretchDone,
      StretchState.live => l10n.liveStretchLive,
      StretchState.todo => l10n.liveStretchTodo,
    };

String stretchName(AppLocalizations l10n, Stretch s) => s.category == null
    ? l10n.liveGroupNumber(s.group)
    : l10n.liveGroupValue(s.group, s.category!);
