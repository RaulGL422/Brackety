import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../data/event_hold.dart';

/// Where the event is: being deleted or blocked says more than its phase. Always icon and words.
class EventStateTag extends StatelessWidget {
  const EventStateTag({
    super.key,
    required this.phase,
    this.blocked = false,
    this.deletesOn,
  });

  final EventPhase phase;
  final bool blocked;
  final DateTime? deletesOn;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = BracketyColors.of(context);
    final ink = theme.colorScheme.onSurface;
    final (icon, label, color) = switch (deletesOn) {
      final day? => (
        Icons.delete_outline,
        l10n.eventStateDeleted(day),
        theme.colorScheme.error,
      ),
      _ when blocked => (
        Icons.lock_outline,
        l10n.eventStateBlocked,
        colors.warning,
      ),
      _ => switch (phase) {
        EventPhase.notStarted => (
          Icons.schedule,
          l10n.eventStateNotStarted,
          ink,
        ),
        EventPhase.inProgress => (
          Icons.play_arrow_outlined,
          l10n.eventStateInProgress,
          ink,
        ),
        EventPhase.finished => (
          Icons.check,
          l10n.eventStateFinished,
          colors.success,
        ),
      },
    };
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.xs,
      children: [
        Icon(icon, size: 18, color: color),
        Flexible(
          child: Text(
            label,
            style: theme.textTheme.labelLarge?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

/// What the superadmin has to know of the event, framed in [color]: [title] in bold, then [body].
class EventNotice extends StatelessWidget {
  const EventNotice({
    super.key,
    required this.icon,
    required this.color,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    container: true,
    child: Container(
      padding: const EdgeInsets.all(AppSpacing.l),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLowest,
        border: Border.all(color: color, width: 2),
        borderRadius: BorderRadius.circular(AppRadius.m),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.m,
        children: [
          Icon(icon, color: color),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '$title ',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  TextSpan(text: body),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
