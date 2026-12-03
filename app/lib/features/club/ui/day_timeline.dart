import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../events/data/mat_overview.dart';

/// The day of every mat on one time axis (TN-2): a stretch per group, played, under way or to play,
/// from what was played and what the planner expects. Phones and computers alike.
class DayTimeline extends StatelessWidget {
  const DayTimeline({super.key, required this.mats, required this.now});

  final List<MatOverview> mats;
  final DateTime now;

  static const _rowHeight = 32.0;
  static const _labelWidth = 72.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final stretches = [for (final m in mats) ...m.timeline];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.l),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(
                l10n.liveTimelineTitle,
                style: theme.textTheme.titleMedium,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              stretches.isEmpty
                  ? l10n.liveTimelineEmpty
                  : l10n.liveTimelineHint,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            if (stretches.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.m),
              _Axis(mats: mats, stretches: stretches, now: now),
            ],
          ],
        ),
      ),
    );
  }
}

class _Axis extends StatelessWidget {
  const _Axis({required this.mats, required this.stretches, required this.now});

  final List<MatOverview> mats;
  final List<Stretch> stretches;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final first = stretches
        .map((s) => s.from)
        .reduce((a, b) => a.isBefore(b) ? a : b);
    final last = stretches
        .map((s) => s.to)
        .reduce((a, b) => a.isAfter(b) ? a : b);
    final start = DateTime(first.year, first.month, first.day, first.hour);
    var end = DateTime(last.year, last.month, last.day, last.hour + 1);
    if (!end.isAfter(start)) end = start.add(const Duration(hours: 1));
    final hours = end.difference(start).inHours;
    return LayoutBuilder(
      builder: (context, box) {
        final width = box.maxWidth - DayTimeline._labelWidth;
        double x(DateTime t) =>
            width *
            t.difference(start).inSeconds /
            end.difference(start).inSeconds;
        // A label every hour, or every two when they would touch.
        final step = width / hours < 56 ? 2 : 1;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final mat in mats)
              _MatRow(
                mat: mat,
                x: x,
                now: now,
                showNow: !now.isBefore(start) && now.isBefore(end),
              ),
            _Hours(start: start, hours: hours, step: step, x: x),
          ],
        );
      },
    );
  }
}

/// The hours under the axis; each row already says its times to a screen reader.
class _Hours extends StatelessWidget {
  const _Hours({
    required this.start,
    required this.hours,
    required this.step,
    required this.x,
  });

  final DateTime start;
  final int hours;
  final int step;
  final double Function(DateTime) x;

  @override
  Widget build(BuildContext context) {
    final time = DateFormat.Hm(Localizations.localeOf(context).toLanguageTag());
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return SizedBox(
      height: 20,
      child: Stack(
        children: [
          for (var h = 0; h <= hours; h += step)
            Positioned(
              left:
                  DayTimeline._labelWidth +
                  x(start.add(Duration(hours: h))) -
                  (h == hours
                      ? 34
                      : h == 0
                      ? 0
                      : 17),
              child: ExcludeSemantics(
                child: Text(
                  time.format(start.add(Duration(hours: h))),
                  style: TextStyle(fontSize: 12, color: muted),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _MatRow extends StatelessWidget {
  const _MatRow({
    required this.mat,
    required this.x,
    required this.now,
    required this.showNow,
  });

  final MatOverview mat;
  final double Function(DateTime) x;
  final DateTime now;
  final bool showNow;

  /// «Mat 1: group 1, 10:00 to 10:40, played; …» for a screen reader.
  String _described(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final time = DateFormat.Hm(Localizations.localeOf(context).toLanguageTag());
    final described = mat.timeline
        .map(
          (s) => l10n.liveTimelineStretch(
            s.group,
            time.format(s.from),
            time.format(s.to),
            switch (s.state) {
              StretchState.done => l10n.liveStretchDone,
              StretchState.live => l10n.liveStretchLive,
              StretchState.todo => l10n.liveStretchTodo,
            },
          ),
        )
        .join('; ');
    return l10n.liveTimelineMat(
      mat.number,
      described.isEmpty ? l10n.liveNothingQueued : described,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Semantics(
      label: _described(context),
      excludeSemantics: true,
      child: SizedBox(
        height: DayTimeline._rowHeight,
        child: Row(
          children: [
            SizedBox(
              width: DayTimeline._labelWidth,
              child: Text(
                l10n.matTitle(mat.number),
                style: theme.textTheme.labelLarge,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Expanded(
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  for (final s in mat.timeline)
                    Positioned(
                      left: x(s.from),
                      width: (x(s.to) - x(s.from)).clamp(4, double.infinity),
                      top: 4,
                      bottom: 4,
                      child: _Bar(stretch: s),
                    ),
                  if (showNow)
                    Positioned(
                      left: x(now) - 1,
                      top: 0,
                      bottom: 0,
                      width: 2,
                      child: ColoredBox(
                        color: BracketyColors.of(context).action,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.stretch});

  final Stretch stretch;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (fill, ink, border) = switch (stretch.state) {
      StretchState.done => (
        scheme.surfaceContainerHighest,
        scheme.onSurface,
        null,
      ),
      StretchState.live => (scheme.onSurface, scheme.surface, null),
      StretchState.todo => (
        Colors.transparent,
        scheme.onSurfaceVariant,
        scheme.onSurfaceVariant,
      ),
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(AppRadius.s),
        border: border == null ? null : Border.all(color: border, width: 1.5),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            stretch.category ?? '${stretch.group}',
            maxLines: 1,
            overflow: TextOverflow.clip,
            softWrap: false,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: ink,
            ),
          ),
        ),
      ),
    );
  }
}
