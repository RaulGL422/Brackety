import 'package:brackety_core/brackety_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/short_ids.dart';
import '../../../core/up_button.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../state/events_providers.dart';

/// A screen of the event in the address, which says so while it is blocked; [onlyToChange]: there is
/// nothing to look at in it, so it does not open meanwhile.
GoRoute eventRoute(
  String path,
  Widget Function(String eventId, GoRouterState state) screen, {
  bool onlyToChange = false,
}) => GoRoute(
  path: path,
  builder: (_, state) {
    final eventId = longId(state.pathParameters['eventId']!);
    final child = screen(eventId, state);
    return BlockedEventFrame(
      eventId: eventId,
      child: onlyToChange
          ? UnlessBlocked(
              eventId: eventId,
              otherwise: const _NothingToLookAt(),
              child: child,
            )
          : child,
    );
  },
);

class _NothingToLookAt extends StatelessWidget {
  const _NothingToLookAt();

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      leading: UpButton(
        label: AppLocalizations.of(context).eventsTitle,
        fallback: '/',
      ),
      leadingWidth: UpButton.leadingWidth(context),
    ),
  );
}

/// Any screen of an event: while the superadmin has it blocked, a band on top says it can only be
/// looked at. [eventId]: null while the screen does not know it yet.
class BlockedEventFrame extends ConsumerWidget {
  const BlockedEventFrame({
    super.key,
    required this.eventId,
    required this.child,
  });

  final String? eventId;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = eventId;
    final blocked = id != null && ref.watch(eventBlockedProvider(id));
    return Column(
      children: [
        if (blocked) const _Band(),
        // Keyed: the screen keeps its state when the band comes or goes.
        Expanded(
          key: const ValueKey('screen'),
          child: MediaQuery.removePadding(
            context: context,
            removeTop: blocked,
            child: child,
          ),
        ),
      ],
    );
  }
}

class _Band extends StatelessWidget {
  const _Band();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final warning = BracketyColors.of(context).warning;
    return Material(
      color: Theme.of(context).colorScheme.surfaceContainerLowest,
      shape: Border(bottom: BorderSide(color: warning, width: 3)),
      child: SafeArea(
        bottom: false,
        child: Semantics(
          liveRegion: true,
          container: true,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.l),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.m,
              children: [
                Icon(Icons.lock_outline, color: warning),
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: '${l10n.eventBlockedTitle} ',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        TextSpan(text: l10n.eventBlockedBand),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A button that changes the event: gone while it is blocked, or [otherwise] in its place.
class UnlessBlocked extends ConsumerWidget {
  const UnlessBlocked({
    super.key,
    required this.eventId,
    required this.child,
    this.otherwise = const SizedBox.shrink(),
  });

  final String? eventId;
  final Widget child;
  final Widget otherwise;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = eventId;
    return id != null && ref.watch(eventBlockedProvider(id))
        ? otherwise
        : child;
  }
}
