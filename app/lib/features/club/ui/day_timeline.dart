import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/mat_overview.dart';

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
                    if (wide && stretches.isNotEmpty) const _Legend(),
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
                  _Agenda(mats: mats),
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

  static const _rowHeight = 40.0;
  static const _labelWidth = 80.0;
  static const _headHeight = 24.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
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
        final height = _headHeight + rows.length * _rowHeight;
        final muted = TextStyle(fontSize: 12, color: scheme.onSurfaceVariant);
        return SizedBox(
          height: height + (showNow ? 20 : 0),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              for (final t in marks) ...[
                Positioned(
                  left: _labelWidth + x(t),
                  top: _headHeight - 4,
                  height: height - _headHeight + 4,
                  width: 1,
                  child: ColoredBox(color: scheme.outlineVariant),
                ),
                Positioned(
                  left: _labelWidth + x(t) - (t == end ? 36 : 0),
                  top: 0,
                  child: ExcludeSemantics(
                    child: Text(time.format(t), style: muted),
                  ),
                ),
              ],
              for (final (i, mat) in rows.indexed)
                Positioned(
                  left: 0,
                  right: 0,
                  top: _headHeight + i * _rowHeight,
                  height: _rowHeight,
                  child: _MatRow(mat: mat, x: x, labelWidth: _labelWidth),
                ),
              if (showNow) ...[
                Positioned(
                  left: _labelWidth + x(now) - 1,
                  top: _headHeight - 4,
                  height: height - _headHeight + 8,
                  width: 2,
                  child: ColoredBox(color: BracketyColors.of(context).action),
                ),
                Positioned(
                  left: _labelWidth + x(now) - 28,
                  top: height + 4,
                  child: ExcludeSemantics(
                    child: Text(
                      '${l10n.liveNow} ${time.format(now)}',
                      style: muted.copyWith(
                        color: BracketyColors.of(context).action,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _MatRow extends StatelessWidget {
  const _MatRow({required this.mat, required this.x, required this.labelWidth});

  final MatOverview mat;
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
                for (final s in mat.timeline)
                  Positioned(
                    left: x(s.from),
                    width: (x(s.to) - x(s.from)).clamp(6, double.infinity),
                    top: 6,
                    bottom: 6,
                    child: _Bar(stretch: s),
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

String _stretchName(AppLocalizations l10n, Stretch s) => s.category == null
    ? l10n.liveGroupNumber(s.group)
    : l10n.liveGroupValue(s.group, s.category!);

/// Played: grey; under way: ink with how much of it is done; to play: an outline.
class _Bar extends StatelessWidget {
  const _Bar({required this.stretch});

  final Stretch stretch;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final colors = BracketyColors.of(context);
    final (fill, ink, border) = switch (stretch.state) {
      StretchState.done => (
        scheme.surfaceContainerHighest,
        scheme.onSurfaceVariant,
        null,
      ),
      StretchState.live => (scheme.onSurface, scheme.surface, null),
      StretchState.todo => (
        scheme.surface,
        scheme.onSurface,
        scheme.onSurfaceVariant,
      ),
    };
    final progress = stretch.matches == 0
        ? 0.0
        : stretch.played / stretch.matches;
    return Tooltip(
      message:
          '${_stretchName(l10n, stretch)}\n${stretchStateText(l10n, stretch.state)}, ${l10n.liveOf(stretch.played, stretch.matches)}',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.s),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(AppRadius.s),
            border: border == null
                ? null
                : Border.all(color: border, width: 1.5),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (stretch.state == StretchState.live)
                Align(
                  alignment: AlignmentDirectional.bottomStart,
                  child: FractionallySizedBox(
                    widthFactor: progress,
                    heightFactor: 0.18,
                    child: ColoredBox(color: colors.actionContainer),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    _stretchName(l10n, stretch),
                    maxLines: 1,
                    overflow: TextOverflow.clip,
                    softWrap: false,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: ink,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    Widget swatch(Color fill, Color? border, String label) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 20,
          height: 12,
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(AppRadius.s),
            border: border == null
                ? null
                : Border.all(color: border, width: 1.5),
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
    return ExcludeSemantics(
      child: Wrap(
        spacing: AppSpacing.l,
        runSpacing: AppSpacing.xs,
        children: [
          swatch(scheme.surfaceContainerHighest, null, l10n.liveLegendDone),
          swatch(scheme.onSurface, null, l10n.liveLegendLive),
          swatch(scheme.surface, scheme.onSurfaceVariant, l10n.liveLegendTodo),
        ],
      ),
    );
  }
}

/// On a phone: each mat with its end and its groups in order; the played ones folded into a line.
class _Agenda extends StatelessWidget {
  const _Agenda({required this.mats});

  final List<MatOverview> mats;

  @override
  Widget build(BuildContext context) {
    final rows = mats.where((m) => m.timeline.isNotEmpty).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, mat) in rows.indexed) ...[
          if (i > 0) const Divider(height: AppSpacing.xl),
          MatForecast(mat: mat),
        ],
      ],
    );
  }
}

/// One mat's day as a list: what it played, what is under way and what follows, with its end.
/// [inCard]: inside the mat's own card, so titled «Previsión» instead of with the mat.
class MatForecast extends StatelessWidget {
  const MatForecast({super.key, required this.mat, this.inCard = false});

  final MatOverview mat;
  final bool inCard;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final time = DateFormat.Hm(Localizations.localeOf(context).toLanguageTag());
    final done = mat.timeline.where((s) => s.state == StretchState.done);
    final ahead = mat.timeline.where((s) => s.state != StretchState.done);
    final busy = mat.matchInProgress || mat.pendingMatches > 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MergeSemantics(
          child: Row(
            children: [
              Expanded(
                child: Text(
                  inCard ? l10n.liveForecast : l10n.matTitle(mat.number),
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Flexible(
                child: Text(
                  busy
                      ? l10n.liveAgendaEnds(time.format(mat.estimatedEnd))
                      : l10n.liveStateDone,
                  textAlign: TextAlign.end,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (done.isNotEmpty)
          _AgendaLine(
            icon: Icons.check_circle_outline,
            title: l10n.liveAgendaDone(done.length),
            muted: true,
          ),
        for (final s in ahead)
          _AgendaLine(
            icon: s.state == StretchState.live
                ? Icons.play_circle
                : Icons.schedule,
            title: _stretchName(l10n, s),
            detail:
                '${stretchStateText(l10n, s.state)}, ${l10n.liveAgendaTimes(time.format(s.from), time.format(s.to))}',
            trailing: l10n.liveOf(s.played, s.matches),
            strong: s.state == StretchState.live,
          ),
      ],
    );
  }
}

class _AgendaLine extends StatelessWidget {
  const _AgendaLine({
    required this.icon,
    required this.title,
    this.detail,
    this.trailing,
    this.muted = false,
    this.strong = false,
  });

  final IconData icon;
  final String title;
  final String? detail;
  final String? trailing;
  final bool muted;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = muted
        ? theme.colorScheme.onSurfaceVariant
        : theme.colorScheme.onSurface;
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.only(top: AppSpacing.s),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(width: AppSpacing.s),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: color,
                      fontWeight: strong ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                  if (detail != null)
                    Text(
                      detail!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
            if (trailing != null) ...[
              const SizedBox(width: AppSpacing.s),
              Text(trailing!, style: theme.textTheme.bodySmall),
            ],
          ],
        ),
      ),
    );
  }
}
